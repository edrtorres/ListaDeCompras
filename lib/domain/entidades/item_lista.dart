import '../valores/cantidad.dart';
import '../valores/categoria.dart';
import '../valores/dinero.dart';
import '../valores/origen_precio.dart';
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
    this.precioEstimado,
    this.origenPrecio,
    this.precioPagado,
  });

  final int id;
  final int listaId;

  /// Nulo solo si el producto se borró del catálogo (RN-37).
  final int? productoId;
  final String nombre;
  final Cantidad cantidad;
  final Unidad unidad;
  final Categoria categoria;

  /// RN-28: se asigna al agregar (último + 1) y cambia solo al arrastrar.
  final int orden;
  final bool marcado;
  final DateTime agregadoEn;

  /// RN-25: precio de 1 unidad de la lista, con su origen.
  final Dinero? precioEstimado;
  final OrigenPrecio? origenPrecio;

  /// RN-82 (Etapa 5).
  final Dinero? precioPagado;
}
