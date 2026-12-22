import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../tema/tema_app.dart';

/// Anillo de progreso con el degradado lima del tema (RN-13). Se llena con
/// una animación (sin ella con "reducir movimiento"). [centro] va dentro.
class AnilloProgreso extends StatelessWidget {
  const AnilloProgreso({
    super.key,
    required this.valor,
    required this.centro,
    this.tamano = 52,
    this.grosor = 5,
  });

  /// De 0 a 1.
  final double valor;
  final Widget centro;
  final double tamano;
  final double grosor;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresApp;
    final sinMovimiento = MediaQuery.disableAnimationsOf(context);
    return SizedBox.square(
      dimension: tamano,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: valor.clamp(0, 1)),
        duration: sinMovimiento
            ? Duration.zero
            : const Duration(milliseconds: 1100),
        curve: const Cubic(.3, 0, .2, 1),
        builder: (context, v, hijo) => CustomPaint(
          painter: _PintorAnillo(
            valor: v,
            grosor: grosor,
            pista: colores.pistaProgreso,
            relleno: colores.progreso,
          ),
          child: hijo,
        ),
        child: Center(child: centro),
      ),
    );
  }
}

class _PintorAnillo extends CustomPainter {
  _PintorAnillo({
    required this.valor,
    required this.grosor,
    required this.pista,
    required this.relleno,
  });

  final double valor;
  final double grosor;
  final Color pista;
  final Gradient relleno;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(grosor / 2);
    Paint trazo() => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = grosor
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, math.pi * 2, false, trazo()..color = pista);
    if (valor <= 0) return;
    // Pintura nueva: con la de la pista, el degradado heredaría su
    // transparencia.
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * valor,
      false,
      trazo()..shader = relleno.createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_PintorAnillo viejo) =>
      viejo.valor != valor || viejo.pista != pista || viejo.relleno != relleno;
}
