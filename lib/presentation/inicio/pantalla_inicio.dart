import 'dart:ui';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/dependencias.dart';
import '../../domain/casos_de_uso/casos_listas.dart';
import '../../domain/comun/resultado.dart';
import '../../domain/constantes/valores_configurables.dart';
import '../../domain/valores/nombre.dart';
import '../../domain/entidades/lista_compartida.dart';
import '../../domain/reglas/archivo_lista.dart';
import '../comun/boton_principal.dart';
import '../comun/dialogos.dart';
import '../comun/entrada_animada.dart';
import '../comun/fondo_app.dart';
import '../catalogo/pantalla_catalogo.dart';
import '../ajustes/pantalla_ajustes.dart';
import '../listas/pantalla_lista.dart';
import '../listas/seccion_mis_listas.dart';
import '../tema/tema_app.dart';

/// Qué eligió el usuario al recibir un archivo (RN-65).
enum _Eleccion { nueva, combinar }

/// Contenedor principal con la barra inferior: Listas, Catálogo y Ajustes.
/// Recibe las listas compartidas como archivo (RN-64 a RN-67) y verifica el
/// estado Pro con Google Play (RN-72, RN-74).
class PantallaInicio extends ConsumerStatefulWidget {
  const PantallaInicio({super.key});

  @override
  ConsumerState<PantallaInicio> createState() => _PantallaInicioState();
}

class _PantallaInicioState extends ConsumerState<PantallaInicio> {
  int _pestana = 0;
  StreamSubscription<void>? _suscripcionArchivos;

  @override
  void initState() {
    super.initState();
    _escucharArchivos();

    // RN-72: al cambiar el estado Pro se ajustan las tiendas activas.
    ref.listenManual(estadoProProvider, (_, estado) {
      final esPro = estado.value;
      if (esPro == null) return;
      ref.read(casosCatalogoProvider).ajustarTiendasAlEstadoPro(esPro: esPro);
    }, fireImmediately: true);

    // RN-74: verificación con Google Play sin bloquear nada.
    if (ref.read(facturacionActivaProvider)) {
      unawaited(ref.read(servicioFacturacionProvider).iniciar());
    }
  }

  @override
  void dispose() {
    _suscripcionArchivos?.cancel();
    super.dispose();
  }

  /// RN-65: el archivo con que se abrió la app y los que lleguen después
  /// (al tocarlos en WhatsApp con la app abierta).
  Future<void> _escucharArchivos() async {
    final archivos = ref.read(repositorioArchivosProvider);
    _suscripcionArchivos = archivos.archivosDisponibles.listen(
      (_) => _leerPendiente(),
    );
    await _leerPendiente();
  }

  Future<void> _leerPendiente() async {
    try {
      final bytes = await ref.read(repositorioArchivosProvider).leerPendiente();
      if (bytes != null) await _recibirArchivo(bytes);
    } catch (_) {
      // Sin canal de Android (por ejemplo en pruebas): no hay nada que leer.
    }
  }

  /// RN-65: botón "Importar lista" con el selector de archivos de Android.
  Future<void> _importar() async {
    final List<int>? bytes;
    try {
      bytes = await ref.read(repositorioArchivosProvider).elegirArchivo();
    } catch (_) {
      if (mounted) mostrarAviso(context, 'No se pudo abrir el selector');
      return;
    }
    if (bytes != null) await _recibirArchivo(bytes);
  }

