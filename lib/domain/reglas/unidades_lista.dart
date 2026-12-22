import '../constantes/valores_configurables.dart';
import '../valores/cantidad.dart';
import '../valores/unidad.dart';

/// Unidades que se ofrecen para un producto en una lista (RN-22, RN-34).
abstract final class UnidadesLista {
  /// RN-22: solo las unidades de la misma dimensión que la presentación del
  /// producto ([delProducto]); sin producto (borrado del catálogo), todas.
  static List<Unidad> compatibles(Unidad? delProducto) {
    if (delProducto == null) return Unidad.values;
    return [
      for (final u in Unidad.values)
        if (u.dimension == delProducto.dimension) u,
    ];
  }

  /// RN-22: la unidad [preferida] (la última usada) si es compatible con la
  /// presentación del producto; si no, la de la presentación.
  static Unidad porDefecto({
    required Unidad? preferida,
    required Unidad delProducto,
  }) => preferida != null && preferida.dimension == delProducto.dimension
      ? preferida
      : delProducto;

  /// RN-22 y RN-38: lleva un producto de la lista a la presentación del
  /// producto cuando cambió de dimensión. Si la unidad sigue siendo
  /// compatible no cambia nada; si no, pasa a [delProducto] y, si esa unidad
  /// no admite decimales, la cantidad sube al entero siguiente (RN-21).
  static ({Cantidad cantidad, Unidad unidad}) ajustar(
    Cantidad cantidad,
    Unidad unidad,
    Unidad delProducto,
  ) {
    if (unidad.dimension == delProducto.dimension) {
      return (cantidad: cantidad, unidad: unidad);
    }
    const escala = ValoresConfigurables.escalaCantidad;
    final entera = cantidad.milesimas % escala == 0;
    final nueva =
        ValoresConfigurables.unidadesEnteras.contains(delProducto) && !entera
        ? Cantidad((cantidad.milesimas ~/ escala + 1) * escala)
        : cantidad;
    return (cantidad: nueva, unidad: delProducto);
  }
}
