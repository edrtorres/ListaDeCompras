// El menú inferior flotante y el "+" de Mis listas con su menú.
part of 'pantalla_inicio.dart';

/// Menú inferior flotante (Edwin, 2026-12-21): cápsula de cristal verde
/// oscuro separada del borde. Una píldora lima con brillo se desliza con
/// efecto resorte a la pestaña elegida; el ícono se levanta, crece y se
/// rellena, y el teléfono vibra suave. Sin animaciones con "reducir
/// movimiento".
class _BarraInferior extends StatelessWidget {
  const _BarraInferior({required this.actual, required this.alCambiar});

  final int actual;
  final ValueChanged<int> alCambiar;

  /// RN-17: la guía señala las pestañas Listas y Catálogo.
  static Widget _conGuia(int indice, Widget item) => switch (indice) {
    0 => MarcaGuia(objetivo: ObjetivoGuia.pestanaListas, child: item),
    1 => MarcaGuia(objetivo: ObjetivoGuia.pestanaCatalogo, child: item),
    _ => item,
  };

  static List<(IconData, IconData, String)> _destinos(BuildContext context) => [
    (Icons.checklist_rounded, Icons.fact_check_rounded, context.t.listas),
    (Icons.sell_outlined, Icons.sell_rounded, context.t.catalogo),
    // RN-90: la pestaña Resumen, antes de Ajustes.
    (Icons.insights_outlined, Icons.insights_rounded, context.t.resumen),
    (Icons.settings_outlined, Icons.settings_rounded, context.t.ajustes),
  ];

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresApp;
    final esquema = Theme.of(context).colorScheme;
    final sinMovimiento = MediaQuery.disableAnimationsOf(context);
    final duracion = sinMovimiento
        ? Duration.zero
        : const Duration(milliseconds: 520);
    final radio = BorderRadius.circular(26);

