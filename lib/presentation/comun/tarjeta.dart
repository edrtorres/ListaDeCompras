import 'package:flutter/material.dart';

import '../tema/tema_app.dart';

/// Tarjeta blanca con sombra suave. Los colores salen del tema.
class Tarjeta extends StatelessWidget {
  const Tarjeta({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radio = 18,
    this.conBorde = false,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radio;
  final bool conBorde;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: esquema.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(radio),
        border: conBorde ? Border.all(color: esquema.outlineVariant) : null,
        boxShadow: context.coloresApp.sombraTarjeta,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(radio),
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
