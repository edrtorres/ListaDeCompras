import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:listadecompras/data/base_datos/base_datos.dart';
import 'package:listadecompras/data/repositorios/repositorio_listas_drift.dart';
import 'package:listadecompras/domain/casos_de_uso/casos_listas.dart';
import 'package:listadecompras/domain/reglas/estado_pro.dart';
import 'package:listadecompras/domain/reglas/guia.dart';
import 'package:listadecompras/domain/comun/resultado.dart';
import 'package:listadecompras/domain/valores/categoria.dart';
import 'package:listadecompras/domain/valores/nombre.dart';
import 'package:listadecompras/domain/valores/unidad.dart';
import 'package:listadecompras/presentation/ajustes/pantalla_ajustes.dart';
import 'package:listadecompras/presentation/inicio/pantalla_inicio.dart';
import 'package:listadecompras/presentation/listas/tarjeta_lista.dart';
import 'package:listadecompras/presentation/listas/pantalla_agregar.dart';
import 'package:listadecompras/presentation/listas/pantalla_lista.dart';

import '../ayudas/app_prueba.dart';

void main() {
  /// Crea una lista y, si se dan, productos en el catálogo.
  Future<int> preparar(
    WidgetTester tester,
    BaseDatos bd, {
    List<String> productos = const [],
    Categoria categoria = Categoria.otros,
    Unidad unidad = Unidad.unidad,
  }) async {
    final repo = RepositorioListasDrift(bd);
    final casos = CasosListas(repo);
    late int lista;
    await tester.runAsync(() async {
      lista =
          (await casos.crearLista('Súper', esPro: false) as Exito<int>).valor;
      for (final producto in productos) {
        await repo.crearProducto(
          nombre: producto,
          nombreNormalizado: Nombre.normalizar(producto),
          categoria: categoria,
          unidadDefecto: unidad,
          creadoEn: DateTime(2026, 12, 20),
        );
      }
    });
    return lista;
  }

  /// Agrega a [lista] los productos del catálogo, 1 de cada uno.
  Future<void> agregar(
    WidgetTester tester,
    BaseDatos bd,
    int lista,
    List<String> productos,
  ) => tester.runAsync(() async {
    final repo = RepositorioListasDrift(bd);
    final casos = CasosListas(repo);
    for (final nombre in productos) {
      final p = (await repo.productoPorNombreNormalizado(
        Nombre.normalizar(nombre),
      ))!;
      await casos.agregarRapido(lista, p.id);
    }
  });

  Finder fila(String nombre) => find.bySemanticsLabel(RegExp('^$nombre,'));

  testWidgets(
    'RN-10 y RN-29 · "Nueva lista" la crea con nombre por defecto y abre '
    'el buscador',
    (tester) async {
      final bd = baseEnMemoria();
      await tester.pumpWidget(pantallaDePrueba(bd, const PantallaInicio()));
      await tester.pumpAndSettle();
      expect(find.text('Activas · 0'), findsOneWidget);

      await tester.tap(find.byTooltip('Nueva lista o importar'));
      await tester.pumpAndSettle();
      expect(find.text('Importar lista'), findsOneWidget);
      await tester.tap(find.text('Nueva lista'));
      await tester.pumpAndSettle();

      final nombre = Nombre.porDefectoLista(DateTime.now());
      expect(find.byType(PantallaAgregar), findsOneWidget);
      expect(find.text(nombre), findsOneWidget);
      await tester.tap(find.byTooltip('Listo'));
      await tester.pumpAndSettle();

      expect(find.byType(PantallaLista), findsOneWidget);
      expect(find.text('La lista está vacía'), findsOneWidget);
      await cerrar(tester, bd);
    },
  );

  testWidgets('RN-17 · guía guiada: arranca sola, señala, bloquea y avanza', (
    tester,
  ) async {
    final bd = baseEnMemoria();
    String texto(ObjetivoGuia o) =>
        Guia.pasos(RecorridoGuia.completo)
            .firstWhere((p) => p.objetivo == o)
            .texto;

    await tester.pumpWidget(pantallaConGuia(bd, const PantallaInicio()));
    await esperarBase(tester);
    expect(find.text(texto(ObjetivoGuia.pestanaCatalogo)), findsOneWidget);
    expect(botonGuia('Saltar paso'), findsNothing);

    // Fuera del control señalado no responde nada.
    await tester.tap(find.text('Ajustes'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.byType(PantallaAjustes), findsNothing);

    await tester.tap(find.text('Catálogo'));
    await esperarBase(tester);
    expect(find.text(texto(ObjetivoGuia.botonTiendas)), findsOneWidget);

    await tester.tap(find.byTooltip('Administrar tiendas'));
    await esperarBase(tester);
    expect(find.text(texto(ObjetivoGuia.nuevaTienda)), findsOneWidget);
    await tester.tap(find.byTooltip('Nueva tienda'));
    await esperarBase(tester);
    expect(find.text(texto(ObjetivoGuia.hojaTienda)), findsOneWidget);

    // Cerrar la hoja sin guardar vuelve al botón de tiendas.
    await tester.tap(find.byTooltip('Cancelar'));
    await esperarBase(tester);
    expect(find.text(texto(ObjetivoGuia.botonTiendas)), findsOneWidget);

    await tester.tap(find.byTooltip('Administrar tiendas'));
    await esperarBase(tester);
    await tester.tap(find.byTooltip('Nueva tienda'));
    await esperarBase(tester);
    await tester.enterText(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(TextField),
      ),
      'Super',
    );
    await tester.tap(find.byTooltip('Crear'));
    await esperarBase(tester);
    expect(find.text(texto(ObjetivoGuia.masCatalogo)), findsOneWidget);

    // Saltar el producto salta también el precio.
    await tester.tap(botonGuia('Saltar paso'));
    await esperarBase(tester);
    expect(find.text(texto(ObjetivoGuia.pestanaListas)), findsOneWidget);

    await tester.tap(botonGuia('Salir'));
    await esperarBase(tester);
    expect(find.text(texto(ObjetivoGuia.pestanaListas)), findsNothing);

    // El "?" ofrece dos opciones. "¿Qué puedo hacer?" muestra el objetivo
    // de la app en 5 pasos.
    await tester.tap(find.byTooltip('Ayuda'));
    await esperarBase(tester);
    expect(find.text('Ayuda guiada'), findsOneWidget);
    await tester.tap(find.text('¿Qué puedo hacer?'));
    await esperarBase(tester);
    expect(find.text('Compra sin pasarte'), findsOneWidget);
    for (final paso in [
      'Crea tu lista',
      'Agrega productos',
      'Pon el precio',
      'Compara',
      'Lleva tu presupuesto',
    ]) {
      expect(find.textContaining(paso, findRichText: true), findsOneWidget);
    }

    // Desde ahí, la ayuda guiada del Catálogo enseña lo de esa pantalla.
    await tester.tap(find.byTooltip('Ayuda guiada'));
    await esperarBase(tester);
    expect(find.text(texto(ObjetivoGuia.botonTiendas)), findsOneWidget);
    await tester.tap(botonGuia('Salir'));
    await esperarBase(tester);

    // Y también directo, con la segunda opción.
    await tester.tap(find.byTooltip('Ayuda'));
    await esperarBase(tester);
    await tester.tap(find.text('Ayuda guiada'));
    await esperarBase(tester);
    expect(find.text(texto(ObjetivoGuia.botonTiendas)), findsOneWidget);
    await tester.tap(botonGuia('Salir'));
    await esperarBase(tester);

    // No vuelve a arrancar sola.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(pantallaConGuia(bd, const PantallaInicio()));
    await esperarBase(tester);
    expect(find.text(texto(ObjetivoGuia.pestanaCatalogo)), findsNothing);
    await cerrar(tester, bd);
  });

  testWidgets('RN-12 · en el límite, "Nueva lista" ofrece Pro y no abre nada', (
    tester,
  ) async {
    final bd = baseEnMemoria();
    final casos = CasosListas(RepositorioListasDrift(bd));
    await tester.runAsync(() async {
      for (final n in ['A', 'B']) {
        await casos.crearLista(n, esPro: false);
      }
    });
    await tester.pumpWidget(pantallaDePrueba(bd, const PantallaInicio()));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Nueva lista o importar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nueva lista'));
    await tester.pumpAndSettle();
    expect(find.text(EstadoPro.tituloListas), findsOneWidget);
    expect(find.byTooltip('Ahora no'), findsOneWidget);
    expect(find.byType(PantallaLista), findsNothing);
    await cerrar(tester, bd);
  });

  testWidgets('RN-29, RN-25 y RN-26 · agregado rápido y tachar con un toque', (
    tester,
  ) async {
    final bd = baseEnMemoria();
    final lista = await preparar(
      tester,
      bd,
      productos: ['Leche'],
      categoria: Categoria.lacteosYHuevos,
      unidad: Unidad.litro,
    );
    await tester.pumpWidget(
      pantallaDePrueba(bd, PantallaLista(listaId: lista)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Agregar producto'));
    await tester.pumpAndSettle();
    expect(find.byType(PantallaAgregar), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'LECH');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Agregar Leche'));
    await tester.pumpAndSettle();
    expect(find.text('1 litro'), findsOneWidget);
    await tester.tap(find.byTooltip('Más Leche'));
    await tester.pumpAndSettle();
    expect(find.text('2 litros'), findsOneWidget);

    await tester.tap(find.byTooltip('Listo'));
    await tester.pumpAndSettle();
    expect(find.byType(PantallaLista), findsOneWidget);
    expect(find.text('LÁCTEOS Y HUEVOS'), findsOneWidget);
    expect(find.text('2 litros'), findsOneWidget);
    expect(find.byTooltip('Poner precio'), findsOneWidget);
    expect(find.text('0 de 1 comprados · 1 sin precio'), findsOneWidget);

    // RN-87: tocar la fila la tacha, sin "Deshacer".
    await tester.tap(fila('Leche'));
    await tester.pumpAndSettle();
    expect(find.text('1 de 1 comprados · 1 sin precio'), findsOneWidget);
    // RN-26: se queda en su categoría; no hay grupo "En el carrito".
    expect(find.text('LÁCTEOS Y HUEVOS'), findsOneWidget);
    expect(find.text('En el carrito · 1'), findsNothing);
    expect(find.byTooltip('Deshacer'), findsNothing);
    // RN-15: con todo tachado aparece "Terminar compra".
    expect(find.byTooltip('Terminar compra'), findsOneWidget);
    await cerrar(tester, bd);
  });

  testWidgets('RN-29 · si no está en el catálogo, se crea allí y se agrega', (
    tester,
  ) async {
    final bd = baseEnMemoria();
    final lista = await preparar(tester, bd);
    await tester.pumpWidget(
      pantallaDePrueba(bd, PantallaLista(listaId: lista)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Agregar producto'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Pan dulce');
    await tester.pumpAndSettle();
    expect(find.text(CasosListas.avisoNoEnCatalogo), findsOneWidget);

    await tester.tap(find.byTooltip('Crear en el catálogo'));
    await tester.pumpAndSettle();
    expect(find.text('Nuevo producto'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.widgetWithText(TextField, 'Pan dulce'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Crear'));
    await tester.pumpAndSettle();

    expect(find.text('Pan dulce'), findsOneWidget);
    expect(find.text('1 unidad'), findsOneWidget);
    await cerrar(tester, bd);
  });

  testWidgets(
    'RN-87 y RN-22 · mantener presionado abre la hoja; solo se ofrecen '
    'unidades compatibles con la presentación',
    (tester) async {
      final bd = baseEnMemoria();
      final lista = await preparar(
        tester,
        bd,
        productos: ['Tomate'],
        unidad: Unidad.lb,
      );
      await agregar(tester, bd, lista, ['Tomate']);
      await tester.pumpWidget(
        pantallaDePrueba(bd, PantallaLista(listaId: lista)),
      );
      await tester.pumpAndSettle();

      await tester.longPress(fila('Tomate'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Guardar'), findsOneWidget);
      // RN-22: el tomate se vende por lb, así que solo lb y kg.
      expect(find.text('kg'), findsOneWidget);
      expect(find.text('unidad'), findsNothing);
      expect(find.text('litro'), findsNothing);
      await cerrar(tester, bd);
    },
  );

  testWidgets(
    'RN-81, RN-84, RN-85 y RN-87 · con presupuesto: una cifra, sin diálogo '
    'al pasarse, y deslizar quita con "Deshacer"',
    (tester) async {
      final bd = baseEnMemoria();
      final lista = await preparar(tester, bd, productos: ['Pollo', 'Sal']);
      await agregar(tester, bd, lista, ['Pollo', 'Sal']);
      await tester.runAsync(() async {
        final casos = CasosListas(RepositorioListasDrift(bd));
        final pollo = await (bd.select(
          bd.productos,
        )..where((p) => p.nombre.equals('Pollo'))).getSingle();
        final tienda = await bd
            .into(bd.tiendas)
            .insert(
              TiendasCompanion.insert(
                nombre: 'Tda',
                nombreNormalizado: 'tda',
                creadaEn: DateTime(2026, 12, 20),
              ),
            );
        await bd
            .into(bd.precios)
            .insert(
              PreciosCompanion.insert(
                productoId: pollo.id,
                tiendaId: tienda,
                montoCentavos: 6000,
                cantidadMilesimas: 1000,
                unidad: Unidad.unidad,
                fecha: DateTime(2026, 12, 20),
              ),
            );
        await casos.actualizarPresupuesto(lista, '50');
      });
      await tester.pumpWidget(
        pantallaDePrueba(bd, PantallaLista(listaId: lista)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Te quedan'), findsOneWidget);
      expect(find.text('L 50.00'), findsOneWidget);
      expect(find.text('Te pasas L 10.00'), findsOneWidget);
      expect(find.text('No alcanza · 1 unidad'), findsOneWidget);
      expect(find.text('Tda'), findsOneWidget);

      await tester.tap(fila('Pollo'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text('Te pasaste por'), findsOneWidget);
      expect(find.text('L 10.00'), findsOneWidget);

      // Tocar la cifra abre el detalle.
      await tester.tap(find.text('Te pasaste por'));
      await tester.pumpAndSettle();
      expect(find.text('Presupuesto'), findsWidgets);
      expect(find.text('Comprado'), findsOneWidget);
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();

      await tester.drag(fila('Sal'), const Offset(-600, 0));
      await tester.pumpAndSettle();
      expect(find.text('Sal quitado'), findsOneWidget);
      await tester.tap(find.byTooltip('Deshacer'));
      await tester.pumpAndSettle();
      expect(fila('Sal'), findsOneWidget);
      await cerrar(tester, bd);
    },
  );

  testWidgets(
    'RN-15 y RN-88 · terminar: una hoja con el resumen y pasar los pendientes',
    (tester) async {
      final bd = baseEnMemoria();
      final lista = await preparar(tester, bd, productos: ['Pan', 'Café']);
      await agregar(tester, bd, lista, ['Pan', 'Café']);
      await tester.pumpWidget(
        pantallaDePrueba(bd, PantallaLista(listaId: lista)),
      );
      await tester.pumpAndSettle();
      await tester.tap(fila('Pan'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Más opciones'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Terminar compra'));
      await tester.pumpAndSettle();
      expect(find.text('Gastaste'), findsOneWidget);
      expect(find.text('Quedó 1 sin comprar'), findsOneWidget);
      await tester.tap(find.byTooltip('Pasarlo a una lista nueva'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Compra terminada. Lo que faltó está aquí, con los precios de hoy',
        ),
        findsOneWidget,
      );
      expect(fila('Café'), findsOneWidget);
      expect(fila('Pan'), findsNothing);
      await cerrar(tester, bd);
    },
  );

  testWidgets('RN-16 · "Repetir" una compra terminada', (tester) async {
    final bd = baseEnMemoria();
    final lista = await preparar(tester, bd, productos: ['Arroz']);
    await agregar(tester, bd, lista, ['Arroz']);
    await tester.runAsync(
      () =>
          CasosListas(RepositorioListasDrift(bd))
              .terminarCompra(lista, pasarPendientes: false, esPro: false),
    );
    await tester.pumpWidget(
      pantallaDePrueba(bd, PantallaLista(listaId: lista)),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Compra terminada el'), findsOneWidget);

    // RN-76: en gratis se ve con "PRO" y ofrece Pro; no crea nada.
    expect(find.text('PRO'), findsOneWidget);
    await tester.tap(find.byTooltip('Repetir'));
    await tester.pumpAndSettle();
    expect(find.text(EstadoPro.tituloRepetir), findsOneWidget);
    await tester.tap(find.byTooltip('Ahora no'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Compra terminada el'), findsOneWidget);
    await cerrar(tester, bd);
  });

  testWidgets('RN-15 · Mis listas: pestañas Activas y Compradas; el "+" solo '
      'en Activas', (tester) async {
    final bd = baseEnMemoria();
    final lista = await preparar(tester, bd, productos: ['Arroz']);
    await agregar(tester, bd, lista, ['Arroz']);
    await tester.runAsync(
      () =>
          CasosListas(RepositorioListasDrift(bd))
              .terminarCompra(lista, pasarPendientes: false, esPro: false),
    );
    await tester.pumpWidget(pantallaDePrueba(bd, const PantallaInicio()));
    await esperarBase(tester);
    await tester.pumpAndSettle();

    expect(find.text('Activas · 0'), findsOneWidget);
    expect(find.text('Compradas · 1'), findsOneWidget);
    expect(find.byType(TarjetaLista), findsNothing);
    expect(find.byTooltip('Nueva lista o importar'), findsOneWidget);

    await tester.tap(find.text('Compradas · 1'));
    await tester.pumpAndSettle();
    expect(find.byType(TarjetaLista), findsOneWidget);
    expect(find.byTooltip('Nueva lista o importar'), findsNothing);

    // Deslizar a la derecha vuelve a Activas.
    await tester.fling(find.byType(PageView), const Offset(400, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Todavía no tienes listas'), findsOneWidget);
    expect(find.byTooltip('Nueva lista o importar'), findsOneWidget);
    await cerrar(tester, bd);
  });
}
