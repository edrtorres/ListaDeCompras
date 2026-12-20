import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:listadecompras/data/repositorios/repositorio_listas_drift.dart';
import 'package:listadecompras/domain/casos_de_uso/casos_listas.dart';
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

  testWidgets('RN-25 y RN-26 · agregar un producto sin precio de tienda', (
    tester,
  ) async {
    final bd = baseEnMemoria();
    final casos = CasosListas(RepositorioListasDrift(bd));
    late int lista;
    await tester.runAsync(() async {
      lista = switch (await casos.crearLista('Súper', esPro: false)) {
        final r => (r as dynamic).valor as int,
      };
    });
    await tester.pumpWidget(
      pantallaDePrueba(bd, PantallaLista(listaId: lista)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Agregar producto'));
    await tester.pumpAndSettle();
    expect(find.byType(PantallaProducto), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Ej.: Leche'),
      'Leche',
    );
    await tester.tap(find.text('galón'));
    await tester.tap(find.byTooltip('Más'));
    await tester.pump();
    expect(find.textContaining('Precio de 1'), findsNothing);
    await tester.ensureVisible(find.text('Lácteos y huevos'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lácteos y huevos'));
    await tester.pumpAndSettle();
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
    'RN-21 · al pasar de lb con decimales a unidad se pide de nuevo',
    (tester) async {
      final bd = baseEnMemoria();
      await tester.pumpWidget(
        pantallaDePrueba(bd, const PantallaProducto(listaId: 1)),
      );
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
