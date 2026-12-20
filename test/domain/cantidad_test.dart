import 'package:flutter_test/flutter_test.dart';
import 'package:listadecompras/domain/comun/resultado.dart';
import 'package:listadecompras/domain/valores/cantidad.dart';
import 'package:listadecompras/domain/valores/unidad.dart';

int _milesimas(String texto, Unidad unidad) =>
    (Cantidad.desdeTexto(texto, unidad) as Exito<Cantidad>).valor.milesimas;

void main() {
  _rn21CambioDeUnidad();
  _conUnidad();

  group('RN-21 · Cantidad en milésimas', () {
    test('1.5 lb = 1500', () => expect(_milesimas('1.5', Unidad.lb), 1500));

    test('hasta 3 decimales en peso o volumen', () {
      expect(_milesimas('0.001', Unidad.kg), 1);
      expect(_milesimas('2.125', Unidad.litro), 2125);
      expect(
        Cantidad.desdeTexto('1.2345', Unidad.galon),
        isA<Fallo<Cantidad>>(),
      );
    });

    test('unidad y paquete deben ser enteros', () {
      expect(_milesimas('3', Unidad.unidad), 3000);
      expect(Cantidad.desdeTexto('1.5', Unidad.unidad), isA<Fallo<Cantidad>>());
      expect(
        Cantidad.desdeTexto('2.5', Unidad.paquete),
        isA<Fallo<Cantidad>>(),
      );
    });

    test('rango de CANTIDAD_MIN a MAX_CANTIDAD_MILESIMAS', () {
      expect(Cantidad.desdeTexto('0', Unidad.lb), isA<Fallo<Cantidad>>());
      expect(_milesimas('999', Unidad.lb), 999000);
      expect(Cantidad.desdeTexto('999.001', Unidad.lb), isA<Fallo<Cantidad>>());
    });

    test('se muestra sin ceros de más', () {
      expect(const Cantidad(1500).formatear(), '1.5');
      expect(const Cantidad(2000).formatear(), '2');
      expect(const Cantidad(1).formatear(), '0.001');
    });
  });
}

void _rn21CambioDeUnidad() {
  group('RN-21 · Cambiar de unidad', () {
    test('de lb a unidad con decimales: se pide la cantidad de nuevo', () {
      expect(
        const Cantidad(1500).avisoPara(Unidad.unidad),
        'Escribe la cantidad en unidad',
      );
      expect(
        const Cantidad(1500).avisoPara(Unidad.paquete),
        'Escribe la cantidad en paquete',
      );
    });

    test('una cantidad entera sirve en cualquier unidad', () {
      expect(const Cantidad(2000).avisoPara(Unidad.unidad), isNull);
      expect(const Cantidad(1500).avisoPara(Unidad.kg), isNull);
    });
  });

  group('RN-24 · Sumar cantidades', () {
    test('suma en milésimas', () {
      expect(
        (const Cantidad(1500).sumar(const Cantidad(2000)) as Exito).valor,
        const Cantidad(3500),
      );
    });

    test('no pasa de MAX_CANTIDAD_MILESIMAS', () {
      expect(
        const Cantidad(998000).sumar(const Cantidad(2000)),
        isA<Fallo<Cantidad>>(),
      );
    });
  });

  group('Botones − y +', () {
    test('suben y bajan de 1 en 1, sin bajar de 1', () {
      expect(const Cantidad(2000).paso(sube: true), const Cantidad(3000));
      expect(const Cantidad(2000).paso(sube: false), const Cantidad(1000));
      expect(const Cantidad(1000).paso(sube: false), const Cantidad(1000));
    });

    test('con decimales van al entero siguiente', () {
      expect(const Cantidad(1500).paso(sube: true), const Cantidad(2000));
      expect(const Cantidad(1500).paso(sube: false), const Cantidad(1000));
      // Por debajo de 1, el − no hace nada (nunca sube).
      expect(const Cantidad(500).paso(sube: false), const Cantidad(500));
    });
  });
}

void _conUnidad() {
  test('cantidad con su unidad, en singular solo si es 1', () {
    expect(const Cantidad(1000).conUnidad(Unidad.galon), '1 galón');
    expect(const Cantidad(2000).conUnidad(Unidad.galon), '2 galones');
    expect(const Cantidad(3000).conUnidad(Unidad.unidad), '3 unidades');
    expect(const Cantidad(1500).conUnidad(Unidad.lb), '1.5 lb');
    expect(const Cantidad(500).conUnidad(Unidad.litro), '0.5 litros');
  });
}
