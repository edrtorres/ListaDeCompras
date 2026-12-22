import 'package:flutter/material.dart';

import '../../domain/valores/categoria.dart';

/// Ícono de cada categoría (RN-23): se muestra en lugar de explicar. Es solo
/// presentación; el nombre de la categoría sigue siendo el texto.
extension IconoCategoria on Categoria {
  IconData get icono => switch (this) {
    Categoria.frutasYVerduras => Icons.eco_outlined,
    Categoria.lacteosYHuevos => Icons.egg_outlined,
    Categoria.carnes => Icons.kebab_dining_outlined,
    Categoria.granosYDespensa => Icons.rice_bowl_outlined,
    Categoria.limpieza => Icons.cleaning_services_outlined,
    Categoria.otros => Icons.category_outlined,
  };
}

/// Círculo verde suave con el ícono de la categoría.
class InsigniaCategoria extends StatelessWidget {
  const InsigniaCategoria({super.key, required this.categoria});

  final Categoria categoria;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: esquema.primary.withValues(alpha: .09),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(categoria.icono, color: esquema.primary, size: 22),
      ),
    );
  }
}
