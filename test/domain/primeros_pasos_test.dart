import 'package:flutter_test/flutter_test.dart';
import 'package:listadecompras/domain/reglas/primeros_pasos.dart';

void main() {
  group('RN-17 · Primeros pasos', () {
    test('sin datos, ningún paso hecho y el siguiente es la tienda', () {
      final e = PrimerosPasos.calcular(
        tiendas: 0,
        precios: 0,
        hayListaConProductos: false,
      );
      expect(e.hechos, isEmpty);
      expect(e.siguiente, PasoInicio.tienda);
      expect(PrimerosPasos.mostrar(terminados: false, estado: e), isTrue);
    });

    test('cada paso se marca solo cuando se cumple', () {
      final e = PrimerosPasos.calcular(
        tiendas: 1,
        precios: 0,
        hayListaConProductos: true,
      );
      expect(e.hechos, {PasoInicio.tienda, PasoInicio.lista});
      expect(e.siguiente, PasoInicio.precio);
      expect(e.completos, isFalse);
    });

    test('con los 3 hechos o ya terminada, no se muestra', () {
      final completa = PrimerosPasos.calcular(
        tiendas: 2,
        precios: 5,
        hayListaConProductos: true,
      );
      expect(completa.completos, isTrue);
      expect(completa.siguiente, isNull);
      expect(
        PrimerosPasos.mostrar(terminados: false, estado: completa),
        isFalse,
      );
      final vacia = PrimerosPasos.calcular(
        tiendas: 0,
        precios: 0,
        hayListaConProductos: false,
      );
      expect(PrimerosPasos.mostrar(terminados: true, estado: vacia), isFalse);
    });
  });
}
