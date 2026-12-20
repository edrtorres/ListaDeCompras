import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:listadecompras/presentation/comun/tarjeta.dart';
import 'package:listadecompras/presentation/inicio/pantalla_inicio.dart';
import 'package:listadecompras/presentation/tema/colores.dart';
import 'package:listadecompras/presentation/tema/tema_app.dart';

import '../ayudas/app_prueba.dart';

void main() {
  group('Tema claro de la app', () {
    test('usa la paleta clara: texto oscuro, verde intenso y lima', () {
      final tema = TemaApp.claro;
      expect(tema.brightness, Brightness.light);
      expect(tema.colorScheme.onSurface, Colores.textoOscuro);
      expect(tema.colorScheme.onSurfaceVariant, Colores.textoGrisVerde);
      expect(tema.colorScheme.primary, Colores.verdeIntenso);
      expect(tema.colorScheme.secondary, Colores.limaVivo);
      expect(tema.colorScheme.surfaceContainerLowest, Colores.blanco);
      expect(tema.extension<ColoresApp>(), isNotNull);
    });

    test('el splash conserva su tema oscuro', () {
      expect(TemaApp.splash.brightness, Brightness.dark);
    });

    testWidgets('Mis listas se dibuja con tarjetas blancas', (tester) async {
      final bd = baseEnMemoria();
      await tester.pumpWidget(pantallaDePrueba(bd, const PantallaInicio()));
      await tester.pumpAndSettle();

      expect(find.text('Mis listas'), findsOneWidget);
      final caja = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(Tarjeta),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      final decoracion = caja.decoration as BoxDecoration;
      expect(decoracion.color, Colores.blanco);
      expect(decoracion.boxShadow, isNotEmpty);
      await cerrar(tester, bd);
    });

    testWidgets('los chips muestran su texto con o sin selección', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: TemaApp.claro,
          home: const Scaffold(
            body: Row(
              children: [
                ChoiceChip(label: Text('lb'), selected: false),
                ChoiceChip(label: Text('kg'), selected: true),
                ActionChip(label: Text('Pan')),
              ],
            ),
          ),
        ),
      );
      Color? color(String texto) => tester
          .renderObject<RenderParagraph>(find.text(texto))
          .text
          .style
          ?.color;
      expect(color('lb'), Colores.textoOscuro);
      expect(color('kg'), Colores.blanco);
      expect(color('Pan'), Colores.textoOscuro);
    });
  });
}
