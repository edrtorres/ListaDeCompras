import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:listadecompras/data/base_datos/base_datos.dart';
import 'package:listadecompras/data/repositorios/repositorio_catalogo_drift.dart';
import 'package:listadecompras/data/repositorios/repositorio_listas_drift.dart';
import 'package:listadecompras/domain/casos_de_uso/casos_listas.dart';
import 'package:listadecompras/domain/casos_de_uso/casos_catalogo.dart';
import 'package:listadecompras/domain/comun/resultado.dart';
import 'package:listadecompras/domain/constantes/valores_configurables.dart';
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
        esPro: true,
      ) as Exito<int>).valor;
      await casos.guardarPrecio(
        productoId: producto,
        tiendaId: tiendaId,
        monto: '10',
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

  group('RN-94 y RN-95 · Precios para el Resumen', () {
    test('vigentes de tiendas activas y el anterior de cada uno', () async {
      final maxi = await tienda('Maxi');
      final colonia = await tienda('Colonia');
      final arroz = (await casos.crearProducto(
        nombre: 'Arroz',
        categoria: Categoria.granosYDespensa,
        unidad: Unidad.lb,
        esPro: true,
      ) as Exito<int>).valor;
      await casos.guardarPrecio(productoId: arroz, tiendaId: maxi, monto: '20');
      await casos.guardarPrecio(productoId: arroz, tiendaId: maxi, monto: '25');
      await casos.guardarPrecio(
        productoId: arroz,
        tiendaId: colonia,
        monto: '22',
      );

      final datos = await repo.observarPreciosPanel().first;
      expect(datos.vigentes, hasLength(2));
      final cambio = datos.conAnterior.single;
      expect(cambio.productoNombre, 'Arroz');
      expect(cambio.actual.tiendaNombre, 'Maxi');
      expect(cambio.actual.montoCentavos, 2500);
      expect(cambio.anterior.montoCentavos, 2000);

      // Una tienda inactiva no entra.
      await repo.ponerTiendaActiva(colonia, false);
      expect((await repo.observarPreciosPanel().first).vigentes, hasLength(1));
    });
  });

  group('RN-37 · Borrar producto', () {
    test('sin listas activas se puede borrar', () async {
      final p = (await casos.crearProducto(
        nombre: 'Pan',
        categoria: Categoria.otros,
        unidad: Unidad.unidad,
        esPro: true,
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
          esPro: true,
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
      // RN-22 y RN-38: la presentación pasó a lb, así que la lista activa
      // pasa a lb (unidad no se puede convertir a peso).
      expect(enActiva.unidad, Unidad.lb);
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

  group('RN-75 · Catálogo en la versión gratis', () {
    test(
      'permite hasta MAX_PRODUCTOS_GRATIS productos; Pro no tiene límite',
      () async {
        for (var i = 0; i < ValoresConfigurables.maxProductosGratis; i++) {
          expect(
            await casos.crearProducto(
              nombre: 'P$i',
              categoria: Categoria.otros,
              unidad: Unidad.unidad,
              esPro: false,
            ),
            isA<Exito<int>>(),
          );
        }
        expect(await casos.puedeCrearProducto(esPro: false), isFalse);
        final r = await casos.crearProducto(
          nombre: 'Otro',
          categoria: Categoria.otros,
          unidad: Unidad.unidad,
          esPro: false,
        );
        expect((r as Fallo<int>).mensaje, CasosCatalogo.avisoLimiteProductos);
        expect(
          await casos.crearProducto(
            nombre: 'Otro',
            categoria: Categoria.otros,
            unidad: Unidad.unidad,
            esPro: true,
          ),
          isA<Exito<int>>(),
        );
      },
    );
  });

  group('RN-34 y RN-38 · Presentación del producto', () {
    Future<int> crear(
      String nombre,
      Unidad unidad, {
      String presentacion = '1',
    }) async => (await casos.crearProducto(
      nombre: nombre,
      categoria: Categoria.otros,
      unidad: unidad,
      presentacion: presentacion,
      esPro: true,
    ) as Exito<int>).valor;

    Future<Map<int, int>> vigentes(int productoId) async => {
      for (final p in await repo.preciosVigentesTodos(productoId))
        p.tiendaId!: p.montoCentavos,
    };

    test('RN-34 · el precio es solo el monto, por la presentación', () async {
      final id = await crear('Huevos', Unidad.unidad, presentacion: '30');
      final t = await tienda('Antorcha');
      final r = await casos.guardarPrecio(
        productoId: id,
        tiendaId: t,
        monto: '120',
      );
      expect(r, isA<Exito<void>>());
      final precio = (await repo.preciosDe(id)).single;
      expect(precio.montoCentavos, 12000);
      expect(precio.cantidadMilesimas, 30000);
      expect(precio.unidad, Unidad.unidad);
    });

    test('RN-34 · la presentación sigue RN-21 (entera en unidad)', () async {
      final r = await casos.crearProducto(
        nombre: 'Pan',
        categoria: Categoria.otros,
        unidad: Unidad.unidad,
        presentacion: '1.5',
        esPro: true,
      );
      expect(r, isA<Fallo<int>>());
    });

    test('RN-38 · misma dimensión: los precios se recalculan', () async {
      final id = await crear('Arroz', Unidad.lb);
      final t = await tienda('Antorcha');
      await casos.guardarPrecio(productoId: id, tiendaId: t, monto: '22');
      final r = await casos.editarProducto(
        id: id,
        nombre: 'Arroz',
        categoria: Categoria.otros,
        unidad: Unidad.lb,
        presentacion: '5',
      );
      expect(r, isA<Exito<void>>());
      expect(await vigentes(id), {t: 11000});
      // El precio anterior quedó en el historial.
      expect(await bd.select(bd.historialPrecios).get(), hasLength(1));
    });

    test('RN-38 · otra dimensión: el precio pasa al historial', () async {
      final id = await crear('Leche', Unidad.unidad);
      final t = await tienda('Antorcha');
      await casos.guardarPrecio(productoId: id, tiendaId: t, monto: '30');
      expect(await casos.preciosQueSePierden(id, Unidad.litro), 1);
      expect(await casos.preciosQueSePierden(id, Unidad.unidad), 0);
      await casos.editarProducto(
        id: id,
        nombre: 'Leche',
        categoria: Categoria.otros,
        unidad: Unidad.litro,
      );
      expect(await vigentes(id), isEmpty);
      expect(await bd.select(bd.historialPrecios).get(), hasLength(1));
    });

    test(
      'RN-38 · sin cambiar la presentación los precios no se tocan',
      () async {
        final id = await crear('Sal', Unidad.unidad);
        final t = await tienda('Antorcha');
        await casos.guardarPrecio(productoId: id, tiendaId: t, monto: '15');
        await casos.editarProducto(
          id: id,
          nombre: 'Sal fina',
          categoria: Categoria.otros,
          unidad: Unidad.unidad,
        );
        expect(await vigentes(id), {t: 1500});
        expect(await bd.select(bd.historialPrecios).get(), isEmpty);
      },
    );
  });
}
