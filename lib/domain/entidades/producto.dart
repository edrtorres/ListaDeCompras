import '../constantes/valores_configurables.dart';
import '../valores/cantidad.dart';
import '../valores/categoria.dart';
import '../valores/unidad.dart';

/// Producto del catálogo: uno por nombre normalizado (RN-20).
final class Producto {
  const Producto({
    required this.id,
    required this.nombre,
    required this.categoria,
    required this.unidadDefecto,
    this.presentacionMilesimas = ValoresConfigurables.escalaCantidad,
  });

  final int id;
  final String nombre;
  final Categoria categoria;

  /// RN-34: unidad de la presentación del producto ("1 lb", "30 unidad").
  /// Todos sus precios son por esta presentación.
  final Unidad unidadDefecto;

  /// RN-34: cantidad de la presentación, en milésimas (por defecto 1).
  final int presentacionMilesimas;

  Cantidad get presentacion => Cantidad(presentacionMilesimas);

  /// "1 lb", "30 unidades".
  String get textoPresentacion => presentacion.conUnidad(unidadDefecto);
}

/// Un precio vigente del catálogo con su presentación (RN-31, RN-34).
final class PrecioCatalogo {
  const PrecioCatalogo({
    required this.montoCentavos,
    required this.cantidadMilesimas,
    required this.unidad,
    required this.fecha,
    this.tiendaId,
    this.tiendaNombre,
  });

  final int montoCentavos;
  final int cantidadMilesimas;
  final Unidad unidad;
  final DateTime fecha;
  final int? tiendaId;
  final String? tiendaNombre;
}

/// Cuántas veces se agregó un producto a alguna lista (RN-27).
final class UsoProducto {
  const UsoProducto({
    required this.producto,
    required this.veces,
    required this.ultimaVez,
  });

  final Producto producto;
  final int veces;
  final DateTime ultimaVez;
}
