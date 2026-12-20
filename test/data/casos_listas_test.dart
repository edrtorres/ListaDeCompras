import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:listadecompras/data/base_datos/base_datos.dart';
import 'package:listadecompras/data/repositorios/repositorio_listas_drift.dart';
import 'package:listadecompras/domain/casos_de_uso/casos_listas.dart';
import 'package:listadecompras/domain/comun/resultado.dart';
import 'package:listadecompras/domain/entidades/item_lista.dart';
import 'package:listadecompras/domain/valores/cantidad.dart';
import 'package:listadecompras/domain/valores/categoria.dart';
import 'package:listadecompras/domain/valores/dinero.dart';
import 'package:listadecompras/domain/valores/origen_precio.dart';
import 'package:listadecompras/domain/valores/unidad.dart';

void main() {
  late BaseDatos bd;
  late RepositorioListasDrift repo;
  late CasosListas casos;
  var ahora = DateTime(2026, 12, 19, 10);

  setUp(() {
    bd = BaseDatos(NativeDatabase.memory());
    repo = RepositorioListasDrift(bd);
    ahora = DateTime(2026, 12, 19, 10);
    casos = CasosListas(repo, reloj: () => ahora);
  });
  tearDown(() => bd.close());

  Future<int> nuevaLista([String nombre = 'Súper']) async =>
      (await casos.crearLista(nombre, esPro: false) as Exito<int>).valor;

  FormularioProducto form(
    String nombre, {
    String cantidad = '1',
    Unidad unidad = Unidad.unidad,
    Categoria categoria = Categoria.otros,
    String precio = '',
    bool precioEditado = true,
  }) => FormularioProducto(
    nombre: nombre,
    cantidad: cantidad,
    unidad: unidad,
    categoria: categoria,
    precio: precio,
    precioEditado: precioEditado,
  );

  Future<void> agregar(int lista, FormularioProducto f) async {
    final r = await casos.agregarProducto(lista, f);
    expect(r, isA<Exito<void>>(), reason: r is Fallo ? r.mensaje : null);
  }

  Future<List<ItemLista>> items(int lista) async =>
      (await repo.itemsDeLista(lista))..sort((a, b) => a.id.compareTo(b.id));

  Future<void> precioEnTienda(
    String producto,
    int centavos,
    int milesimas,
    Unidad unidad, {
    String tienda = 'La Colonia',
    bool activa = true,
  }) async {
    final p = await (bd.select(
      bd.productos,
    )..where((t) => t.nombre.equals(producto))).getSingle();
    final t = await bd
        .into(bd.tiendas)
        .insert(
          TiendasCompanion.insert(
            nombre: tienda,
            nombreNormalizado: tienda.toLowerCase(),
            creadaEn: ahora,
            activa: Value(activa),
          ),
        );
    await bd
        .into(bd.precios)
        .insert(
          PreciosCompanion.insert(
            productoId: p.id,
            tiendaId: t,
            montoCentavos: centavos,
            cantidadMilesimas: milesimas,
            unidad: unidad,
            fecha: ahora,
          ),
        );
  }

  group('RN-10 y RN-12 · Crear listas', () {
    test('valida el nombre', () async {
      expect(await casos.crearLista('  ', esPro: false), isA<Fallo<int>>());
    });

    test('la versión gratis permite 3 listas activas', () async {
      for (var i = 0; i < 3; i++) {
        await nuevaLista('Lista $i');
      }
      final cuarta = await casos.crearLista('Otra', esPro: false);
      expect(cuarta, isA<Fallo<int>>());
      expect(
        (cuarta as Fallo).mensaje,
        'La versión gratis permite 3 listas activas. '
        'Termina o elimina una para crear otra',
      );
      expect(await casos.crearLista('Otra', esPro: true), isA<Exito<int>>());
    });

    test('RN-15 · las archivadas no cuentan para el límite', () async {
      final a = await nuevaLista('A');
      await nuevaLista('B');
      await nuevaLista('C');
      await casos.terminarCompra(a, pasarPendientes: false, esPro: false);
      expect(await casos.crearLista('D', esPro: false), isA<Exito<int>>());
    });

    test('RN-11 · se permiten nombres repetidos', () async {
      await nuevaLista('Súper');
      expect(await casos.crearLista('Súper', esPro: false), isA<Exito<int>>());
    });
  });

  group('RN-20 a RN-25 · Agregar productos', () {
    test(
      'RN-20 · reutiliza el producto del catálogo por nombre normalizado',
      () async {
        final lista = await nuevaLista();
        await agregar(
          lista,
          form('Plátano', categoria: Categoria.frutasYVerduras),
        );
        final otra = await nuevaLista('Otra');
        await agregar(otra, form('platano '));
        final productos = await bd.select(bd.productos).get();
        expect(productos, hasLength(1));
        expect(productos.single.nombre, 'Plátano');
        expect((await items(otra)).single.productoId, productos.single.id);
      },
    );

    test('RN-21 · valida la cantidad según la unidad', () async {
      final lista = await nuevaLista();
      final r = await casos.agregarProducto(
        lista,
        form('Aguacate', cantidad: '1.5', unidad: Unidad.unidad),
      );
      expect((r as Fallo).mensaje, 'En unidad la cantidad debe ser entera');
      // Nada quedó guardado, ni siquiera el producto en el catálogo.
      expect(await bd.select(bd.productos).get(), isEmpty);
    });

    test(
      'RN-22 y RN-23 · por defecto, la última unidad y la categoría',
      () async {
        final lista = await nuevaLista();
        expect(await casos.valoresPorDefecto('Leche'), isNull);
        await agregar(
          lista,
          form(
            'Leche',
            unidad: Unidad.litro,
            categoria: Categoria.lacteosYHuevos,
          ),
        );
        ahora = ahora.add(const Duration(minutes: 1));
        await agregar(lista, form('Leche', unidad: Unidad.galon));
        final defecto = await casos.valoresPorDefecto('  LECHE');
        expect(defecto!.unidad, Unidad.galon);
        expect(defecto.categoria, Categoria.lacteosYHuevos);
      },
    );

    test(
      'RN-24 · misma unidad suma y conserva el orden; otra unidad va aparte',
      () async {
        final lista = await nuevaLista();
        await agregar(lista, form('Tomate', cantidad: '2', unidad: Unidad.lb));
        await agregar(lista, form('Cebolla'));
        await agregar(
          lista,
          form('tomate', cantidad: '1.5', unidad: Unidad.lb),
        );
        await agregar(
          lista,
          form('Tomate', cantidad: '3', unidad: Unidad.unidad),
        );

        final todos = await items(lista);
        expect(todos, hasLength(3));
        expect(todos[0].cantidad, const Cantidad(3500));
        expect(todos[0].orden, 1);
        expect(todos[1].orden, 2);
        expect(todos[2].unidad, Unidad.unidad);
        expect(todos[2].orden, 3);
      },
    );

    test('RN-24 · la suma no pasa de 999', () async {
      final lista = await nuevaLista();
      await agregar(lista, form('Arroz', cantidad: '998'));
      final r = await casos.agregarProducto(
        lista,
        form('Arroz', cantidad: '2'),
      );
      expect(r, isA<Fallo<void>>());
      expect((await items(lista)).single.cantidad, const Cantidad(998000));
    });

    test('RN-25 · precio escrito: origen manual', () async {
      final lista = await nuevaLista();
      await agregar(lista, form('Leche', precio: '110'));
      final i = (await items(lista)).single;
      expect(i.precioEstimado, const Dinero(11000));
      expect(i.origenPrecio, OrigenPrecio.manual);
    });

    test(
      'RN-25 · sin precio escrito lo toma del catálogo, una sola vez',
      () async {
        final lista = await nuevaLista();
        await agregar(lista, form('Arroz', unidad: Unidad.kg));
        await bd.delete(bd.itemsLista).go();
        await precioEnTienda('Arroz', 2000, 1000, Unidad.lb);

        await agregar(lista, form('Arroz', unidad: Unidad.kg));
        final i = (await items(lista)).single;
        expect(i.precioEstimado, const Dinero(4409));
        expect(i.origenPrecio, OrigenPrecio.catalogo);

        // Si cambia el catálogo, el precio de la lista no cambia solo.
        await bd
            .update(bd.precios)
            .write(const PreciosCompanion(montoCentavos: Value(3000)));
        expect((await items(lista)).single.precioEstimado, const Dinero(4409));
      },
    );

    test('RN-25 y RN-72 · no usa precios de tiendas inactivas', () async {
      final lista = await nuevaLista();
      await agregar(lista, form('Café'));
      await bd.delete(bd.itemsLista).go();
      await precioEnTienda('Café', 9000, 1000, Unidad.unidad, activa: false);
      await agregar(lista, form('Café'));
      expect((await items(lista)).single.precioEstimado, isNull);
    });

    test(
      'RN-25 · "Actualizar precios" solo toca los de origen catálogo',
      () async {
        final lista = await nuevaLista();
        await agregar(lista, form('Arroz'));
        await agregar(lista, form('Frijoles'));
        await bd.delete(bd.itemsLista).go();
        await precioEnTienda('Arroz', 2000, 1000, Unidad.unidad, tienda: 'A');
        await precioEnTienda(
          'Frijoles',
          3000,
          1000,
          Unidad.unidad,
          tienda: 'B',
        );
        await agregar(lista, form('Arroz'));
        await agregar(lista, form('Frijoles', precio: '25'));

        await bd
            .update(bd.precios)
            .write(const PreciosCompanion(montoCentavos: Value(1800)));
        expect(await casos.actualizarPreciosDesdeCatalogo(lista), 1);
        final todos = await items(lista);
        expect(todos[0].precioEstimado, const Dinero(1800));
        expect(todos[1].precioEstimado, const Dinero(2500));
        expect(todos[1].origenPrecio, OrigenPrecio.manual);
      },
    );

    test('no se agrega a una lista archivada', () async {
      final lista = await nuevaLista();
      await casos.terminarCompra(lista, pasarPendientes: false, esPro: false);
      expect(
        await casos.agregarProducto(lista, form('Pan')),
        isA<Fallo<void>>(),
      );
    });
  });

  group('Editar productos', () {
    test('cambia cantidad, unidad, categoría y precio', () async {
      final lista = await nuevaLista();
      await agregar(lista, form('Queso', cantidad: '1', unidad: Unidad.lb));
      final id = (await items(lista)).single.id;
      final r = await casos.editarProducto(
        id,
        form(
          'Queso',
          cantidad: '1.25',
          unidad: Unidad.kg,
          categoria: Categoria.lacteosYHuevos,
          precio: '95.5',
        ),
      );
      expect(r, isA<Exito<void>>());
      final i = (await items(lista)).single;
      expect(i.cantidad, const Cantidad(1250));
      expect(i.unidad, Unidad.kg);
      expect(i.categoria, Categoria.lacteosYHuevos);
      expect(i.precioEstimado, const Dinero(9550));
      expect(i.origenPrecio, OrigenPrecio.manual);
    });

    test('borrar el precio deja el producto sin precio', () async {
      final lista = await nuevaLista();
      await agregar(lista, form('Pan', precio: '30'));
      final id = (await items(lista)).single.id;
      await casos.editarProducto(id, form('Pan'));
      final i = (await items(lista)).single;
      expect(i.precioEstimado, isNull);
      expect(i.origenPrecio, isNull);
    });

    test(
      'RN-24 · si queda igual a otra fila del mismo producto, se juntan',
      () async {
        final lista = await nuevaLista();
        await agregar(lista, form('Tomate', cantidad: '2', unidad: Unidad.lb));
        await agregar(
          lista,
          form('Tomate', cantidad: '3', unidad: Unidad.unidad),
        );
        final segunda = (await items(lista))[1].id;
        await casos.editarProducto(
          segunda,
          form('Tomate', cantidad: '1', unidad: Unidad.lb),
        );
        final todos = await items(lista);
        expect(todos, hasLength(1));
        expect(todos.single.cantidad, const Cantidad(3000));
        expect(todos.single.orden, 1);
      },
    );
  });

  group('RN-26 y RN-28 · Marcar y reordenar', () {
    test('marcar no cambia precio, cantidad ni orden', () async {
      final lista = await nuevaLista();
      await agregar(lista, form('Leche', cantidad: '2', precio: '40'));
      final antes = (await items(lista)).single;
      await casos.marcar(antes.id, marcado: true);
      final despues = (await items(lista)).single;
      expect(despues.marcado, isTrue);
      expect(despues.precioEstimado, antes.precioEstimado);
      expect(despues.cantidad, antes.cantidad);
      expect(despues.orden, antes.orden);
    });

    test('arrastrar guarda el orden nuevo', () async {
      final lista = await nuevaLista();
      for (final n in ['A', 'B', 'C']) {
        await agregar(lista, form(n));
      }
      await casos.reordenar(await items(lista), 2, 0);
      final porOrden = (await items(lista))
        ..sort((a, b) => a.orden.compareTo(b.orden));
      expect(porOrden.map((i) => i.nombre), ['C', 'A', 'B']);
    });
  });

  group('RN-15 · Terminar compra', () {
    test('archiva sin borrar', () async {
      final lista = await nuevaLista();
      await agregar(lista, form('Pan'));
      final r = await casos.terminarCompra(
        lista,
        pasarPendientes: false,
        esPro: false,
      );
      expect((r as Exito<int?>).valor, isNull);
      final l = await repo.lista(lista);
      expect(l!.archivada, isTrue);
      expect(l.archivadaEn, ahora);
      expect(await items(lista), hasLength(1));
    });

    test('pasa los pendientes a una lista nueva con el mismo nombre', () async {
      final lista = await nuevaLista('Súper de la semana');
      await agregar(lista, form('Pan', precio: '30'));
      await agregar(lista, form('Leche', cantidad: '2'));
      await agregar(lista, form('Café'));
      final pan = (await items(lista)).first;
      await casos.marcar(pan.id, marcado: true);

      final r = await casos.terminarCompra(
        lista,
        pasarPendientes: true,
        esPro: false,
      );
      final nueva = (r as Exito<int?>).valor!;
      expect((await repo.lista(nueva))!.nombre, 'Súper de la semana');
      final pasados = await items(nueva);
      expect(pasados.map((i) => i.nombre), ['Leche', 'Café']);
      expect(pasados.first.cantidad, const Cantidad(2000));
      expect(pasados.every((i) => !i.marcado), isTrue);
      // La original queda archivada con todo.
      expect(await items(lista), hasLength(3));
    });

    test(
      'RN-72 · por encima del límite no crea la lista y no archiva',
      () async {
        final listas = [
          for (var i = 0; i < 4; i++)
            (await casos.crearLista('L$i', esPro: true) as Exito<int>).valor,
        ];
        await agregar(listas.first, form('Pan'));
        final r = await casos.terminarCompra(
          listas.first,
          pasarPendientes: true,
          esPro: false,
        );
        expect(r, isA<Fallo<int?>>());
        expect((await repo.lista(listas.first))!.archivada, isFalse);
      },
    );

    test('borrar una lista borra sus productos', () async {
      final lista = await nuevaLista();
      await agregar(lista, form('Pan'));
      await casos.borrarLista(lista);
      expect(await repo.lista(lista), isNull);
      expect(await bd.select(bd.itemsLista).get(), isEmpty);
      // El producto sigue en el catálogo.
      expect(await bd.select(bd.productos).get(), hasLength(1));
    });
  });

  group('RN-27 · Compras frecuentes', () {
    test(
      'cuenta las veces que se agregó cada producto, sin los de la lista',
      () async {
        final a = await nuevaLista('A');
        final b = await nuevaLista('B');
        await agregar(a, form('Pan'));
        await agregar(b, form('Pan'));
        await agregar(a, form('Leche'));
        final c = await nuevaLista('C');
        await agregar(c, form('Leche'));
        final s = await casos.sugerencias(c);
        expect(s.map((p) => p.nombre), ['Pan']);
      },
    );

    test('solo los últimos 60 días', () async {
      final a = await nuevaLista('A');
      ahora = DateTime(2026, 9, 1);
      await agregar(a, form('Turrón'));
      ahora = DateTime(2026, 12, 19);
      final b = await nuevaLista('B');
      expect(await casos.sugerencias(b), isEmpty);
    });
  });

  group('Observar listas', () {
    test('emite las listas con sus productos', () async {
      final a = await nuevaLista('A');
      await nuevaLista('B');
      await agregar(a, form('Pan'));
      final listas = await repo.observarListas().first;
      expect(listas.map((l) => l.lista.nombre), ['A', 'B']);
      expect(listas.first.items, hasLength(1));
      expect(listas.last.items, isEmpty);
      final una = await repo.observarLista(a).first;
      expect(una!.items.single.nombre, 'Pan');
    });
  });
}
