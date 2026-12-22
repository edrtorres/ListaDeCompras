import '../valores/cantidad.dart';
import '../valores/categoria.dart';
import '../valores/dinero.dart';
import '../valores/unidad.dart';

/// Un producto dentro de una lista (RN-20 a RN-28).
final class ItemLista {
  const ItemLista({
    required this.id,
    required this.listaId,
    required this.productoId,
    required this.nombre,
    required this.cantidad,
    required this.unidad,
    required this.categoria,
    required this.orden,
    required this.marcado,
    required this.agregadoEn,
    this.costoEstimado,
    this.tiendaEstimado,
    this.unidadProducto,
  });

  final int id;
  final int listaId;

  /// Nulo solo si el producto se borró del catálogo (RN-37).
  final int? productoId;
  final String nombre;
  final Cantidad cantidad;
  final Unidad unidad;
  final Categoria categoria;

  /// RN-28: se asigna al agregar (último + 1); no se reordena a mano.
  final int orden;
  final bool marcado;
  final DateTime agregadoEn;

  /// RN-25: costo de la cantidad de la lista al menor precio compatible.
  final Dinero? costoEstimado;

  /// RN-25: tienda de donde sale [costoEstimado].
  final String? tiendaEstimado;

  /// RN-22 y RN-34: unidad de la presentación del producto en el catálogo
  /// (nula si se borró). En la lista solo se ofrecen unidades compatibles.
  final Unidad? unidadProducto;
}
