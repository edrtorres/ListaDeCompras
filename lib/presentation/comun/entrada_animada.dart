import 'dart:async';

import 'package:flutter/material.dart';

/// Cómo entra un elemento, como las animaciones suaves del diseño.
enum TipoEntrada {
  /// Sube desde abajo (listas y tarjetas).
  subir,

  /// Baja desde arriba (encabezados).
  bajar,

  /// Crece un poco (tarjeta principal).
  acercar,
}

/// Aparece con un desvanecido y un movimiento corto, después de [retraso].
/// Con "reducir movimiento" se muestra quieto desde el inicio.
class EntradaAnimada extends StatefulWidget {
  const EntradaAnimada({
    super.key,
    required this.child,
    this.tipo = TipoEntrada.subir,
    this.retraso = Duration.zero,
  });

  /// Retraso escalonado para el elemento [indice] de una lista
  /// (como `.fx-list` del diseño: +60 ms cada uno, hasta el octavo).
  static Duration escalonado(int indice) =>
      Duration(milliseconds: 300 + 120 * (indice.clamp(0, 7)));

  final Widget child;
  final TipoEntrada tipo;
  final Duration retraso;

  @override
  State<EntradaAnimada> createState() => _EntradaAnimadaState();
}

class _EntradaAnimadaState extends State<EntradaAnimada>
    with SingleTickerProviderStateMixin {
  late final AnimationController _control = AnimationController(
    vsync: this,
    duration: Duration(
      milliseconds: widget.tipo == TipoEntrada.acercar ? 1200 : 1000,
    ),
  );
  bool _iniciado = false;
  Timer? _espera;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_iniciado) return;
    _iniciado = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _control.value = 1;
    } else {
      _espera = Timer(widget.retraso, _control.forward);
    }
  }

  @override
  void dispose() {
    _espera?.cancel();
    _control.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curva = CurvedAnimation(
      parent: _control,
      curve: widget.tipo == TipoEntrada.acercar
          ? const Cubic(.2, 1.2, .4, 1)
          : const Cubic(.2, .9, .3, 1),
    );
    return AnimatedBuilder(
      animation: curva,
      child: widget.child,
      builder: (context, hijo) {
        final t = curva.value;
        final desplazamiento = switch (widget.tipo) {
          TipoEntrada.subir => Offset(0, 18 * (1 - t)),
          TipoEntrada.bajar => Offset(0, -12 * (1 - t)),
          TipoEntrada.acercar => Offset(0, 10 * (1 - t)),
        };
        final escala = widget.tipo == TipoEntrada.acercar ? .94 + .06 * t : 1.0;
        return Opacity(
          opacity: _control.value,
          child: Transform.translate(
            offset: desplazamiento,
            child: Transform.scale(scale: escala, child: hijo),
          ),
        );
      },
    );
  }
}
