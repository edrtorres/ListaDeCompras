/// Los tres pasos de la guía de inicio, en el orden en que funciona la app
/// (RN-17): tienda → producto con precio → lista.
enum PasoInicio { tienda, precio, lista }

/// Qué pasos de RN-17 ya están hechos.
final class EstadoPrimerosPasos {
  const EstadoPrimerosPasos(this.hechos);

  final Set<PasoInicio> hechos;

  bool hecho(PasoInicio paso) => hechos.contains(paso);

  bool get completos => hechos.length == PasoInicio.values.length;

  /// El primer paso pendiente, el que se resalta.
  PasoInicio? get siguiente {
    for (final paso in PasoInicio.values) {
      if (!hecho(paso)) return paso;
    }
    return null;
  }
}

/// RN-17 · Primeros pasos.
abstract final class PrimerosPasos {
  /// Cada paso se marca solo cuando se cumple: al menos una tienda, al
  /// menos un precio guardado y al menos una lista con un producto.
  static EstadoPrimerosPasos calcular({
    required int tiendas,
    required int precios,
    required bool hayListaConProductos,
  }) => EstadoPrimerosPasos({
    if (tiendas > 0) PasoInicio.tienda,
    if (precios > 0) PasoInicio.precio,
    if (hayListaConProductos) PasoInicio.lista,
  });

  /// La guía guiada arranca sola la primera vez, salvo que los tres pasos
  /// ya estén hechos; después solo se abre con el "?" (queda guardado).
  static bool mostrar({
    required bool terminados,
    required EstadoPrimerosPasos estado,
  }) => !terminados && !estado.completos;
}
