import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:listadecompras/presentation/comun/barra_progreso.dart';
import 'package:listadecompras/presentation/tema/tema_app.dart';

void main() {
  testWidgets('RN-13 · la barra de progreso se llena según el valor', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: TemaApp.claro,
        home: const Center(
          child: SizedBox(width: 300, child: BarraProgreso(valor: 1 / 3)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final relleno = tester.getSize(
      find.descendant(
        of: find.byType(FractionallySizedBox),
        matching: find.byType(DecoratedBox),
      ),
    );
    expect(relleno.width, closeTo(100, .01));
    expect(relleno.height, 6);
  });
}
