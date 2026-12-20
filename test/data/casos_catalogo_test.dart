import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:listadecompras/data/base_datos/base_datos.dart';
import 'package:listadecompras/data/repositorios/repositorio_catalogo_drift.dart';
import 'package:listadecompras/domain/casos_de_uso/casos_catalogo.dart';
import 'package:listadecompras/domain/comun/resultado.dart';
import 'package:listadecompras/domain/valores/categoria.dart';
import 'package:listadecompras/domain/valores/unidad.dart';

void main() {
  late BaseDatos bd;
  late RepositorioCatalogoDrift repo;
  late CasosCatalogo casos;
  final ahora = DateTime(2026, 12, 20);

  setUp(() {
    bd = BaseDatos(NativeDatabase.memory());
    repo = RepositorioCatalogoDrift(bd);
    casos = CasosCatalogo(repo, reloj: () => ahora);
  });
  tearDown(() => bd.close());

  Future<int> tienda(String nombre) => bd
      .into(bd.tiendas)
      .insert(
        TiendasCompanion.insert(
          nombre: nombre,
          nombreNormalizado: nombre.toLowerCase(),
          creadaEn: ahora,
          activa: const Value(true),
        ),
      );

  Future<void> precios(int tiendaId, int cuantos) async {
    for (var i = 0; i < cuantos; i++) {
      final producto = (await casos.crearProducto(
        nombre: 'P$tiendaId-$i',
        categoria: Categoria.otros,
        unidad: Unidad.unidad,
      ) as Exito<int>).valor;
      await casos.guardarPrecio(
        productoId: producto,
        tiendaId: tiendaId,
        monto: '10',
        cantidad: '1',
        unidad: Unidad.unidad,
      );
    }
  }

  Future<Set<String>> activas() async => {
    for (final t in await repo.observarTiendas().first)
      if (t.activa) t.nombre,
  };

  group('RN-72 · Tiendas al bajar de Pro', () {
    test('quedan las de más precios y al volver a Pro se reactivan', () async {
      final a = await tienda('Antorcha');
      final b = await tienda('Bodega');
      final c = await tienda('Colonia');
      await precios(a, 1);
      await precios(b, 3);
      await precios(c, 2);

      await casos.ajustarTiendasAlEstadoPro(esPro: false);
      expect(await activas(), {'Bodega', 'Colonia'});
      // Las inactivas conservan sus precios.
      expect(await bd.select(bd.precios).get(), hasLength(6));

      // El usuario elige: no puede activar una tercera sin desactivar otra.
      final r = await casos.cambiarTiendaActiva(a, activa: true, esPro: false);
      expect((r as Fallo<void>).mensaje, CasosCatalogo.avisoElegirTiendas);
      await casos.cambiarTiendaActiva(c, activa: false, esPro: false);
      await casos.cambiarTiendaActiva(a, activa: true, esPro: false);
      // Ajustar otra vez respeta la elección (ya está dentro del límite).
      await casos.ajustarTiendasAlEstadoPro(esPro: false);
      expect(await activas(), {'Antorcha', 'Bodega'});

      await casos.ajustarTiendasAlEstadoPro(esPro: true);
      expect(await activas(), {'Antorcha', 'Bodega', 'Colonia'});
    });
  });

  group('RN-37 · Borrar producto', () {
    test('sin listas activas se puede borrar', () async {
      final p = (await casos.crearProducto(
        nombre: 'Pan',
        categoria: Categoria.otros,
        unidad: Unidad.unidad,
      ) as Exito<int>).valor;
      expect(await casos.listasQueImpidenBorrar(p), isEmpty);
      expect(await casos.borrarProducto(p), isA<Exito<void>>());
    });
  });
}
