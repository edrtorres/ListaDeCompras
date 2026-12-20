import 'package:flutter_test/flutter_test.dart';
import 'package:listadecompras/domain/reglas/aviso_unidad.dart';
import 'package:listadecompras/domain/valores/unidad.dart';

void main() {
  group('RN-25 y RN-42 · Aviso de unidad', () {
    test('avisa cuando solo hay precios en otra dimensión', () {
      expect(
        AvisoUnidad.conNombre('Leche', Unidad.litro, [Unidad.unidad]),
        'Leche: hay precios por unidad, pero en la lista está en litros',
      );
      expect(
        AvisoUnidad.texto(Unidad.unidad, [
          Unidad.kg,
          Unidad.galon,
          Unidad.lb,
          Unidad.kg,
        ]),
        'hay precios por lb, kg y galón, pero en la lista está en unidades',
      );
    });

    test('no avisa si algún precio es compatible (RN-35)', () {
      expect(
        AvisoUnidad.texto(Unidad.litro, [Unidad.unidad, Unidad.galon]),
        isNull,
      );
      expect(AvisoUnidad.texto(Unidad.kg, [Unidad.lb]), isNull);
    });

    test('no avisa si no hay ningún precio', () {
      expect(AvisoUnidad.texto(Unidad.litro, const []), isNull);
    });
  });
}
