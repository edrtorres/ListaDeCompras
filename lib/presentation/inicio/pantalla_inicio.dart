import 'dart:ui';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/dependencias.dart';
import '../../domain/casos_de_uso/casos_listas.dart';
import '../../domain/comun/resultado.dart';
import '../../domain/entidades/lista.dart';
import '../../domain/entidades/lista_compartida.dart';
import '../../domain/reglas/archivo_lista.dart';
import '../../domain/reglas/guia.dart';
import '../../domain/reglas/primeros_pasos.dart';
import '../catalogo/dialogo_producto_catalogo.dart';
import '../comun/boton_mas.dart';
import '../../domain/reglas/estado_pro.dart';
import '../comun/boton_icono.dart';
import '../comun/dialogos.dart';
import '../comun/pro.dart';
import '../guia/control_guia.dart';
import '../guia/marca_guia.dart';

import '../comun/entrada_animada.dart';
import '../comun/fondo_app.dart';
import '../catalogo/pantalla_catalogo.dart';
import '../ajustes/pantalla_ajustes.dart';
import '../listas/pantalla_lista.dart';
import '../listas/seccion_mis_listas.dart';
import '../panel/pantalla_panel.dart';
import '../tema/fuentes.dart';
import '../tema/tema_app.dart';
import '../textos/textos_app.dart';

