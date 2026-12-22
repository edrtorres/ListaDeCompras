import 'package:flutter_test/flutter_test.dart';
import 'package:listadecompras/domain/valores/apariencia.dart';

void main() {
  group('RN-57 · Apariencia', () {
    test('sin elección (o con un valor desconocido) sigue al teléfono', () {
      expect(Apariencia.desdeCodigo(null), Apariencia.automatico);
      expect(Apariencia.desdeCodigo('xx'), Apariencia.automatico);
    });

    test('la elección guardada se lee por su código', () {
      for (final a in Apariencia.values) {
        expect(Apariencia.desdeCodigo(a.codigo), a);
      }
    });
  });
}
