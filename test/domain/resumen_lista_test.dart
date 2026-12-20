import 'package:flutter_test/flutter_test.dart';
import 'package:listadecompras/domain/reglas/resumen_lista.dart';
import 'package:listadecompras/domain/valores/dinero.dart';

import 'package:listadecompras/domain/valores/unidad.dart';

import '../ayudas/items.dart';

void main() {
  group('RN-13 · Progreso', () {
    test('marcados ÷ total', () {
      final r = ResumenLista.de([
        item(1, marcado: true),
        item(2),
        item(3, marcado: true),
        item(4),
      ]);
      expect(r.marcados, 2);
      expect(r.progreso, .5);
      expect(r.porcentaje, 50);
    });

    test('una lista vacía muestra 0 %', () {
      final r = ResumenLista.de([]);
      expect(r.vacia, isTrue);
      expect(r.progreso, 0);
      expect(r.porcentaje, 0);
    });

    test('el porcentaje se redondea con la mitad hacia arriba', () {
      // 1 de 8 = 12.5 % → 13 %; 8 de 14 = 57.14 % → 57 %.
      expect(
        ResumenLista.de([
          item(1, marcado: true),
          for (var i = 2; i <= 8; i++) item(i),
        ]).porcentaje,
        13,
      );
      expect(
        ResumenLista.de([
          for (var i = 1; i <= 14; i++) item(i, marcado: i <= 8),
        ]).porcentaje,
        57,
      );
    });
  });

  group('RN-14 · Total estimado', () {
    test('suma precio × cantidad de los que tienen precio', () {
      final r = ResumenLista.de([
        item(1, precio: 2000, milesimas: 2000), // L 40.00
        item(2, precio: 11000), // L 110.00
      ]);
      expect(r.totalEstimado, const Dinero(15000));
      expect(r.notaSinPrecio, isNull);
    });

    test('nota "sin precio: N productos"', () {
      final r = ResumenLista.de([item(1, precio: 2000), item(2), item(3)]);
      expect(r.totalEstimado, const Dinero(2000));
      expect(r.sinPrecio, 2);
      expect(r.notaSinPrecio, 'sin precio: 2 productos');
      expect(
        ResumenLista.de([item(1)]).notaSinPrecio,
        'sin precio: 1 producto',
      );
    });

    test('RN-55 · suma los costos ya redondeados de cada producto', () {
      // 0.5 × L 0.25 = 12.5 centavos → 13, dos veces = 26 (no 25).
      final r = ResumenLista.de([
        item(1, precio: 25, milesimas: 500, unidad: Unidad.lb),
        item(2, precio: 25, milesimas: 500, unidad: Unidad.lb),
      ]);
      expect(r.totalEstimado, const Dinero(26));
    });

    test('marcar no cambia el total (RN-26)', () {
      expect(
        ResumenLista.de([item(1, precio: 500, marcado: true)]).totalEstimado,
        const Dinero(500),
      );
    });
  });
}
