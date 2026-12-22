import 'package:flutter_test/flutter_test.dart';
import 'package:listadecompras/domain/textos/textos.dart';
import 'package:listadecompras/domain/valores/categoria.dart';
import 'package:listadecompras/domain/valores/idioma.dart';
import 'package:listadecompras/domain/valores/nombre.dart';

void main() {
  tearDown(() => Textos.actual = const Textos(Idioma.espanol));

  group('RN-56 · Idioma', () {
    test('teléfono en español → español; en inglés → inglés', () {
      expect(Idioma.delTelefono('es'), Idioma.espanol);
      expect(Idioma.delTelefono('ES'), Idioma.espanol);
      expect(Idioma.delTelefono('en'), Idioma.ingles);
    });

    test('teléfono en un tercer idioma → inglés', () {
      expect(Idioma.delTelefono('fr'), Idioma.ingles);
      expect(Idioma.delTelefono('pt'), Idioma.ingles);
    });

    test('el idioma guardado se lee por su código', () {
      expect(Idioma.desdeCodigo('es'), Idioma.espanol);
      expect(Idioma.desdeCodigo('en'), Idioma.ingles);
      expect(Idioma.desdeCodigo('xx'), isNull);
      expect(Idioma.desdeCodigo(null), isNull);
    });

    test('cada idioma se muestra con su propio nombre', () {
      expect(Idioma.espanol.nombre, 'Español');
      expect(Idioma.ingles.nombre, 'English');
    });

    test('los textos del dominio cambian con el idioma', () {
      final fecha = DateTime(2026, 12, 20);
      expect(Categoria.frutasYVerduras.etiqueta, 'Frutas y verduras');
      expect(Nombre.porDefectoLista(fecha), 'Compra del 20 dic');

      Textos.actual = const Textos(Idioma.ingles);
      expect(Categoria.frutasYVerduras.etiqueta, 'Fruits and vegetables');
      expect(Nombre.porDefectoLista(fecha), 'Shopping Dec 20');
    });
  });
}
