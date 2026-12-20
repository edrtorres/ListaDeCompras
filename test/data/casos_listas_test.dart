import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:listadecompras/data/base_datos/base_datos.dart';
import 'package:listadecompras/data/repositorios/repositorio_listas_drift.dart';
import 'package:listadecompras/domain/casos_de_uso/casos_listas.dart';
import 'package:listadecompras/domain/comun/resultado.dart';
import 'package:listadecompras/domain/entidades/lista_compartida.dart';
import 'package:listadecompras/domain/entidades/item_lista.dart';
import 'package:listadecompras/domain/valores/cantidad.dart';
import 'package:listadecompras/domain/valores/categoria.dart';
import 'package:listadecompras/domain/valores/dinero.dart';
import 'package:listadecompras/domain/valores/nombre.dart';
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

  /// Lo que se agrega: el nombre del producto del catálogo y el formulario.
  ({String nombre, Categoria categoria, FormularioProducto formulario}) form(
    String nombre, {
    String cantidad = '1',
    Unidad unidad = Unidad.unidad,
    Categoria categoria = Categoria.otros,
  }) => (
    nombre: nombre,
    categoria: categoria,
    formulario: FormularioProducto(cantidad: cantidad, unidad: unidad),
  );

  /// RN-29: el producto se crea antes en el catálogo (como lo haría el
  /// usuario en la pantalla del catálogo); si ya existe, se reutiliza.
  Future<int> enCatalogo(
    String nombre, {
    Categoria categoria = Categoria.otros,
    Unidad unidad = Unidad.unidad,
  }) async {
    final normalizado = Nombre.normalizar(nombre);
    final existente = await repo.productoPorNombreNormalizado(normalizado);
    if (existente != null) return existente.id;
    return repo.crearProducto(
      nombre: nombre.trim(),
      nombreNormalizado: normalizado,
      categoria: categoria,
      unidadDefecto: unidad,
      creadoEn: ahora,
    );
  }

  Future<Resultado<void>> intentar(
    int lista,
    ({String nombre, Categoria categoria, FormularioProducto formulario}) f,
  ) async => casos.agregarProducto(
    lista,
    await enCatalogo(
      f.nombre,
      categoria: f.categoria,
      unidad: f.formulario.unidad,
    ),
    f.formulario,
  );

  Future<void> agregar(
    int lista,
    ({String nombre, Categoria categoria, FormularioProducto formulario}) f,
  ) async {
    final r = await intentar(lista, f);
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

  group('RN-20 a RN-29 · Agregar productos', () {
    test('RN-29 y RN-23 · agrega el producto del catálogo con su nombre y '
        'categoría', () async {
      final platano = await enCatalogo(
        'Plátano',
        categoria: Categoria.frutasYVerduras,
      );
      final lista = await nuevaLista();
      final r = await casos.agregarProducto(
        lista,
        platano,
        const FormularioProducto(cantidad: '6', unidad: Unidad.unidad),
      );
      expect(r, isA<Exito<void>>());
      final item = (await items(lista)).single;
      expect(item.productoId, platano);
      expect(item.nombre, 'Plátano');
      expect(item.categoria, Categoria.frutasYVerduras);
    });

    test('RN-29 · en una lista no se crean productos', () async {
      final lista = await nuevaLista();
      final r = await casos.agregarProducto(
        lista,
        999,
        const FormularioProducto(cantidad: '1', unidad: Unidad.unidad),
      );
      expect((r as Fallo).mensaje, CasosListas.avisoNoEnCatalogo);
      expect(await bd.select(bd.productos).get(), isEmpty);
      expect(await items(lista), isEmpty);
    });

    test('RN-21 · valida la cantidad según la unidad', () async {
      final lista = await nuevaLista();
      final r = await intentar(
        lista,
        form('Aguacate', cantidad: '1.5', unidad: Unidad.unidad),
      );
      expect((r as Fallo).mensaje, 'En unidad la cantidad debe ser entera');
      expect(await items(lista), isEmpty);
    });

    test(
      'RN-22 · por defecto, la unidad del catálogo y luego la última usada',
      () async {
        final lista = await nuevaLista();
        final id = await enCatalogo('Leche', unidad: Unidad.litro);
        final leche = (await repo.producto(id))!;
        expect(await casos.unidadPorDefecto(leche), Unidad.litro);
        await agregar(lista, form('Leche', unidad: Unidad.litro));
        ahora = ahora.add(const Duration(minutes: 1));
        await agregar(lista, form('Leche', unidad: Unidad.galon));
        expect(await casos.unidadPorDefecto(leche), Unidad.galon);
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
      final r = await intentar(lista, form('Arroz', cantidad: '2'));
      expect(r, isA<Fallo<void>>());
      expect((await items(lista)).single.cantidad, const Cantidad(998000));
    });

    test('RN-25 · estima con el precio compatible más bajo y se actualiza al cambiar', () async {
      final lista = await nuevaLista();
      await agregar(lista, form('Arroz', cantidad: '2', unidad: Unidad.lb));
      await precioEnTienda('Arroz', 22000, 5000, Unidad.lb, tienda: 'Tienda A');
      await precioEnTienda('Arroz', 4500, 1000, Unidad.kg, tienda: 'Tienda B');

      expect((await items(lista)).single.costoEstimado, const Dinero(4082));

      final actualizado = Completer<void>();
      final suscripcion = repo.observarLista(lista).listen((datos) {
        if (datos?.items.single.costoEstimado == const Dinero(8800) &&
            !actualizado.isCompleted) {
          actualizado.complete();
        }
      });
      await Future<void>.delayed(Duration.zero);
      await (bd.update(bd.precios)
            ..where((precio) => precio.unidad.equalsValue(Unidad.kg)))
          .write(const PreciosCompanion(montoCentavos: Value(10000)));

      await actualizado.future.timeout(const Duration(seconds: 2));
      await suscripcion.cancel();
    });

    test('RN-25 y RN-72 · no usa precios de tiendas inactivas', () async {
      final lista = await nuevaLista();
      await agregar(lista, form('Café'));
      await precioEnTienda('Café', 9000, 1000, Unidad.unidad, activa: false);
      expect((await items(lista)).single.costoEstimado, isNull);
    });

    test('no se agrega a una lista archivada', () async {
      final lista = await nuevaLista();
      await casos.terminarCompra(lista, pasarPendientes: false, esPro: false);
      expect(await intentar(lista, form('Pan')), isA<Fallo<void>>());
    });
  });

  group('Editar productos', () {
    test(
      'cambia cantidad y unidad; la categoría es la del catálogo (RN-23)',
      () async {
        final lista = await nuevaLista();
        await agregar(
          lista,
          form(
            'Queso',
            cantidad: '1',
            unidad: Unidad.lb,
            categoria: Categoria.lacteosYHuevos,
          ),
        );
        final id = (await items(lista)).single.id;
        final r = await casos.editarProducto(
          id,
          form('Queso', cantidad: '1.25', unidad: Unidad.kg).formulario,
        );
        expect(r, isA<Exito<void>>());
        final i = (await items(lista)).single;
        expect(i.cantidad, const Cantidad(1250));
        expect(i.unidad, Unidad.kg);
        expect(i.categoria, Categoria.lacteosYHuevos);
      },
    );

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
          form('Tomate', cantidad: '1', unidad: Unidad.lb).formulario,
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
      await agregar(lista, form('Leche', cantidad: '2'));
      final antes = (await items(lista)).single;
      await casos.marcar(antes.id, marcado: true);
      final despues = (await items(lista)).single;
      expect(despues.marcado, isTrue);
      expect(despues.costoEstimado, antes.costoEstimado);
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
      await agregar(lista, form('Pan'));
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

  group('RN-65 a RN-67 · Importar archivos', () {
    ListaCompartida recibida(
      List<String> productos, {
      String nombre = 'Súper',
      Unidad unidad = Unidad.unidad,
    }) => ListaCompartida(
      nombre: nombre,
      productos: [
        for (final p in productos)
          ProductoCompartido(
            nombre: p,
            cantidadMilesimas: 1000,
            unidad: unidad,
            categoria: Categoria.otros,
          ),
      ],
    );

    Future<int> importar(ListaCompartida l, {int? combinar}) async {
      final r = await casos.importarLista(
        l,
        combinarListaId: combinar,
        esPro: false,
      );
      expect(
        r,
        isA<Exito<ResultadoImportar>>(),
        reason: r is Fallo<ResultadoImportar> ? r.mensaje : null,
      );
      return (r as Exito<ResultadoImportar>).valor.listaId;
    }

    test(
      'RN-28 · entran en el orden del archivo, con órdenes distintos',
      () async {
        final id = await importar(recibida(['Pan', 'Leche', 'Café']));
        final filas = await items(id);
        expect(filas.map((i) => i.nombre), ['Pan', 'Leche', 'Café']);
        expect(filas.map((i) => i.orden).toSet(), hasLength(3));
        await casos.reordenar(filas, 2, 0);
        final porOrden = (await items(id))
          ..sort((a, b) => a.orden.compareTo(b.orden));
        expect(porOrden.map((i) => i.nombre), ['Café', 'Pan', 'Leche']);
      },
    );

    test('RN-24 · el mismo producto repetido en el archivo suma', () async {
      final id = await importar(recibida(['Pan', 'pan ', 'Leche']));
      final filas = await items(id);
      expect(filas, hasLength(2));
      expect(filas.first.cantidad, const Cantidad(2000));
    });

    test('RN-20 y RN-23 · usa el nombre y la categoría del catálogo', () async {
      await enCatalogo('Plátano', categoria: Categoria.frutasYVerduras);
      final id = await importar(recibida(['platano']));
      final item = (await items(id)).single;
      expect(item.nombre, 'Plátano');
      expect(item.categoria, Categoria.frutasYVerduras);
    });

    test(
      'RN-65 · crea en el catálogo los que no existen y los cuenta',
      () async {
        await enCatalogo('Pan');
        final r = await casos.importarLista(
          recibida(['Pan', 'Leche', 'Café', 'leche']),
          esPro: false,
        );
        final valor = (r as Exito<ResultadoImportar>).valor;
        expect(valor.productosNuevos, 2);
        expect(await bd.select(bd.productos).get(), hasLength(3));
        expect(
          CasosListas.avisoProductosNuevos(2),
          'Se agregaron 2 productos nuevos a tu catálogo. Ponles precio para '
          'compararlos',
        );
      },
    );

    test('RN-11 · nombre repetido lleva sufijo y cabe en 40', () async {
      final largo = 'L' * 40;
      await nuevaLista(largo);
      final id = await importar(recibida(['Pan'], nombre: largo));
      final nombre = (await repo.lista(id))!.nombre;
      expect(nombre.endsWith(' (2)'), isTrue);
      expect(nombre.length, 40);
      final otra = await importar(recibida(['Pan'], nombre: largo));
      expect((await repo.lista(otra))!.nombre.endsWith(' (3)'), isTrue);
    });

    test('RN-66 · combinar suma lo repetido y conserva el orden', () async {
      final a = await nuevaLista('A');
      await agregar(a, form('Pan'));
      await agregar(a, form('Leche'));
      await importar(recibida(['Leche', 'Café']), combinar: a);
      final filas = await items(a);
      expect(filas.map((i) => i.nombre), ['Pan', 'Leche', 'Café']);
      expect(filas[1].cantidad, const Cantidad(2000));
      expect(filas[1].orden, lessThan(filas[2].orden));
    });

    test('RN-12 · en el límite no se ofrece "nueva" y se rechaza', () async {
      await nuevaLista('A');
      await nuevaLista('B');
      expect((await casos.opcionesImportar(esPro: false)).ofrecerNueva, isTrue);
      await nuevaLista('C');
      final opciones = await casos.opcionesImportar(esPro: false);
      expect(opciones.ofrecerNueva, isFalse);
      expect(opciones.paraCombinar.map((l) => l.nombre), ['A', 'B', 'C']);
      expect((await casos.opcionesImportar(esPro: true)).ofrecerNueva, isTrue);
      final nueva = await casos.importarLista(recibida(['Pan']), esPro: false);
      expect(
        (nueva as Fallo<ResultadoImportar>).mensaje,
        CasosListas.avisoLimiteImportar,
      );
      expect(await repo.contarListasActivas(), 3);
    });
  });

  group('RN-25 · Aviso de unidad en la lista', () {
    test(
      'precio por unidad y lista en litros: sin estimado y con aviso',
      () async {
        final lista = await nuevaLista();
        await agregar(lista, form('Leche', unidad: Unidad.litro));
        await precioEnTienda('Leche', 3000, 1000, Unidad.unidad, tienda: 'A');
        await precioEnTienda('Leche', 3100, 1000, Unidad.unidad, tienda: 'B');
        final leche = (await items(lista)).single;
        expect(leche.costoEstimado, isNull);
        expect(
          leche.avisoUnidad,
          'hay precios por unidad, pero en la lista está en litros',
        );

        // Al cambiar la unidad, el precio ya es compatible y el aviso se va.
        final r = await casos.editarProducto(
          leche.id,
          form('Leche', unidad: Unidad.unidad).formulario,
        );
        expect(r, isA<Exito<void>>());
        final cambiada = (await items(lista)).single;
        expect(cambiada.costoEstimado, const Dinero(3000));
        expect(cambiada.avisoUnidad, isNull);
      },
    );

    test('una tienda inactiva no provoca el aviso', () async {
      final lista = await nuevaLista();
      await agregar(lista, form('Leche', unidad: Unidad.litro));
      await precioEnTienda('Leche', 3000, 1000, Unidad.unidad, activa: false);
      expect((await items(lista)).single.avisoUnidad, isNull);
    });
  });

  group('RN-15 y RN-72 · terminar en el límite', () {
    test('avisa que puede archivar así', () async {
      for (var i = 0; i < 4; i++) {
        await casos.crearLista('L$i', esPro: true);
      }
      final lista = (await repo.listasActivas()).first.id;
      await agregar(lista, form('Pan'));
      final r = await casos.terminarCompra(
        lista,
        pasarPendientes: true,
        esPro: false,
      );
      expect(
        (r as Fallo<int?>).mensaje,
        CasosListas.avisoLimitePasarPendientes,
      );
      final asi = await casos.terminarCompra(
        lista,
        pasarPendientes: false,
        esPro: false,
      );
      expect(asi, isA<Exito<int?>>());
    });
  });
}
