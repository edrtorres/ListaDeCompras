import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/dependencias.dart';
import '../../domain/entidades/lista.dart';
import '../../domain/reglas/guia.dart';
import '../../domain/reglas/orden_lista.dart';
import '../../domain/valores/moneda.dart';
import '../comun/borrar_deslizando.dart';
import '../comun/encabezado.dart';
import '../comun/espacio_final.dart';
import '../comun/entrada_animada.dart';
import '../comun/estado_vacio.dart';
import '../guia/marca_guia.dart';
import '../tema/tema_app.dart';
import '../textos/textos_app.dart';
import 'pantalla_lista.dart';
import 'tarjeta_lista.dart';

/// Qué pestaña de "Mis listas" se ve: 0 = Activas, 1 = Compradas. Vive en
/// un provider porque el "+" (en `PantallaInicio`) solo se muestra en
/// Activas.
final vistaListasProvider = NotifierProvider<VistaListas, int>(VistaListas.new);

class VistaListas extends Notifier<int> {
  @override
  int build() => 0;

  void cambiar(int vista) => state = vista;
}

/// Pestaña "Mis listas" (Edwin, 2026-12-21): dos pestañas, "Activas" y
/// "Compradas" (las compras terminadas, RN-15), que se cambian tocando o
/// deslizando. "Nueva lista" e "Importar lista" están en el "+".
class SeccionMisListas extends ConsumerStatefulWidget {
  const SeccionMisListas({super.key});

  @override
  ConsumerState<SeccionMisListas> createState() => _SeccionMisListasState();
}

class _SeccionMisListasState extends ConsumerState<SeccionMisListas> {
  late final PageController _paginas = PageController(
    initialPage: ref.read(vistaListasProvider),
  );

  @override
  void dispose() {
    _paginas.dispose();
    super.dispose();
  }

  static String _clave(ListaConItems lista) => 'lista-${lista.lista.id}';

  /// RN-15: borra la lista (solo la lista; los productos siguen en el
  /// catálogo) después del tiempo de "Deshacer".
  void _borrar(ListaConItems lista) {
    final pendientes = ref.read(borradosPendientesProvider.notifier);
    final casos = ref.read(casosListasProvider);
    final clave = _clave(lista);
    pendientes.programar(clave, () => casos.borrarLista(lista.lista.id));
    mostrarDeshacer(
      context,
      texto: context.t.listaBorrada(lista.lista.nombre),
      onDeshacer: () => pendientes.deshacer(clave),
    );
  }

