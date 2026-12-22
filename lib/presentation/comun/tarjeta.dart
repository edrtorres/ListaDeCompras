import 'dart:ui';

import 'package:flutter/material.dart';

import '../tema/tema_app.dart';

/// Tarjeta de cristal verde menta con efecto 3D (Edwin, 2026-12-21): el
/// fondo se desenfoca detrás, la luz viene de arriba y la sombra la hace
/// flotar. Si se puede tocar, se
/// hunde un poco al presionarla (sin animación con "reducir movimiento").
/// Los colores salen del tema.
class Tarjeta extends StatefulWidget {
  const Tarjeta({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radio = 20,
    this.conBorde = false,
    this.onTap,
    this.onLongPress,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radio;

  /// Borde marcado (por ejemplo, para resaltar una opción elegida).
  final bool conBorde;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  State<Tarjeta> createState() => _TarjetaState();
}

class _TarjetaState extends State<Tarjeta> {
  bool _presionada = false;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final colores = context.coloresApp;
    final tocable = widget.onTap != null || widget.onLongPress != null;
    final sinMovimiento = MediaQuery.disableAnimationsOf(context);
    final radio = BorderRadius.circular(widget.radio);

    // Efecto 3D: sombra en capas (al presionar baja como si se hundiera),
    // canto biselado de 1.2 px y relleno con luz de arriba.
    final canto = widget.conBorde
        ? LinearGradient(
            colors: [esquema.outlineVariant, esquema.outlineVariant],
          )
        : colores.bordeTarjeta;
    final radioInterior = BorderRadius.circular(widget.radio - 1.2);

    return AnimatedScale(
      scale: _presionada && !sinMovimiento ? .98 : 1,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOut,
      child: AnimatedContainer(
        duration: sinMovimiento
            ? Duration.zero
            : const Duration(milliseconds: 140),
        decoration: BoxDecoration(
          borderRadius: radio,
          boxShadow: _presionada
              ? colores.sombraTarjeta.take(1).toList()
              : colores.sombraTarjeta,
        ),
        child: ClipRRect(
          borderRadius: radio,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: DecoratedBox(
              decoration: BoxDecoration(gradient: canto, borderRadius: radio),
              child: Padding(
                padding: const EdgeInsets.all(1.2),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: colores.fondoTarjeta,
                    borderRadius: radioInterior,
                  ),
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      borderRadius: radioInterior,
                      onTap: widget.onTap,
                      onLongPress: widget.onLongPress,
                      onHighlightChanged: tocable
                          ? (v) => setState(() => _presionada = v)
                          : null,
                      child: Padding(
                        padding: widget.padding,
                        child: widget.child,
                      ),
                    ),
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
