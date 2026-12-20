import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:listadecompras/data/base_datos/base_datos.dart';
import 'package:listadecompras/data/repositorios/repositorio_catalogo_drift.dart';
import 'package:listadecompras/data/repositorios/repositorio_listas_drift.dart';
import 'package:listadecompras/domain/casos_de_uso/casos_listas.dart';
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

  group('RN-38 · Editar un producto del catálogo', () {
    Future<int> crear(String nombre, Categoria categoria) async =>
        (await casos.crearProducto(
          nombre: nombre,
          categoria: categoria,
          unidad: Unidad.unidad,
        ) as Exito<int>).valor;

    test('cambia nombre, categoría y unidad', () async {
      final id = await crear('Lech', Categoria.otros);
      final r = await casos.editarProducto(
        id: id,
        nombre: '  Leche ',
        categoria: Categoria.lacteosYHuevos,
        unidad: Unidad.litro,
      );
      expect(r, isA<Exito<void>>());
      final p = (await repo.producto(id))!;
      expect(p.nombre, 'Leche');
      expect(p.categoria, Categoria.lacteosYHuevos);
      expect(p.unidadDefecto, Unidad.litro);
    });

    test('RN-20 · no permite un nombre que ya tiene otro producto', () async {
      await crear('Plátano', Categoria.frutasYVerduras);
      final id = await crear('Banano', Categoria.frutasYVerduras);
      final r = await casos.editarProducto(
        id: id,
        nombre: 'platano',
        categoria: Categoria.frutasYVerduras,
        unidad: Unidad.unidad,
      );
      expect((r as Fallo).mensaje, 'Ya existe el producto Plátano');
      // Cambiar solo mayúsculas del propio nombre sí se permite.
      expect(
        await casos.editarProducto(
          id: id,
          nombre: 'BANANO',
          categoria: Categoria.frutasYVerduras,
          unidad: Unidad.unidad,
        ),
        isA<Exito<void>>(),
      );
    });

    test('se ve en las listas activas, no en las archivadas', () async {
      final listas = CasosListas(
        RepositorioListasDrift(bd),
        reloj: () => ahora,
      );
      final id = await crear('Queso', Categoria.otros);
      final activa =
          (await listas.crearLista('Activa', esPro: true) as Exito<int>).valor;
      final archivada =
          (await listas.crearLista('Vieja', esPro: true) as Exito<int>).valor;
      const f = FormularioProducto(cantidad: '1', unidad: Unidad.unidad);
      await listas.agregarProducto(activa, id, f);
      await listas.agregarProducto(archivada, id, f);
      await listas.terminarCompra(
        archivada,
        pasarPendientes: false,
        esPro: true,
      );

      await casos.editarProducto(
        id: id,
        nombre: 'Queso seco',
        categoria: Categoria.lacteosYHuevos,
        unidad: Unidad.lb,
      );

      final repoListas = RepositorioListasDrift(bd);
      final enActiva = (await repoListas.itemsDeLista(activa)).single;
      expect(enActiva.nombre, 'Queso seco');
      expect(enActiva.categoria, Categoria.lacteosYHuevos);
      // La unidad de la lista no cambia.
      expect(enActiva.unidad, Unidad.unidad);
      final enArchivada = (await repoListas.itemsDeLista(archivada)).single;
      expect(enArchivada.nombre, 'Queso');
      expect(enArchivada.categoria, Categoria.otros);
    });
  });

  group('RN-30 · Cambiar el nombre de una tienda', () {
    test('valida y no permite repetir', () async {
      final a = await tienda('Antorcha');
      await tienda('Bodega');
      expect(
        (await casos.renombrarTienda(a, 'bodega') as Fallo).mensaje,
        'Ya existe una tienda con ese nombre',
      );
      expect(await casos.renombrarTienda(a, '  '), isA<Fallo<void>>());
      expect(await casos.renombrarTienda(a, 'La Antorcha'), isA<Exito<void>>());
      final nombres = {
        for (final t in await repo.observarTiendas().first) t.nombre,
      };
      expect(nombres, {'La Antorcha', 'Bodega'});
    });
  });
}
