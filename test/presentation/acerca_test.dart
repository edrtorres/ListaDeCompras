import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:listadecompras/presentation/ajustes/pantalla_ajustes.dart';

import '../ayudas/app_prueba.dart';

void main() {
  testWidgets('RN-58 · Acerca de: versión, créditos, contacto y privacidad', (
    tester,
  ) async {
    EnlacesDePrueba.abiertos.clear();
    final bd = baseEnMemoria();
    await tester.pumpWidget(pantallaDePrueba(bd, const PantallaAjustes()));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Acerca de y créditos'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Acerca de y créditos'));
    await tester.pumpAndSettle();

    expect(find.text('Versión 1.0.0 · Gratis'), findsOneWidget);
    expect(find.text('Edwin Torres'), findsOneWidget);
    expect(find.text('Inter'), findsOneWidget);
    expect(find.text('Space Grotesk'), findsOneWidget);
    expect(find.text('SIL Open Font License 1.1'), findsNWidgets(2));

    final lista = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(
      find.text('Política de privacidad'),
      200,
      scrollable: lista,
    );
    await tester.tap(find.text('Contacto y soporte'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Política de privacidad'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Política de privacidad'));
    await tester.pumpAndSettle();
    expect(EnlacesDePrueba.abiertos, [
      'mailto:etorres504hn@gmail.com',
      'https://edrtorres.github.io/ListaDeCompras/politica-de-privacidad.html',
    ]);
    await cerrar(tester, bd);
  });
}
