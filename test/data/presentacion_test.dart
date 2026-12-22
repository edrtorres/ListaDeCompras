import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:listadecompras/data/base_datos/base_datos.dart';
import 'package:listadecompras/data/base_datos/presentacion.dart';
import 'package:listadecompras/domain/valores/categoria.dart';
import 'package:listadecompras/domain/valores/unidad.dart';

void main() {
  late BaseDatos bd;
  final fecha = DateTime(2026, 12, 1);

  setUp(() => bd = BaseDatos(NativeDatabase.memory()));
  tearDown(() => bd.close());

  Future<int> tienda(String nombre) => bd
      .into(bd.tiendas)
      .insert(
        TiendasCompanion.insert(
          nombre: nombre,
          nombreNormalizado: nombre.toLowerCase(),
          creadaEn: fecha,
        ),
      );

  Future<void> precio(
    int producto,
    int tienda,
    int monto,
    int cant,
    Unidad u,
  ) => bd
      .into(bd.precios)
      .insert(
        PreciosCompanion.insert(
          productoId: producto,
          tiendaId: tienda,
          montoCentavos: monto,
          cantidadMilesimas: cant,
          unidad: u,
          fecha: fecha,
        ),
      );

  test('RN-34 · migración a la v6: los precios pasan a la presentación del '
      'producto', () async {
    final arroz = await bd
        .into(bd.productos)
        .insert(
          ProductosCompanion.insert(
            nombre: 'Arroz',
            nombreNormalizado: 'arroz',
            categoria: Categoria.granosYDespensa,
            unidadDefecto: Unidad.lb,
            creadoEn: fecha,
          ),
        );
    final a = await tienda('A');
    final b = await tienda('B');
    final c = await tienda('C');
    await precio(arroz, a, 11000, 5000, Unidad.lb); // L 110 por 5 lb
    await precio(arroz, b, 4500, 1000, Unidad.kg); // L 45 por 1 kg
    await precio(arroz, c, 300, 1000, Unidad.unidad); // otra dimensión

    await bd.transaction(() => normalizarPresentaciones(bd));

    final vigentes = {
      for (final p in await bd.select(bd.precios).get())
        p.tiendaId: (p.montoCentavos, p.cantidadMilesimas, p.unidad, p.fecha),
    };
    expect(vigentes, {
      a: (2200, 1000, Unidad.lb, fecha),
      // 45 × 0.45359237 = 20.4116... → L 20.41 (RN-55, una sola vez).
      b: (2041, 1000, Unidad.lb, fecha),
    });
    // Los tres anteriores quedan en el historial.
    expect(await bd.select(bd.historialPrecios).get(), hasLength(3));
  });
}
