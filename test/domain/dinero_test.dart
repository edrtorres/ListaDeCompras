import 'package:flutter_test/flutter_test.dart';
import 'package:listadecompras/domain/comun/resultado.dart';
import 'package:listadecompras/domain/valores/dinero.dart';
import 'package:listadecompras/domain/valores/moneda.dart';

void main() {
  group('RN-50 · Moneda de la app', () {
    final dolar = (Moneda.desdeTexto(r'US$') as Exito<Moneda>).valor;

    test('el lempira (L) es el símbolo por defecto', () {
      expect(Moneda.defecto.simbolo, 'L');
    });

    test('solo cambia el símbolo y no el monto', () {
      const monto = Dinero(125000);
      expect(monto.centavos, 125000);
      expect(monto.formatear(Moneda.defecto), 'L 1,250.00');
      expect(monto.formatear(dolar), r'US$ 1,250.00');
    });

    test('el símbolo se escribe: de 1 a 4 caracteres sin espacios ni '
        'números', () {
      for (final valido in ['L', r'$', 'Q', r'C$', '₡', 'Lps', ' € ']) {
        expect(Moneda.desdeTexto(valido), isA<Exito<Moneda>>(), reason: valido);
      }
      expect((Moneda.desdeTexto(' € ') as Exito<Moneda>).valor.simbolo, '€');
      for (final invalido in ['', '   ', 'Lempi', 'L 1', 'US D', 'L2']) {
        final r = Moneda.desdeTexto(invalido);
        expect(r, isA<Fallo<Moneda>>(), reason: invalido);
        expect((r as Fallo<Moneda>).mensaje, Moneda.avisoSimbolo);
      }
    });
  });

  group('RN-04 · Dinero en centavos', () {
    test('L 98.50 se guarda como 9850', () {
      final r = Dinero.desdeTexto('98.50');
      expect((r as Exito<Dinero>).valor.centavos, 9850);
    });

    test('acepta enteros, un decimal y comas de miles', () {
      expect((Dinero.desdeTexto('110') as Exito<Dinero>).valor.centavos, 11000);
      expect((Dinero.desdeTexto('98.5') as Exito<Dinero>).valor.centavos, 9850);
      expect(
        (Dinero.desdeTexto('1,250.75') as Exito<Dinero>).valor.centavos,
        125075,
      );
    });

    test('rechaza más de 2 decimales, texto y negativos', () {
      expect(Dinero.desdeTexto('1.234'), isA<Fallo<Dinero>>());
      expect(Dinero.desdeTexto('abc'), isA<Fallo<Dinero>>());
      expect(Dinero.desdeTexto('-5'), isA<Fallo<Dinero>>());
    });

    test('RN-32 · rango de MONTO_MIN a MAX_MONTO_CENTAVOS', () {
      expect(Dinero.desdeTexto('0'), isA<Fallo<Dinero>>());
      expect(Dinero.desdeTexto('0.01'), isA<Exito<Dinero>>());
      expect(Dinero.desdeTexto('999999.99'), isA<Exito<Dinero>>());
      expect(Dinero.desdeTexto('1000000'), isA<Fallo<Dinero>>());
    });
  });

  group('RN-53 · Formato de montos', () {
    test('símbolo, espacio, coma de miles y 2 decimales', () {
      expect(const Dinero(125000).formatear(Moneda.defecto), 'L 1,250.00');
      expect(const Dinero(9800).formatear(Moneda.defecto), 'L 98.00');
      expect(
        const Dinero(380)
            .formatear((Moneda.desdeTexto(r'US$') as Exito<Moneda>).valor),
        r'US$ 3.80',
      );
      expect(const Dinero(99999999).formatear(Moneda.defecto), 'L 999,999.99');
      expect(const Dinero(5).formatear(Moneda.defecto), 'L 0.05');
    });

    test('un monto negativo se muestra sin signo', () {
      expect(const Dinero(-15000).formatear(Moneda.defecto), 'L 150.00');
    });

    test('el campo muestra siempre 2 decimales: "110" → "110.00"', () {
      expect(const Dinero(11000).aTextoDeCampo(), '110.00');
      expect(const Dinero(125000).aTextoDeCampo(), '1250.00');
    });
  });
}
