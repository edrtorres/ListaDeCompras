import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:listadecompras/presentation/ajustes/pantalla_ajustes.dart';

import '../ayudas/app_prueba.dart';

void main() {
  testWidgets('RN-50 y RN-52 · el símbolo de moneda se escribe', (
    tester,
  ) async {
    final bd = baseEnMemoria();
    await tester.pumpWidget(pantallaDePrueba(bd, const PantallaAjustes()));
    await tester.pumpAndSettle();
    expect(find.text('L 1,250.00'), findsOneWidget);

    await tester.tap(find.text('Símbolo de moneda'));
    await tester.pumpAndSettle();
    // RN-52: el aviso va en el mismo diálogo.
    expect(
      find.text(
        'Los precios guardados no se convierten; solo cambia el símbolo.',
      ),
      findsOneWidget,
    );

    // Un símbolo inválido se rechaza con el mensaje de RN-50.
    await tester.enterText(find.byType(TextField), 'L 12');
    await tester.tap(find.byTooltip('Cambiar'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Escribe un símbolo de 1 a 4 caracteres, sin espacios ni '
        'números',
      ),
      findsOneWidget,
    );
    expect(find.text('L 1,250.00'), findsOneWidget);

    await tester.tap(find.text('Símbolo de moneda'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), r'C$');
    await tester.tap(find.byTooltip('Cambiar'));
    await tester.pumpAndSettle();
    expect(find.text(r'C$ 1,250.00'), findsOneWidget);
    await cerrar(tester, bd);
  });

  testWidgets(
    'RN-56 · el idioma elegido en Ajustes manda sobre el del teléfono',
    (tester) async {
      final bd = baseEnMemoria();
      await tester.pumpWidget(pantallaDePrueba(bd, const PantallaAjustes()));
      await tester.pumpAndSettle();
      // Sin elección, el del teléfono (las pruebas lo ponen en español).
      expect(find.text('Español'), findsOneWidget);

      await tester.tap(find.text('Idioma'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('English'));
      await esperarBase(tester);
      await tester.pumpAndSettle();
      expect(find.text('English'), findsOneWidget);
      expect(find.text('Español'), findsNothing);
      await cerrar(tester, bd);
    },
  );

  testWidgets('RN-57 · la apariencia se elige en Ajustes; por defecto, '
      'automática', (tester) async {
    final bd = baseEnMemoria();
    await tester.pumpWidget(pantallaDePrueba(bd, const PantallaAjustes()));
    await tester.pumpAndSettle();
    expect(find.text('Automático'), findsOneWidget);

    await tester.tap(find.text('Apariencia'));
    await tester.pumpAndSettle();
    expect(find.text('Claro'), findsOneWidget);
    await tester.tap(find.text('Oscuro'));
    await esperarBase(tester);
    await tester.pumpAndSettle();
    expect(find.text('Oscuro'), findsOneWidget);
    expect(find.text('Automático'), findsNothing);
    await cerrar(tester, bd);
  });
}
