import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:listadecompras/data/base_datos/base_datos.dart';
import 'package:listadecompras/data/repositorios/repositorio_listas_drift.dart';
import 'package:listadecompras/domain/casos_de_uso/casos_listas.dart';
import 'package:listadecompras/domain/comun/resultado.dart';
import 'package:listadecompras/domain/valores/categoria.dart';
import 'package:listadecompras/domain/valores/unidad.dart';
import 'package:listadecompras/presentation/inicio/pantalla_inicio.dart';
import 'package:listadecompras/presentation/listas/pantalla_lista.dart';
import 'package:listadecompras/presentation/listas/pantalla_producto.dart';

import '../ayudas/app_prueba.dart';

void main() {
  testWidgets('RN-10 · crear una lista la abre vacía', (tester) async {
    final bd = baseEnMemoria();
    await tester.pumpWidget(pantallaDePrueba(bd, const PantallaInicio()));
    await tester.pumpAndSettle();
    expect(find.text('0 listas activas'), findsOneWidget);

    await tester.tap(find.text('Nueva lista'));
    await tester.pumpAndSettle();
    // El nombre vacío no se acepta (RN-10).
    await tester.tap(find.text('Crear'));
    await tester.pumpAndSettle();
    expect(find.text('Escribe un nombre para la lista'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '  Súper de la semana ');
    await tester.tap(find.text('Crear'));
    await tester.pumpAndSettle();

    expect(find.byType(PantallaLista), findsOneWidget);
    expect(find.text('Súper de la semana'), findsOneWidget);
    expect(find.text('La lista está vacía'), findsOneWidget);
    expect(find.text('0 de 0 en el carrito'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);
    await cerrar(tester, bd);
  });

  /// Crea una lista y, si se da, un producto en el catálogo.
  Future<int> preparar(
    WidgetTester tester,
    BaseDatos bd, {
    String? producto,
    Categoria categoria = Categoria.otros,
    Unidad unidad = Unidad.unidad,
  }) async {
    final repo = RepositorioListasDrift(bd);
    final casos = CasosListas(repo);
    late int lista;
    await tester.runAsync(() async {
      lista =
          (await casos.crearLista('Súper', esPro: false) as Exito<int>).valor;
      if (producto != null) {
        await repo.crearProducto(
          nombre: producto,
          nombreNormalizado: producto.toLowerCase(),
          categoria: categoria,
          unidadDefecto: unidad,
          creadoEn: DateTime(2026, 12, 20),
        );
      }
    });
    return lista;
  }

  testWidgets('RN-29, RN-25 y RN-26 · agregar un producto del catálogo', (
    tester,
  ) async {
    final bd = baseEnMemoria();
    final lista = await preparar(
      tester,
      bd,
      producto: 'Leche',
      categoria: Categoria.lacteosYHuevos,
      unidad: Unidad.litro,
    );
    await tester.pumpWidget(
      pantallaDePrueba(bd, PantallaLista(listaId: lista)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Agregar producto'));
    await tester.pumpAndSettle();
    expect(find.byType(PantallaProducto), findsOneWidget);
    // No hay campo para escribir un producto nuevo ni para la categoría.
    expect(find.text('Categoría'), findsNothing);

    await tester.enterText(
      find.widgetWithText(TextField, 'Buscar en el catálogo'),
      'LECH',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leche'));
    await tester.pumpAndSettle();
    expect(find.text('Lácteos y huevos'), findsOneWidget);

    await tester.tap(find.text('galón'));
    await tester.tap(find.byTooltip('Más'));
    await tester.pump();
    await tester.tap(find.text('Agregar a la lista'));
    await tester.pumpAndSettle();

    expect(find.byType(PantallaLista), findsOneWidget);
    expect(find.text('LÁCTEOS Y HUEVOS'), findsOneWidget);
    expect(find.text('Leche'), findsOneWidget);
    expect(find.text('2 galones'), findsOneWidget);
    expect(find.text('sin precio'), findsOneWidget);
    expect(find.text('sin precio: 1 producto'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Leche'));
    await tester.pumpAndSettle();
    expect(find.text('1 de 1 en el carrito'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
    await cerrar(tester, bd);
  });

  testWidgets(
    'RN-29 · si no está en el catálogo, se crea allí y queda elegido',
    (tester) async {
      final bd = baseEnMemoria();
      final lista = await preparar(tester, bd);
      await tester.pumpWidget(
        pantallaDePrueba(bd, PantallaProducto(listaId: lista)),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'Buscar en el catálogo'),
        'Pan dulce',
      );
      await tester.pumpAndSettle();
      expect(find.text(CasosListas.avisoNoEnCatalogo), findsOneWidget);
      expect(find.text('Agregar a la lista'), findsNothing);

      await tester.tap(find.text('Crear en el catálogo'));
      await tester.pumpAndSettle();
      expect(find.text('Nuevo producto'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(TextField, 'Pan dulce'),
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Crear'));
      await tester.pumpAndSettle();

      expect(find.text('Pan dulce'), findsOneWidget);
      expect(find.text('Agregar a la lista'), findsOneWidget);
      await cerrar(tester, bd);
    },
  );

  testWidgets(
    'RN-21 · al pasar de lb con decimales a unidad se pide de nuevo',
    (tester) async {
      final bd = baseEnMemoria();
      final lista = await preparar(tester, bd, producto: 'Tomate');
      await tester.pumpWidget(
        pantallaDePrueba(bd, PantallaProducto(listaId: lista)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tomate'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('lb'));
      await tester.pump();
      await tester.enterText(find.widgetWithText(TextField, '1'), '1.5');
      await tester.tap(find.text('unidad'));
      await tester.pump();
      expect(find.text('Escribe la cantidad en unidad'), findsOneWidget);
      await cerrar(tester, bd);
    },
  );

  testWidgets(
    'RN-81, RN-84 y RN-87 · tachar en la lista con presupuesto no pide precio '
    'y avisa antes de pasarse',
    (tester) async {
      final bd = baseEnMemoria();
      final lista = await preparar(tester, bd, producto: 'Pollo');
      await tester.runAsync(() async {
        final repo = RepositorioListasDrift(bd);
        final casos = CasosListas(repo);
        final pollo = (await repo.productoPorNombreNormalizado('pollo'))!;
        await casos.agregarProducto(
          lista,
          pollo.id,
          const FormularioProducto(cantidad: '1', unidad: Unidad.unidad),
        );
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

      expect(find.text('Modo compra'), findsNothing);
      expect(find.text('Presupuesto L 50.00'), findsOneWidget);
      expect(find.text('Te quedan'), findsOneWidget);
      expect(find.text('Ya no alcanza'), findsOneWidget);
      expect(find.text('Si compras todo te pasas por L 10.00'), findsOneWidget);

      await tester.ensureVisible(find.bySemanticsLabel('Pollo'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Pollo'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Precio pagado'), findsNothing);
      expect(find.text('Con Pollo te pasas por L 10.00'), findsOneWidget);
      await tester.tap(find.text('Agregar igual'));
      await tester.pumpAndSettle();

      expect(find.text('Te pasaste por'), findsOneWidget);
      expect(find.text('Deshacer'), findsOneWidget);
      await cerrar(tester, bd);
    },
  );

  testWidgets('RN-12 · la cuarta lista muestra el aviso del límite', (
    tester,
  ) async {
    final bd = baseEnMemoria();
    final casos = CasosListas(RepositorioListasDrift(bd));
    await tester.runAsync(() async {
      for (final n in ['A', 'B', 'C']) {
        await casos.crearLista(n, esPro: false);
      }
    });
    await tester.pumpWidget(pantallaDePrueba(bd, const PantallaInicio()));
    await tester.pumpAndSettle();
    expect(find.text('3 listas activas'), findsOneWidget);

    await tester.tap(find.text('Nueva lista'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'D');
    await tester.tap(find.text('Crear'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'La versión gratis permite 3 listas activas. '
        'Termina o elimina una para crear otra',
      ),
      findsOneWidget,
    );
    expect(find.byType(PantallaLista), findsNothing);
    await cerrar(tester, bd);
  });
}
