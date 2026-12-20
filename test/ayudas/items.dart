import 'package:listadecompras/domain/entidades/item_lista.dart';
import 'package:listadecompras/domain/valores/cantidad.dart';
import 'package:listadecompras/domain/valores/categoria.dart';
import 'package:listadecompras/domain/valores/dinero.dart';
import 'package:listadecompras/domain/valores/unidad.dart';

/// Producto de lista para pruebas, con valores por defecto razonables.
ItemLista item(
  int id, {
  Categoria categoria = Categoria.otros,
  int orden = 1,
  bool marcado = false,
  int? costo,
  int milesimas = 1000,
  Unidad unidad = Unidad.unidad,
  int? productoId,
}) => ItemLista(
  id: id,
  listaId: 1,
  productoId: productoId ?? id,
  nombre: 'Producto $id',
  cantidad: Cantidad(milesimas),
  unidad: unidad,
  categoria: categoria,
  orden: orden,
  marcado: marcado,
  agregadoEn: DateTime(2026, 12, 19),
  costoEstimado: costo == null ? null : Dinero(costo),
);
