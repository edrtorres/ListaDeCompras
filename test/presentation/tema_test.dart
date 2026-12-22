import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:listadecompras/data/repositorios/repositorio_listas_drift.dart';
import 'package:listadecompras/domain/casos_de_uso/casos_listas.dart';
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
      expect(tema.colorScheme.surfaceContainerLowest, Colores.tarjetaArriba);
      // RN de diseño: hojas y menús verde menta, nunca blancos.
      expect(tema.bottomSheetTheme.backgroundColor, Colores.hoja);
      expect(tema.dialogTheme.backgroundColor, Colores.hoja);
      expect(tema.popupMenuTheme.color, Colores.hoja);
      expect(tema.extension<ColoresApp>(), isNotNull);
    });

    test('RN-57 · el modo oscuro usa verde bosque, verde claro y la misma '
        'lima', () {
      final tema = TemaApp.oscuro;
      expect(tema.brightness, Brightness.dark);
      expect(tema.colorScheme.onSurface, Colores.textoClaro);
      expect(tema.colorScheme.primary, Colores.verdeClaro);
      expect(tema.colorScheme.secondary, Colores.limaVivo);
      expect(tema.bottomSheetTheme.backgroundColor, Colores.hojaOscura);
      expect(tema.extension<ColoresApp>(), ColoresApp.oscuro);
    });

    test('RN-57 · en modo oscuro el texto pasa 4.5:1', () {
      double contraste(Color a, Color b) {
        final la = a.computeLuminance(), lb = b.computeLuminance();
        final (claro, oscuro) = la > lb ? (la, lb) : (lb, la);
        return (claro + .05) / (oscuro + .05);
      }

      const fondos = [
        Colores.bosqueArriba,
        Colores.tarjetaOscuraArriba,
        Colores.tarjetaOscuraAbajo,
        Colores.hojaOscura,
        Colores.campoOscuro,
        Colores.cajaOscura,
      ];
      for (final fondo in fondos) {
        for (final texto in [Colores.textoClaro, Colores.textoGrisClaro]) {
          expect(
            contraste(texto, fondo),
            greaterThanOrEqualTo(4.5),
            reason: '$texto sobre $fondo',
          );
        }
        expect(
          contraste(Colores.verdeTextoClaro, fondo),
          greaterThanOrEqualTo(4.5),
          reason: 'verde sobre $fondo',
        );
      }
      expect(
        contraste(Colores.sobreVerdeClaro, Colores.verdeClaro),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        contraste(Colores.sobreLimaVivo, Colores.limaVivo),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('el splash conserva su tema oscuro', () {
      expect(TemaApp.splash.brightness, Brightness.dark);
    });

    testWidgets('Mis listas se dibuja con tarjetas de cristal verde en 3D', (
      tester,
    ) async {
      final bd = baseEnMemoria();
      await tester.runAsync(
        () =>
            CasosListas(RepositorioListasDrift(bd))
                .crearLista('Súper', esPro: false),
      );
      await tester.pumpWidget(pantallaDePrueba(bd, const PantallaInicio()));
      await tester.pumpAndSettle();

      expect(find.text('Mis listas'), findsOneWidget);
      final tarjeta = find.byType(Tarjeta).first;
      final cajas = find.descendant(
        of: tarjeta,
        matching: find.byType(DecoratedBox),
      );
      final sombra = tester.widget<DecoratedBox>(cajas.first).decoration;
      expect((sombra as BoxDecoration).boxShadow, isNotEmpty);
      // Vidrio: fondo desenfocado detrás de un blanco translúcido.
      expect(
        find.descendant(of: tarjeta, matching: find.byType(BackdropFilter)),
        findsOneWidget,
      );
      // Efecto 3D: canto biselado y relleno verde menta con luz de arriba.
      final canto = tester.widget<DecoratedBox>(cajas.at(1)).decoration;
      expect((canto as BoxDecoration).gradient, ColoresApp.claro.bordeTarjeta);
      final relleno = tester.widget<DecoratedBox>(cajas.at(2)).decoration;
      expect(
        (relleno as BoxDecoration).gradient,
        ColoresApp.claro.fondoTarjeta,
      );
      expect(relleno.color, isNull);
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
