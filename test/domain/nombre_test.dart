import 'package:flutter_test/flutter_test.dart';
import 'package:listadecompras/domain/comun/resultado.dart';
import 'package:listadecompras/domain/valores/nombre.dart';

void main() {
  group('RN-20 · Nombre normalizado', () {
    test('"Plátano" y "platano " son el mismo producto', () {
      expect(Nombre.normalizar('Plátano'), Nombre.normalizar('platano '));
    });

    test('quita mayúsculas, tildes, diéresis y espacios extra', () {
      expect(Nombre.normalizar('  Pingüino   ÁÉÍÓÚ  '), 'pinguino aeiou');
    });

    test('la ñ se conserva: "año" no es "ano"', () {
      expect(Nombre.normalizar('Año'), 'año');
      expect(Nombre.normalizar('An\u0303o'), 'año'); // ñ con tilde combinable
      expect(Nombre.normalizar('Año'), isNot(Nombre.normalizar('ano')));
    });

    test('nombre de producto de 1 a 50 caracteres', () {
      expect(Nombre.validarProducto('  Leche '), isA<Exito<String>>());
      expect((Nombre.validarProducto('  Leche ') as Exito).valor, 'Leche');
      expect(Nombre.validarProducto('   '), isA<Fallo<String>>());
      expect(Nombre.validarProducto('a' * 50), isA<Exito<String>>());
      expect(Nombre.validarProducto('a' * 51), isA<Fallo<String>>());
    });
  });

  group('RN-10 · Nombre de lista', () {
    test('por defecto: "Compra del <día> <mes abreviado>"', () {
      expect(
        Nombre.porDefectoLista(DateTime(2026, 12, 20)),
        'Compra del 20 dic',
      );
      expect(Nombre.porDefectoLista(DateTime(2027, 1, 3)), 'Compra del 3 ene');
    });

    test('se guarda sin espacios al inicio ni al final', () {
      final r = Nombre.validarLista('  Súper de la semana ');
      expect((r as Exito<String>).valor, 'Súper de la semana');
    });

    test('obligatorio y hasta 40 caracteres', () {
      expect(Nombre.validarLista(''), isA<Fallo<String>>());
      expect(Nombre.validarLista('a' * 40), isA<Exito<String>>());
      expect(
        (Nombre.validarLista('a' * 41) as Fallo).mensaje,
        'El nombre puede tener hasta 40 caracteres',
      );
    });

    test('cuenta caracteres, no bytes: 40 letras con tilde caben', () {
      expect(Nombre.validarLista('á' * 40), isA<Exito<String>>());
    });
  });

  group('RN-30 · Nombre de tienda', () {
    test('obligatorio y hasta 40 caracteres', () {
      expect(Nombre.validarTienda(''), isA<Fallo<String>>());
      expect(Nombre.validarTienda('Súper Central'), isA<Exito<String>>());
      expect(Nombre.validarTienda('a' * 40), isA<Exito<String>>());
      expect(Nombre.validarTienda('a' * 41), isA<Fallo<String>>());
    });

    test('se compara sin mayúsculas ni tildes', () {
      expect(
        Nombre.normalizar('  Súper   Central  '),
        Nombre.normalizar('super central'),
      );
    });
  });
}