  void _irA(int vista) {
    ref.read(vistaListasProvider.notifier).cambiar(vista);
    if (!_paginas.hasClients) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _paginas.jumpToPage(vista);
    } else {
      _paginas.animateToPage(
        vista,
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final datos = ref.watch(listasProvider);
    final moneda = ref.watch(monedaActualProvider);
    final vista = ref.watch(vistaListasProvider);
    final colores = context.coloresApp;

    // Si otra parte de la app cambia la vista (la guía, importar), la
    // página la sigue.
    ref.listen(vistaListasProvider, (_, nueva) {
      if (_paginas.hasClients && _paginas.page?.round() != nueva) {
        _paginas.jumpToPage(nueva);
      }
    });

    final listas = datos.value;
    if (listas == null) {
      return const Center(child: CircularProgressIndicator());
    }
    // RN-15: las que se están borrando (con "Deshacer") ya no se ven.
    final pendientes = ref.watch(borradosPendientesProvider);
    final (:activas, :archivadas) = OrdenLista.separarListas([
      for (final l in listas)
        if (!pendientes.contains(_clave(l))) l,
    ]);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Encabezado(titulo: context.t.misListas)),
              // RN-17: el recorrido completo de la guía, desde Activas.
              BotonGuia(
                recorrido: RecorridoGuia.completo,
                color: colores.textoSobreFondo,
                antes: () => _irA(0),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: _SelectorVista(
            actual: vista,
            etiquetas: [
              context.t.activasN(activas.length),
              context.t.compradasN(archivadas.length),
            ],
            alCambiar: _irA,
          ),
        ),
        Expanded(
          child: PageView(
            controller: _paginas,
            onPageChanged: (i) {
              if (i != ref.read(vistaListasProvider)) {
                HapticFeedback.selectionClick();
                ref.read(vistaListasProvider.notifier).cambiar(i);
              }
            },
            children: [
              _Pagina(
                listas: activas,
                moneda: moneda,
                onBorrar: _borrar,
                vacio: EstadoVacio(
                  icono: Icons.checklist_rounded,
                  titulo: context.t.todaviaNoHayListas,
                  mensaje: context.t.tocaMasParaCrearLista,
                ),
              ),
              _Pagina(
                listas: archivadas,
                moneda: moneda,
                onBorrar: _borrar,
                vacio: EstadoVacio(
                  icono: Icons.inventory_2_outlined,
                  titulo: context.t.sinCompradas,
                  mensaje: context.t.aquiVerasCompradas,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Las tarjetas de una pestaña, o su estado vacío.
class _Pagina extends StatelessWidget {
  const _Pagina({
    required this.listas,
    required this.moneda,
    required this.vacio,
    required this.onBorrar,
  });

  final List<ListaConItems> listas;
  final Moneda moneda;
  final Widget vacio;
  final ValueChanged<ListaConItems> onBorrar;

  @override
  Widget build(BuildContext context) {
    void abrir(int id) => Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => PantallaLista(listaId: id)));

    return ListView(
      padding: EdgeInsets.fromLTRB(20, 8, 20, espacioFinal(context)),
      children: [
        if (listas.isEmpty) EntradaAnimada(child: vacio),
        for (final (i, lista) in listas.indexed)
          EntradaAnimada(
            retraso: EntradaAnimada.escalonado(i),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              // RN-15: deslizar hacia la izquierda borra, con "Deshacer".
              child: DeslizarParaBorrar(
                key: ValueKey('borrar-lista-${lista.lista.id}'),
                etiqueta: context.t.borrar,
                radio: 24,
                onBorrar: () => onBorrar(lista),
                child: TarjetaLista(
                  key: ValueKey(lista.lista.id),
                  lista: lista,
                  moneda: moneda,
                  onTap: () => abrir(lista.lista.id),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Selector de dos pestañas: una cápsula con la píldora verde suave que se
/// desliza con rebote, como la barra inferior.
class _SelectorVista extends StatelessWidget {
  const _SelectorVista({
    required this.actual,
    required this.etiquetas,
    required this.alCambiar,
  });

  final int actual;
  final List<String> etiquetas;
  final ValueChanged<int> alCambiar;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final colores = context.coloresApp;
    final duracion = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 420);
    final radio = BorderRadius.circular(24);

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: colores.fondoTarjeta,
        borderRadius: radio,
        border: Border.all(color: colores.bordeBarra),
        boxShadow: colores.sombraTarjeta,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: LayoutBuilder(
          builder: (context, limites) {
            final ancho = limites.maxWidth / etiquetas.length;
            return Stack(
              children: [
                AnimatedPositioned(
                  duration: duracion,
                  curve: Curves.easeOutBack,
                  left: ancho * actual + 5,
                  width: ancho - 10,
                  top: 5,
                  bottom: 5,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: esquema.primary.withValues(alpha: .12),
                      borderRadius: BorderRadius.circular(19),
                    ),
                  ),
                ),
                Row(
                  children: [
                    for (final (i, etiqueta) in etiquetas.indexed)
                      Expanded(
                        child: Semantics(
                          button: true,
                          selected: i == actual,
                          label: etiqueta,
                          excludeSemantics: true,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(19),
                            onTap: () {
                              if (i == actual) return;
                              HapticFeedback.selectionClick();
                              alCambiar(i);
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 14,
                              ),
                              child: AnimatedDefaultTextStyle(
                                duration: duracion,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: i == actual
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: i == actual
                                      ? esquema.primary
                                      : colores.textoSuaveSobreFondo,
                                ),
                                child: Text(
                                  etiqueta,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
