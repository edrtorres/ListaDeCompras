import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:listadecompras/data/base_datos/base_datos.dart';
import 'package:listadecompras/domain/valores/categoria.dart';
import 'package:listadecompras/domain/valores/unidad.dart';

void main() {
  late BaseDatos bd;

  setUp(() => bd = BaseDatos(NativeDatabase.memory()));
  tearDown(() => bd.close());

  Future<int> crearProducto(String nombre) => bd
      .into(bd.productos)
      .insert(
        ProductosCompanion.insert(
          nombre: nombre,
          nombreNormalizado: nombre.toLowerCase(),
          categoria: Categoria.frutasYVerduras,
          unidadDefecto: Unidad.lb,
          creadoEn: DateTime(2026, 12, 20),
        ),
      );

  Future<int> crearTienda(String nombre) => bd
      .into(bd.tiendas)
      .insert(
        TiendasCompanion.insert(
          nombre: nombre,
          nombreNormalizado: nombre.toLowerCase(),
          creadaEn: DateTime(2026, 12, 20),
        ),
      );

  PreciosCompanion precio(int producto, int tienda, int centavos) =>
      PreciosCompanion.insert(
        productoId: producto,
        tiendaId: tienda,
        montoCentavos: centavos,
        cantidadMilesimas: 1000,
        unidad: Unidad.lb,
        fecha: DateTime(2026, 12, 20),
      );

  test('guarda montos y cantidades como enteros', () async {
    final producto = await crearProducto('Plátano');
    final tienda = await crearTienda('La Colonia');
    await bd.into(bd.precios).insert(precio(producto, tienda, 4500));

    final guardado = await bd.select(bd.precios).getSingle();
    expect(guardado.montoCentavos, 4500);
    expect(guardado.cantidadMilesimas, 1000);
    expect(guardado.unidad, Unidad.lb);
  });

  test('RN-31 · un solo precio vigente por producto y tienda', () async {
    final producto = await crearProducto('Arroz');
    final tienda = await crearTienda('Walmart');
    await bd.into(bd.precios).insert(precio(producto, tienda, 2000));

    expect(
      () => bd.into(bd.precios).insert(precio(producto, tienda, 2100)),
      throwsA(isA<SqliteException>()),
    );
  });

  test('RN-30 · borrar una tienda borra sus precios', () async {
    final producto = await crearProducto('Leche');
    final tienda = await crearTienda('Despensa Familiar');
    await bd.into(bd.precios).insert(precio(producto, tienda, 3200));

    await (bd.delete(bd.tiendas)..where((t) => t.id.equals(tienda))).go();

    expect(await bd.select(bd.precios).get(), isEmpty);
  });
}
