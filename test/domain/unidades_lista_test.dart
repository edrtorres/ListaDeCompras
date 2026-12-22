import 'package:flutter_test/flutter_test.dart';
import 'package:listadecompras/domain/reglas/unidades_lista.dart';
import 'package:listadecompras/domain/valores/cantidad.dart';
import 'package:listadecompras/domain/valores/unidad.dart';

void main() {
  group('RN-22 y RN-34 · Unidades en la lista', () {
    test('solo las de la misma dimensión que la presentación', () {
      expect(UnidadesLista.compatibles(Unidad.lb), [Unidad.lb, Unidad.kg]);
      expect(UnidadesLista.compatibles(Unidad.galon), [
        Unidad.litro,
        Unidad.galon,
      ]);
      expect(UnidadesLista.compatibles(Unidad.unidad), [Unidad.unidad]);
      expect(UnidadesLista.compatibles(Unidad.paquete), [Unidad.paquete]);
    });

    test('sin producto (borrado) se ofrecen todas', () {
      expect(UnidadesLista.compatibles(null), Unidad.values);
    });

    test('por defecto, la última usada si es compatible', () {
      expect(
        UnidadesLista.porDefecto(preferida: Unidad.kg, delProducto: Unidad.lb),
        Unidad.kg,
      );
      expect(
        UnidadesLista.porDefecto(
          preferida: Unidad.litro,
          delProducto: Unidad.lb,
        ),
        Unidad.lb,
      );
      expect(
        UnidadesLista.porDefecto(preferida: null, delProducto: Unidad.lb),
        Unidad.lb,
      );
    });

    test('RN-38 · ajustar: pasa a la unidad del producto y redondea arriba '
        'si debe ser entera', () {
      final r = UnidadesLista.ajustar(
        const Cantidad(1500),
        Unidad.litro,
        Unidad.unidad,
      );
      expect(r.unidad, Unidad.unidad);
      expect(r.cantidad, const Cantidad(2000));
      final igual = UnidadesLista.ajustar(
        const Cantidad(1500),
        Unidad.kg,
        Unidad.lb,
      );
      expect(igual.unidad, Unidad.kg);
      expect(igual.cantidad, const Cantidad(1500));
    });
  });
}