  /// RN-64 a RN-67: valida el archivo, pregunta qué hacer y lo importa.
  Future<void> _recibirArchivo(List<int> bytes) async {
    if (!mounted) return;
    final recibida = switch (ArchivoLista.decodificar(bytes)) {
      Exito(:final valor) => valor,
      Fallo(:final mensaje) => () {
        mostrarAviso(context, mensaje);
        return null;
      }(),
    };
    if (recibida == null) return;

    final casos = ref.read(casosListasProvider);
    final esPro = ref.read(esProProvider);
    final opciones = await casos.opcionesImportar(esPro: esPro);
    if (!mounted) return;

    final eleccion = await _preguntarImportar(recibida, opciones);
    if (eleccion == null || !mounted) return;
    int? combinar;
    if (eleccion == _Eleccion.combinar) {
      combinar = await elegirOpcion<int>(
        context,
        titulo: 'Combinar con',
        opciones: [for (final l in opciones.paraCombinar) (l.id, l.nombre)],
      );
      if (combinar == null || !mounted) return;
    }

    final resultado = await casos.importarLista(
      recibida,
      combinarListaId: combinar,
      esPro: esPro,
    );
    if (!mounted) return;
    switch (resultado) {
      case Exito(:final valor):
        // RN-65: avisa si se crearon productos en el catálogo.
        mostrarAviso(
          context,
          valor.productosNuevos == 0
              ? 'Lista recibida'
              : CasosListas.avisoProductosNuevos(valor.productosNuevos),
        );
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => PantallaLista(listaId: valor.listaId),
          ),
        );
      case Fallo(:final mensaje):
        mostrarAviso(context, mensaje);
    }
  }

  /// RN-12 y RN-65: muestra el nombre y los productos recibidos y deja
  /// elegir entre agregar como lista nueva o combinar con una existente.
  Future<_Eleccion?> _preguntarImportar(
    ListaCompartida recibida,
    OpcionesImportar opciones,
  ) {
    final n = recibida.productos.length;
    final productos = n == 1 ? 'Trae 1 producto.' : 'Trae $n productos.';
    return showDialog<_Eleccion>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(recibida.nombre),
        content: Text(
          opciones.ofrecerNueva
              ? productos
              : '$productos\n\n${CasosListas.avisoLimiteImportar}.',
        ),
        actionsOverflowDirection: VerticalDirection.up,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          if (opciones.paraCombinar.isNotEmpty)
            TextButton(
              onPressed: () => Navigator.pop(context, _Eleccion.combinar),
              child: const Text('Combinar con una lista'),
            ),
          if (opciones.ofrecerNueva)
            FilledButton(
              autofocus: true,
              onPressed: () => Navigator.pop(context, _Eleccion.nueva),
              child: const Text('Agregar como lista nueva'),
            ),
        ],
      ),
    );
  }

  /// RN-10 y RN-12: pide el nombre y crea la lista; si se pudo, la abre.
  Future<void> _nuevaLista() async {
    final nombre = await pedirTexto(
      context,
      titulo: 'Nueva lista',
      etiqueta: 'Nombre de la lista',
      aceptar: 'Crear',
      largoMaximo: ValoresConfigurables.largoNombreLista,
      validar: (texto) => switch (Nombre.validarLista(texto)) {
        Fallo(:final mensaje) => mensaje,
        Exito() => null,
      },
    );
    if (nombre == null || !mounted) return;
    final resultado = await ref
        .read(casosListasProvider)
        .crearLista(nombre, esPro: ref.read(esProProvider));
    if (!mounted) return;
    switch (resultado) {
      case Exito(:final valor):
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => PantallaLista(listaId: valor),
          ),
        );
      case Fallo(:final mensaje):
        mostrarAviso(context, mensaje);
    }
  }

  Widget _contenido() => switch (_pestana) {
    0 => SeccionMisListas(alImportar: _importar),
    1 => const PantallaCatalogo(),
    _ => const PantallaAjustes(),
  };

  @override
  Widget build(BuildContext context) {
    return FondoApp(
      child: Scaffold(
        extendBody: true,
        body: SafeArea(
          bottom: false,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: KeyedSubtree(key: ValueKey(_pestana), child: _contenido()),
          ),
        ),
        floatingActionButton: _pestana == 0
            ? EntradaAnimada(
                retraso: const Duration(milliseconds: 350),
                child: BotonPrincipal(
                  etiqueta: 'Nueva lista',
                  icono: Icons.add_rounded,
                  onPressed: _nuevaLista,
                ),
              )
            : null,
        bottomNavigationBar: _BarraInferior(
          actual: _pestana,
          alCambiar: (i) => setState(() => _pestana = i),
        ),
      ),
    );
  }
}

/// Barra inferior blanca translúcida. Sus colores vienen de
/// `navigationBarTheme` en el tema.
class _BarraInferior extends StatelessWidget {
  const _BarraInferior({required this.actual, required this.alCambiar});

  final int actual;
  final ValueChanged<int> alCambiar;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: context.coloresApp.barraInferior,
            border: Border(
              top: BorderSide(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
          ),
          child: NavigationBar(
            selectedIndex: actual,
            onDestinationSelected: alCambiar,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.checklist_rounded),
                label: 'Listas',
              ),
              NavigationDestination(
                icon: Icon(Icons.sell_outlined),
                label: 'Catálogo',
              ),
              NavigationDestination(
                icon: Icon(Icons.settings_outlined),
                label: 'Ajustes',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