part 'barra_inferior.dart';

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

  /// El menú del "+" de Mis listas se cierra al tocar fuera, con "atrás" o
  /// al cambiar de pestaña.
  bool _menuAbierto = false;

  void _abrirMenu(bool abierto) => setState(() => _menuAbierto = abierto);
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

    unawaited(_guiaPrimeraVez());
  }

  /// RN-17: la primera vez que se abre la app, la guía completa arranca
  /// sola. Queda guardado al arrancar; después está en el "?".
  Future<void> _guiaPrimeraVez() async {
    final control = ref.read(controlGuiaProvider);
    if (!control.capaPresente) return;
    final bool terminados;
    final int tiendas;
    final int precios;
    final List<ListaConItems> listas;
    try {
      final ajustes = ref.read(repositorioAjustesProvider);
      final catalogo = ref.read(repositorioCatalogoProvider);
      terminados = await ajustes.observarPrimerosPasosTerminados().first;
      tiendas = (await catalogo.observarTiendas().first).length;
      precios = await catalogo.observarCantidadPrecios().first;
      listas = await ref.read(repositorioListasProvider).observarListas().first;
    } catch (_) {
      // La pantalla se cerró antes de leer los datos.
      return;
    }
    if (terminados || !mounted) return;
    final estado = PrimerosPasos.calcular(
      tiendas: tiendas,
      precios: precios,
      hayListaConProductos: listas.any((l) => l.items.isNotEmpty),
    );
    await ref.read(casosAjustesProvider).terminarPrimerosPasos();
    if (!mounted || estado.completos || control.activa) return;
    ref.read(vistaListasProvider.notifier).cambiar(0);
    control.iniciar(RecorridoGuia.completo);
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
      if (mounted) mostrarAviso(context, context.t.noSeAbrioSelector);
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
        titulo: context.t.combinarCon,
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
        // La lista recibida queda en Activas.
        ref.read(vistaListasProvider.notifier).cambiar(0);
        // RN-65: avisa si se crearon productos en el catálogo.
        mostrarAviso(
          context,
          valor.productosNuevos == 0
              ? context.t.listaRecibida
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
    final productos = context.t.traeProductos(n);
    return mostrarHoja<_Eleccion>(
      context,
      builder: (context) => HojaFormulario(
        title: Text(recibida.nombre),
        content: Text(
          opciones.ofrecerNueva
              ? productos
              : '$productos\n\n${CasosListas.avisoLimiteImportar}.',
        ),
        actions: [
          BotonIcono.cancelar(context),
          if (opciones.paraCombinar.isNotEmpty)
            BotonIcono(
              icono: Icons.merge_rounded,
              etiqueta: context.t.combinarConUnaLista,
              estilo: opciones.ofrecerNueva
                  ? EstiloBoton.secundario
                  : EstiloBoton.principal,
              onPressed: () => Navigator.pop(context, _Eleccion.combinar),
            ),
          if (opciones.ofrecerNueva)
            BotonIcono(
              icono: Icons.playlist_add_rounded,
              etiqueta: context.t.agregarComoListaNueva,
              onPressed: () => Navigator.pop(context, _Eleccion.nueva),
            ),
        ],
      ),
    );
  }

  /// RN-10, RN-12 y RN-29: crea la lista con el nombre por defecto, sin
  /// preguntar, y la abre directo en el buscador para agregar productos.
  Future<void> _nuevaLista() async {
    final resultado = await ref
        .read(casosListasProvider)
        .crearListaNueva(esPro: ref.read(esProProvider));
    if (!mounted) return;
    switch (resultado) {
      case Exito(:final valor):
        final navegador = Navigator.of(context);
        unawaited(
          navegador.push(
            MaterialPageRoute<void>(
              builder: (_) => PantallaLista(listaId: valor),
            ),
          ),
        );
        unawaited(abrirAgregar(navegador.context, valor));
      case Fallo(:final mensaje) when mensaje == CasosListas.avisoLimiteListas:
        await mostrarHojaPro(context, titulo: EstadoPro.tituloListas);
      case Fallo(:final mensaje):
        mostrarAviso(context, mensaje);
    }
  }

  /// RN-20: "Nuevo producto" del Catálogo.
  Future<void> _nuevoProducto() async {
    final id = await crearProductoEnCatalogo(context);
    if (id != null && mounted) mostrarAviso(context, context.t.productoCreado);
  }

  /// El botón flotante de cada pestaña. Vive en este Scaffold, el de la
  /// barra inferior, para que quede siempre encima de ella.
  Widget? _botonFlotante() => switch (_pestana) {
    // El "+" solo en Activas: en Compradas no se crea nada.
    0 when ref.watch(vistaListasProvider) != 0 => null,
    0 => _MenuNuevo(
      abierto: _menuAbierto,
      alCambiar: _abrirMenu,
      onNuevaLista: _nuevaLista,
      onImportar: _importar,
    ),
    1 => MarcaGuia(
      objetivo: ObjetivoGuia.masCatalogo,
      child: BotonMas(
        tooltip: context.t.nuevoProducto,
        onPressed: _nuevoProducto,
      ),
    ),
    _ => null,
  };

  Widget _contenido() => switch (_pestana) {
    0 => const SeccionMisListas(),
    1 => const PantallaCatalogo(),
    2 => const PantallaPanel(),
    _ => const PantallaAjustes(),
  };

  @override
  Widget build(BuildContext context) {
    final boton = _botonFlotante();
    final menuAbierto = _menuAbierto && _pestana == 0;
    return PopScope(
      canPop: !menuAbierto,
      onPopInvokedWithResult: (salio, _) {
        if (!salio) _abrirMenu(false);
      },
      child: FondoApp(
        child: Scaffold(
          extendBody: true,
          body: Stack(
            children: [
              SafeArea(
                bottom: false,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: KeyedSubtree(
                    key: ValueKey(_pestana),
                    child: _contenido(),
                  ),
                ),
              ),
              if (menuAbierto)
                Positioned.fill(
                  child: ModalBarrier(
                    color: Theme.of(context).colorScheme.scrim
                        .withValues(alpha: .06),
                    semanticsLabel: context.t.cerrarMenu,
                    onDismiss: () => _abrirMenu(false),
                  ),
                ),
            ],
          ),
          floatingActionButton: boton == null
              ? null
              : EntradaAnimada(
                  key: ValueKey(_pestana),
                  retraso: const Duration(milliseconds: 250),
                  child: boton,
                ),
          bottomNavigationBar: _BarraInferior(
            actual: _pestana,
            alCambiar: (i) => setState(() {
              _pestana = i;
              _menuAbierto = false;
            }),
          ),
        ),
      ),
    );
  }
}
