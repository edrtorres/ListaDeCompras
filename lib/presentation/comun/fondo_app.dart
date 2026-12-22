import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tema/tema_app.dart';

/// Fondo de todas las pantallas: degradado verde salvia con anillos suaves.
/// También pone claros los íconos de las barras de Android.
class FondoApp extends StatelessWidget {
  const FondoApp({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresApp;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: colores.estiloBarrasSistema,
      child: DecoratedBox(
        decoration: BoxDecoration(gradient: colores.fondo),
        child: Stack(
          children: [
            Positioned(
              right: -150,
              top: -130,
              child: ExcludeSemantics(
                child: CustomPaint(
                  size: const Size(380, 380),
                  painter: _Anillos(colores.anillo),
                ),
              ),
            ),
            Positioned.fill(child: child),
            // Franja sólida detrás de los botones o la barra de gestos de
            // Android: el contenido nunca se ve pasar por debajo de ellos.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: MediaQuery.viewPaddingOf(context).bottom,
              child: IgnorePointer(child: ColoredBox(color: colores.fondoBase)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Anillos extends CustomPainter {
  const _Anillos(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final centro = size.center(Offset.zero);
    final pincel = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final (radio, opacidad) in [(100.0, .35), (150.0, .3), (186.0, .22)]) {
      pincel.color = color.withValues(alpha: opacidad);
      canvas.drawCircle(centro, radio, pincel);
    }
  }

  @override
  bool shouldRepaint(_Anillos oldDelegate) => oldDelegate.color != color;
}
