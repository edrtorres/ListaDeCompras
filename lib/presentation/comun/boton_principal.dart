import 'package:flutter/material.dart';

import '../tema/tema_app.dart';

/// Botón principal verde intenso con brillo ("Nueva lista", "Agregar
/// producto"...). Con [onPressed] nulo se ve desactivado.
class BotonPrincipal extends StatelessWidget {
  const BotonPrincipal({
    super.key,
    required this.etiqueta,
    required this.onPressed,
    this.icono,
    this.anchoCompleto = false,
  });

  final String etiqueta;
  final IconData? icono;
  final VoidCallback? onPressed;
  final bool anchoCompleto;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresApp;
    final sobreBoton = Theme.of(context).colorScheme.onPrimary;
    final activo = onPressed != null;
    return Semantics(
      button: true,
      enabled: activo,
      child: AnimatedOpacity(
        opacity: activo ? 1 : .5,
        duration: const Duration(milliseconds: 200),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: colores.botonPrincipal,
            borderRadius: BorderRadius.circular(28),
            boxShadow: activo ? colores.sombraBotonPrincipal : null,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(28),
              onTap: onPressed,
              child: SizedBox(
                height: 56,
                width: anchoCompleto ? double.infinity : null,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: Row(
                    mainAxisSize: anchoCompleto
                        ? MainAxisSize.max
                        : MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (icono != null) ...[
                        Icon(icono, color: sobreBoton),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        etiqueta,
                        style: TextStyle(
                          color: sobreBoton,
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                    ],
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
