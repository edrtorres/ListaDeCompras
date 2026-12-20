import 'package:flutter_test/flutter_test.dart';
import 'package:listadecompras/domain/comun/resultado.dart';
import 'package:listadecompras/domain/valores/dinero.dart';
import 'package:listadecompras/domain/valores/moneda.dart';

void main() {
  group('RN-50 a RN-53 · Ajustes de moneda', () {
    test('RN-52 · el monto no cambia al cambiar solo el símbolo', () {
      const monto = Dinero(125000);
      final quetzal = (Moneda.desdeTexto('Q') as Exito<Moneda>).valor;
      expect(monto.formatear(Moneda.defecto), 'L 1,250.00');
      expect(monto.formatear(quetzal), 'Q 1,250.00');
      expect(monto.centavos, 125000);
    });

    test('RN-50 · dos monedas con el mismo símbolo son iguales', () {
      expect((Moneda.desdeTexto(' L ') as Exito<Moneda>).valor, Moneda.defecto);
    });
  });
}
