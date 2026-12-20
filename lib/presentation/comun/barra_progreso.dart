import 'package:flutter/material.dart';

import '../tema/tema_app.dart';

/// Barra de progreso lima que se llena con una animación (RN-13).
class BarraProgreso extends StatelessWidget {
  const BarraProgreso({super.key, required this.valor, this.alto = 6});

  /// De 0 a 1.
  final double valor;
  final double alto;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresApp;
    final sinMovimiento = MediaQuery.disableAnimationsOf(context);
    return ExcludeSemantics(
      child: Container(
        height: alto,
        decoration: BoxDecoration(
          color: colores.pistaProgreso,
          borderRadius: BorderRadius.circular(alto / 2),
        ),
        alignment: Alignment.centerLeft,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: valor.clamp(0, 1)),
          duration: sinMovimiento
              ? Duration.zero
              : const Duration(milliseconds: 1100),
          curve: const Cubic(.3, 0, .2, 1),
          builder: (context, v, _) => FractionallySizedBox(
            widthFactor: v,
            heightFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: colores.progreso,
                borderRadius: BorderRadius.circular(alto / 2),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
