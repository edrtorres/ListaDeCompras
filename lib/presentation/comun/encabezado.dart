import 'package:flutter/material.dart';

import 'entrada_animada.dart';

/// Encabezado de una sección: texto pequeño arriba y título grande.
class Encabezado extends StatelessWidget {
  const Encabezado({super.key, required this.titulo, this.subtitulo});

  final String titulo;
  final String? subtitulo;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return EntradaAnimada(
      tipo: TipoEntrada.bajar,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (subtitulo != null)
            Text(
              subtitulo!,
              style: TextStyle(
                fontSize: 14,
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ),
          const SizedBox(height: 4),
          Semantics(
            header: true,
            child: Text(titulo, style: tema.textTheme.headlineMedium),
          ),
        ],
      ),
    );
  }
}
