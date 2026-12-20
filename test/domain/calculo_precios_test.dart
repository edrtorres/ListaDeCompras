import 'package:flutter_test/flutter_test.dart';
import 'package:listadecompras/domain/comun/fraccion.dart';
import 'package:listadecompras/domain/entidades/producto.dart';
import 'package:listadecompras/domain/reglas/calculo_precios.dart';
import 'package:listadecompras/domain/valores/cantidad.dart';
import 'package:listadecompras/domain/valores/dinero.dart';
import 'package:listadecompras/domain/valores/unidad.dart';

PrecioCatalogo precio(
  int centavos,
  int milesimas,
  Unidad unidad, {
  DateTime? fecha,
}) => PrecioCatalogo(
  montoCentavos: centavos,
  cantidadMilesimas: milesimas,
  unidad: unidad,
  fecha: fecha ?? DateTime(2026, 12, 1),
);

void main() {
  group('RN-55 · Fracción exacta', () {
    test('lee decimales sin pasar por double', () {
      expect(
        Fraccion.desdeDecimal('0.45359237'),
        Fraccion.cociente(45359237, 100000000),
      );
    });

    test('redondea una sola vez, la mitad hacia arriba', () {
      expect(Fraccion.cociente(25, 2).redondearMitadArriba(), 13);
      expect(Fraccion.cociente(249, 20).redondearMitadArriba(), 12);
      expect(Fraccion.cociente(-25, 2).redondearMitadArriba(), -12);
    });
  });

  group('RN-14 · Costo de un producto de la lista', () {
    test('precio de 1 unidad × cantidad', () {
      expect(
        CalculoPrecios.costo(const Dinero(4500), const Cantidad(2000)),
        const Dinero(9000),
      );
    });

    test('RN-55 · L 20.41 × 1.5 lb = L 30.615 → L 30.62', () {
      expect(
        CalculoPrecios.costo(const Dinero(2041), const Cantidad(1500)),
        const Dinero(3062),
      );
    });
  });

  group('RN-34 · Unidad base', () {
    test(
      'kg se divide entre KG_POR_LB y galón se multiplica por LITROS_POR_GALON',
      () {
        expect(
          CalculoPrecios.unidadesBasePor(Unidad.kg),
          Fraccion.cociente(100000000, 45359237),
        );
        expect(
          CalculoPrecios.unidadesBasePor(Unidad.galon),
          Fraccion.desdeDecimal('3.785411784'),
        );
        expect(CalculoPrecios.unidadesBasePor(Unidad.lb), Fraccion.entero(1));
      },
    );

    test('el precio por unidad base es exacto (no se redondea)', () {
      // L 45.00 el kg = 4500 × 0.45359237 centavos la libra.
      expect(
        CalculoPrecios.porUnidadBase(precio(4500, 1000, Unidad.kg)),
        Fraccion.desdeDecimal('2041.165665'),
      );
    });
  });

  group('RN-25 · Precio estimado desde el catálogo', () {
    test('L 45.00 el kg, en la lista por lb: L 20.41', () {
      expect(
        CalculoPrecios.estimadoDesdeCatalogo([
          precio(4500, 1000, Unidad.kg),
        ], Unidad.lb),
        const Dinero(2041),
      );
    });

    test('L 110.00 el galón, en la lista por litro: L 29.06', () {
      expect(
        CalculoPrecios.estimadoDesdeCatalogo([
          precio(11000, 1000, Unidad.galon),
        ], Unidad.litro),
        const Dinero(2906),
      );
    });

    test('toma el más bajo por unidad base, considerando la presentación', () {
      final estimado = CalculoPrecios.estimadoDesdeCatalogo([
        precio(5000, 1000, Unidad.lb), // L 50 la lb
        precio(22000, 5000, Unidad.lb), // L 44 la lb (bolsa de 5 lb)
        precio(4500, 1000, Unidad.kg), // L 20.41 la lb  ← el más bajo
      ], Unidad.lb);
      expect(estimado, const Dinero(2041));
    });

    test(
      'solo usa precios de la misma dimensión que la unidad de la lista',
      () {
        expect(
          CalculoPrecios.estimadoDesdeCatalogo([
            precio(1000, 1000, Unidad.unidad),
            precio(6000, 1000, Unidad.paquete),
          ], Unidad.lb),
          isNull,
        );
      },
    );

    test('sin precios queda sin precio', () {
      expect(CalculoPrecios.estimadoDesdeCatalogo([], Unidad.unidad), isNull);
    });

    test('se calcula en un solo paso: L 20.00 la lb, en la lista por kg', () {
      // 2000 ÷ 0.45359237 = 4409.245… → L 44.09 (sin redondear la lb antes).
      expect(
        CalculoPrecios.estimadoDesdeCatalogo([
          precio(2000, 1000, Unidad.lb),
        ], Unidad.kg),
        const Dinero(4409),
      );
    });
  });
}
