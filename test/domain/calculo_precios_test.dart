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

  group('RN-25 · Menor costo estimado entre tiendas', () {
    test(
      'elige el menor precio por unidad base y calcula la cantidad total',
      () {
        expect(
          CalculoPrecios.costoMasBaratoCatalogo(
            [
              precio(5000, 1000, Unidad.lb), // L 50 la lb
              precio(22000, 5000, Unidad.lb), // L 44 la lb (bolsa de 5 lb)
              precio(4500, 1000, Unidad.kg), // L 20.41 la lb  ← el más bajo
            ],
            Unidad.lb,
            const Cantidad(2000),
          ),
          const Dinero(4082),
        );
      },
    );

    test(
      'solo usa precios de la misma dimensión que la unidad de la lista',
      () {
        expect(
          CalculoPrecios.costoMasBaratoCatalogo(
            [
              precio(1000, 1000, Unidad.unidad),
              precio(6000, 1000, Unidad.paquete),
            ],
            Unidad.lb,
            const Cantidad(1000),
          ),
          isNull,
        );
      },
    );

    test('convierte la presentación y cantidad antes de redondear', () {
      expect(
        CalculoPrecios.costoMasBaratoCatalogo(
          [precio(2000, 1000, Unidad.lb)],
          Unidad.kg,
          const Cantidad(1000),
        ),
        const Dinero(4409),
      );
    });

    test('sin precios queda sin precio', () {
      expect(
        CalculoPrecios.costoMasBaratoCatalogo(
          [],
          Unidad.unidad,
          const Cantidad(1000),
        ),
        isNull,
      );
    });
  });

  group('RN-33 · Precio viejo', () {
    test('más de 30 días se marca viejo', () {
      final ahora = DateTime(2026, 12, 20);
      expect(CalculoPrecios.precioEsViejo(DateTime(2026, 11, 19), ahora), true);
      expect(
        CalculoPrecios.precioEsViejo(DateTime(2026, 11, 20), ahora),
        false,
      );
    });
  });

  group('RN-36 · Desde del catálogo', () {
    test('usa solo precios de la dimensión de la unidad por defecto', () {
      final desde = CalculoPrecios.desdeCatalogo([
        precio(5000, 1000, Unidad.lb, fecha: DateTime(2026, 12, 1)),
        precio(22000, 5000, Unidad.lb, fecha: DateTime(2026, 12, 2)),
        precio(100, 1000, Unidad.unidad, fecha: DateTime(2026, 12, 3)),
      ], Unidad.lb);
      expect(desde?.montoCentavos, 22000);
      expect(desde?.cantidadMilesimas, 5000);
    });

    test('en empate gana el precio más reciente', () {
      final viejo = precio(5000, 1000, Unidad.lb, fecha: DateTime(2026, 12, 1));
      final reciente = precio(
        25000,
        5000,
        Unidad.lb,
        fecha: DateTime(2026, 12, 2),
      );
      expect(
        CalculoPrecios.desdeCatalogo([viejo, reciente], Unidad.lb),
        reciente,
      );
    });
  });

  group('RN-34 a RN-36 · Catálogo', () {
    test('un costo diminuto que redondea a 0 sigue teniendo precio', () {
      expect(
        CalculoPrecios.costoMasBaratoCatalogo(
          [precio(100, 1000, Unidad.lb)],
          Unidad.lb,
          const Cantidad(1),
        ),
        Dinero.cero,
      );
    });

    test('ordena primero la misma dimensión y después las demás', () {
      final ordenados = CalculoPrecios.ordenarParaCatalogo([
        precio(500, 1000, Unidad.unidad),
        precio(9000, 2000, Unidad.lb),
        precio(4000, 1000, Unidad.lb),
      ], Unidad.lb);
      expect(ordenados.map((p) => p.montoCentavos), [4000, 9000, 500]);
    });

    test('el "desde" se muestra en la unidad por defecto', () {
      // L 20.00 la lb → L 44.09 el kg (redondeo único).
      final desde = precio(2000, 1000, Unidad.lb);
      expect(CalculoPrecios.precioDesde(desde, Unidad.kg), const Dinero(4409));
    });
  });
}
