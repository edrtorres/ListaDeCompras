import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:listadecompras/domain/reglas/guia.dart';
import 'package:listadecompras/presentation/inicio/pantalla_inicio.dart';
import 'package:listadecompras/presentation/splash/pantalla_splash.dart';

import '../ayudas/app_prueba.dart';

void main() {
  testWidgets('el splash anima y luego abre Mis listas', (tester) async {
    final bd = baseEnMemoria();
    await tester.pumpWidget(appDePrueba(bd));
    expect(find.byType(PantallaSplash), findsOneWidget);

    await tester.pump(PantallaSplash.duracion);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byType(PantallaInicio), findsOneWidget);
    expect(find.text('Mis listas'), findsOneWidget);
    // RN-17: sin datos, la guía guiada arranca sola (espera a que lleguen
    // tiendas, precios y listas).
    for (var i = 0; i < 4; i++) {
      // La base de datos necesita tiempo real para responder.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(
      find.text(Guia.pasos(RecorridoGuia.completo).first.texto),
      findsOneWidget,
    );
    await cerrar(tester, bd);
  });

  testWidgets('con movimiento reducido entra sin animar', (tester) async {
    final bd = baseEnMemoria();
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: appDePrueba(bd),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byType(PantallaInicio), findsOneWidget);
    await cerrar(tester, bd);
  });
}