    // Velo: el contenido se desvanece antes de llegar al menú y queda
    // tapado del todo detrás de él y de los botones de Android.
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          // Solo los primeros 16 px son transición; desde ahí es sólido.
          stops: const [0, .18, 1],
          colors: [
            colores.fondoBase.withValues(alpha: 0),
            colores.fondoBase,
            colores.fondoBase,
          ],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          // Justo encima de los botones (o la barra de gestos) de Android.
          MediaQuery.viewPaddingOf(context).bottom + 6,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radio,
            boxShadow: colores.sombraTarjeta,
          ),
          child: ClipRRect(
            borderRadius: radio,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colores.barraInferior,
                  borderRadius: radio,
                  border: Border.all(color: colores.bordeBarra),
                ),
                child: SizedBox(
                  height: 58,
                  child: LayoutBuilder(
                    builder: (context, limites) {
                      final ancho =
                          limites.maxWidth / _destinos(context).length;
                      return Stack(
                        children: [
                          // La píldora que se desliza con rebote.
                          AnimatedPositioned(
                            duration: duracion,
                            curve: Curves.easeOutBack,
                            left: ancho * actual + 6,
                            width: ancho - 12,
                            top: 5,
                            bottom: 5,
                            // Verde suave, como el menú de antes (Edwin,
                            // 2026-12-21: sin lima).
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: esquema.primary.withValues(alpha: .12),
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                          ),
                          Row(
                            children: [
                              for (final (i, (icono, elegido, etiqueta))
                                  in _destinos(context).indexed)
                                Expanded(
                                  child: _conGuia(
                                    i,
                                    _ItemBarra(
                                      icono: icono,
                                      iconoElegido: elegido,
                                      etiqueta: etiqueta,
                                      elegido: i == actual,
                                      onTap: () {
                                        if (i == actual) return;
                                        HapticFeedback.selectionClick();
                                        alCambiar(i);
                                      },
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
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ItemBarra extends StatelessWidget {
  const _ItemBarra({
    required this.icono,
    required this.iconoElegido,
    required this.etiqueta,
    required this.elegido,
    required this.onTap,
  });

  final IconData icono;
  final IconData iconoElegido;
  final String etiqueta;
  final bool elegido;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final colores = context.coloresApp;
    final sinMovimiento = MediaQuery.disableAnimationsOf(context);
    final duracion = sinMovimiento
        ? Duration.zero
        : const Duration(milliseconds: 380);
    // Elegida en verde intenso; las demás en gris verdoso.
    final color = elegido ? esquema.primary : colores.textoSuaveSobreFondo;

    return Semantics(
      button: true,
      selected: elegido,
      label: etiqueta,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        splashColor: esquema.primary.withValues(alpha: .12),
        highlightColor: Colors.transparent,
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedSlide(
              offset: elegido ? const Offset(0, -.06) : Offset.zero,
              duration: duracion,
              curve: Curves.easeOutBack,
              child: AnimatedScale(
                scale: elegido ? 1.1 : 1,
                duration: duracion,
                curve: Curves.easeOutBack,
                child: AnimatedSwitcher(
                  duration: duracion,
                  transitionBuilder: (hijo, animacion) =>
                      ScaleTransition(scale: animacion, child: hijo),
                  child: Icon(
                    elegido ? iconoElegido : icono,
                    key: ValueKey(elegido),
                    color: color,
                    size: 24,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            AnimatedDefaultTextStyle(
              duration: duracion,
              style: TextStyle(
                fontFamily: Fuentes.texto,
                fontSize: 12,
                fontWeight: elegido ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(etiqueta, maxLines: 1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// El "+" de Mis listas (Material 3): se abre en "Nueva lista" e "Importar
/// lista" (RN-10, RN-65).
class _MenuNuevo extends StatelessWidget {
  const _MenuNuevo({
    required this.abierto,
    required this.alCambiar,
    required this.onNuevaLista,
    required this.onImportar,
  });

  final bool abierto;
  final ValueChanged<bool> alCambiar;
  final VoidCallback onNuevaLista;
  final VoidCallback onImportar;

  void _elegir(VoidCallback accion) {
    alCambiar(false);
    accion();
  }

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final duracion = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 220);

    Widget opcion(String etiqueta, IconData icono, VoidCallback accion) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: FilledButton.tonalIcon(
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 52),
              padding: const EdgeInsets.symmetric(horizontal: 18),
              backgroundColor: esquema.surfaceContainerLowest,
              foregroundColor: esquema.onSurface,
              elevation: 3,
              shadowColor: esquema.shadow.withValues(alpha: .3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              textStyle: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            onPressed: () => _elegir(accion),
            icon: Icon(icono, color: esquema.primary),
            label: Text(etiqueta),
          ),
        );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        AnimatedSwitcher(
          duration: duracion,
          transitionBuilder: (hijo, animacion) => FadeTransition(
            opacity: animacion,
            child: SlideTransition(
              position: Tween(
                begin: const Offset(0, .15),
                end: Offset.zero,
              ).animate(animacion),
              child: hijo,
            ),
          ),
          child: abierto
              ? Column(
                  key: const ValueKey('opciones'),
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    opcion(
                      context.t.importarLista,
                      Icons.file_open_outlined,
                      onImportar,
                    ),
                    MarcaGuia(
                      objetivo: ObjetivoGuia.menuNuevaLista,
                      child: opcion(
                        context.t.nuevaLista,
                        Icons.checklist_rounded,
                        onNuevaLista,
                      ),
                    ),
                  ],
                )
              : const SizedBox.shrink(),
        ),
        MarcaGuia(
          objetivo: ObjetivoGuia.masListas,
          child: BotonMas(
            tooltip: abierto ? context.t.cerrar : context.t.nuevaListaOImportar,
            abierto: abierto,
            onPressed: () => alCambiar(!abierto),
          ),
        ),
      ],
    );
  }
}
