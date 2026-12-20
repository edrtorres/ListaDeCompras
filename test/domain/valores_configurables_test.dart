import 'package:flutter_test/flutter_test.dart';
import 'package:listadecompras/domain/constantes/valores_configurables.dart';
import 'package:listadecompras/domain/valores/categoria.dart';
import 'package:listadecompras/domain/valores/moneda.dart';
import 'package:listadecompras/domain/valores/unidad.dart';

void main() {
  group('RN-05 · Valores configurables', () {
    test('las derivadas salen de las primarias', () {
      expect(ValoresConfigurables.decimalesMonto, 2);
      expect(ValoresConfigurables.maxDecimalesCantidad, 3);
      expect(ValoresConfigurables.unidadesValidas, Unidad.values.toSet());
    });

    test('RN-28 · orden fijo de categorías', () {
      expect(ValoresConfigurables.categoriasValidas.map((c) => c.etiqueta), [
        'Frutas y verduras',
        'Lácteos y huevos',
        'Carnes',
        'Granos y despensa',
        'Limpieza',
        'Otros',
      ]);
      expect(ValoresConfigurables.categoriasValidas.last, Categoria.otros);
    });

    test('RN-50 · lempira por defecto y símbolo de hasta 4 caracteres', () {
      expect(ValoresConfigurables.simboloDefecto, 'L');
      expect(ValoresConfigurables.largoMaxSimbolo, 4);
      expect(Moneda.defecto.simbolo, ValoresConfigurables.simboloDefecto);
    });

    test('RN-61 y RN-62 · archivo compartido', () {
      expect(ValoresConfigurables.versionArchivo, 1);
      expect(ValoresConfigurables.maxProductosArchivo, 150);
      expect(ValoresConfigurables.maxTamanoArchivo, 100 * 1024);
    });
  });
}
