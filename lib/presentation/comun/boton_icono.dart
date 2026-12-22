import 'package:flutter/material.dart';

import '../textos/textos_app.dart';

/// Cómo se ve un [BotonIcono].
enum EstiloBoton {
  /// Acción principal (guardar, aceptar): verde intenso.
  principal,

  /// Acción destacada de una pantalla (Dónde comprar): lima.
  destacado,

  /// Acción secundaria (cancelar, cerrar): verde suave.
  secundario,

  /// Acción que borra algo: color de error.
  peligro,
}

/// Botón redondo solo con ícono (Edwin, 2026-12-21: los botones no llevan
/// texto). El nombre va en el tooltip, que TalkBack lee y que las pruebas
/// buscan con `find.byTooltip`. Mide 56 dp (más que los 48 de RN-87).
class BotonIcono extends StatelessWidget {
  const BotonIcono({
    super.key,
    required this.icono,
    required this.etiqueta,
    required this.onPressed,
    this.estilo = EstiloBoton.principal,
    this.conTooltip = true,
  });

  /// Botón "Cancelar" (✕) que cierra la hoja sin devolver nada.
  factory BotonIcono.cancelar(BuildContext context, {Object? resultado}) =>
      BotonIcono(
        icono: Icons.close_rounded,
        etiqueta: context.t.cancelar,
        estilo: EstiloBoton.secundario,
        onPressed: () => Navigator.pop(context, resultado),
      );

  final IconData icono;
  final String etiqueta;
  final VoidCallback? onPressed;
  final EstiloBoton estilo;

  /// Sin tooltip el nombre va solo para TalkBack. Hace falta fuera del
  /// Navigator (la guía, RN-17), donde no hay Overlay para el tooltip.
  final bool conTooltip;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final forma = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size.square(56)),
      fixedSize: const WidgetStatePropertyAll(Size.square(56)),
      iconSize: const WidgetStatePropertyAll(28),
    );
    final icon = Icon(icono);
    final boton = _boton(esquema, forma, icon);
    if (conTooltip) return boton;
    return Semantics(
      button: true,
      label: etiqueta,
      excludeSemantics: true,
      child: boton,
    );
  }

  Widget _boton(ColorScheme esquema, ButtonStyle forma, Widget icon) {
    final tooltip = conTooltip ? etiqueta : null;
    return switch (estilo) {
      EstiloBoton.principal => IconButton.filled(
        tooltip: tooltip,
        style: forma,
        onPressed: onPressed,
        icon: icon,
      ),
      EstiloBoton.secundario => IconButton.filledTonal(
        tooltip: tooltip,
        style: forma.merge(
          IconButton.styleFrom(
            backgroundColor: esquema.surfaceContainerLowest,
            foregroundColor: esquema.onSurface,
          ),
        ),
        onPressed: onPressed,
        icon: icon,
      ),
      EstiloBoton.destacado => IconButton.filled(
        tooltip: tooltip,
        style: forma.merge(
          IconButton.styleFrom(
            backgroundColor: esquema.secondary,
            foregroundColor: esquema.onSecondary,
          ),
        ),
        onPressed: onPressed,
        icon: icon,
      ),
      EstiloBoton.peligro => IconButton.filled(
        tooltip: tooltip,
        style: forma.merge(
          IconButton.styleFrom(
            backgroundColor: esquema.error,
            foregroundColor: esquema.onError,
          ),
        ),
        onPressed: onPressed,
        icon: icon,
      ),
    };
  }
}
