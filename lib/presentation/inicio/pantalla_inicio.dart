import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/dependencias.dart';
import '../../domain/comun/resultado.dart';
import '../../domain/constantes/valores_configurables.dart';
import '../../domain/valores/nombre.dart';
import '../comun/boton_principal.dart';
import '../comun/dialogos.dart';
import '../comun/encabezado.dart';
import '../comun/entrada_animada.dart';
import '../comun/estado_vacio.dart';
import '../comun/fondo_app.dart';
import '../listas/pantalla_lista.dart';
import '../listas/seccion_mis_listas.dart';
import '../tema/tema_app.dart';

/// Contenedor principal con la barra inferior: Listas, Catálogo y Ajustes.
///
/// Catálogo y Ajustes muestran su estado vacío hasta sus etapas.
class PantallaInicio extends ConsumerStatefulWidget {
  const PantallaInicio({super.key});

  @override
  ConsumerState<PantallaInicio> createState() => _PantallaInicioState();
}

class _PantallaInicioState extends ConsumerState<PantallaInicio> {
  int _pestana = 0;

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
    0 => const SeccionMisListas(),
    1 => _seccionVacia(
      titulo: 'Catálogo',
      subtitulo: 'Productos, tiendas y precios',
      icono: Icons.sell_outlined,
      vacioTitulo: 'Catálogo',
      vacioMensaje:
          'El catálogo llega en una próxima versión. Los productos que '
          'agregas a tus listas ya se guardan aquí.',
    ),
    _ => _seccionVacia(
      titulo: 'Ajustes',
      subtitulo: 'Moneda y preferencias',
      icono: Icons.settings_outlined,
      vacioTitulo: 'Ajustes',
      vacioMensaje:
          'La moneda y las preferencias llegan en una próxima versión.',
    ),
  };

  Widget _seccionVacia({
    required String titulo,
    required String subtitulo,
    required IconData icono,
    required String vacioTitulo,
    required String vacioMensaje,
  }) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 24, 20, 120),
    children: [
      Encabezado(titulo: titulo, subtitulo: subtitulo),
      const SizedBox(height: 24),
      EntradaAnimada(
        retraso: EntradaAnimada.escalonado(0),
        child: EstadoVacio(
          icono: icono,
          titulo: vacioTitulo,
          mensaje: vacioMensaje,
        ),
      ),
    ],
  );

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
