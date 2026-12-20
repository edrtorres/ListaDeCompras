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

    test('RN-50 · lempira por defecto y símbolos de RN-53', () {
      expect(ValoresConfigurables.monedaDefecto, Moneda.hnl);
      expect(Moneda.values.map((m) => '${m.codigo}:${m.simbolo}'), [
        'HNL:L',
        r'USD:US$',
        'GTQ:Q',
        r'NIO:C$',
        'CRC:₡',
      ]);
      expect(Moneda.desdeCodigo('USD'), Moneda.usd);
      expect(Moneda.desdeCodigo('EUR'), isNull);
    });

    test('el alfabeto del id de grupo es base64url (RN-62)', () {
      expect(ValoresConfigurables.alfabetoIdGrupo.length, 64);
    });
  });
}
