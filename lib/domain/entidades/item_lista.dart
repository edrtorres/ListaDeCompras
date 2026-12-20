import '../reglas/aviso_unidad.dart';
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
    this.precioPagado,
    this.unidadesConPrecio = const {},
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

  /// RN-25: costo de la cantidad de la lista al menor precio compatible.
  final Dinero? costoEstimado;

  /// RN-82 (Etapa 5).
  final Dinero? precioPagado;

  /// RN-25: unidades de los precios vigentes en tiendas activas, para avisar
  /// cuando ninguno es compatible con la unidad de la lista.
  final Set<Unidad> unidadesConPrecio;

  /// RN-25: "hay precios por unidad, pero en la lista está en litros", o
  /// null si no hace falta avisar.
  String? get avisoUnidad => AvisoUnidad.texto(unidad, unidadesConPrecio);
}
