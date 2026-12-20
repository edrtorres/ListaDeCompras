import 'package:flutter_test/flutter_test.dart';
import 'package:listadecompras/domain/entidades/producto.dart';
import 'package:listadecompras/domain/reglas/busqueda_catalogo.dart';
import 'package:listadecompras/domain/valores/categoria.dart';
import 'package:listadecompras/domain/valores/unidad.dart';

void main() {
  Producto p(int id, String nombre) => Producto(
    id: id,
    nombre: nombre,
    categoria: Categoria.otros,
    unidadDefecto: Unidad.unidad,
  );

  final catalogo = [
    p(1, 'Aguacate'),
    p(2, 'Café molido'),
    p(3, 'Leche'),
    p(4, 'Plátano maduro'),
    p(5, 'Queso seco'),
  ];

  group('RN-29 · Buscar en el catálogo', () {
    test('sin texto devuelve todo', () {
      expect(BusquedaCatalogo.filtrar(catalogo, '  '), hasLength(5));
    });

    test('RN-20 · sin mayúsculas, tildes ni espacios extra', () {
      expect(
        BusquedaCatalogo.filtrar(catalogo, '  PLATANO ').map((x) => x.id),
        [4],
      );
      expect(BusquedaCatalogo.filtrar(catalogo, 'cafe').map((x) => x.id), [2]);
    });

    test('primero los que empiezan con el texto', () {
      expect(BusquedaCatalogo.filtrar(catalogo, 'se').map((x) => x.id), [5]);
      expect(BusquedaCatalogo.filtrar(catalogo, 'a').map((x) => x.id), [
        1,
        2,
        4,
      ]);
    });

    test('sin coincidencias, lista vacía', () {
      expect(BusquedaCatalogo.filtrar(catalogo, 'Pollo'), isEmpty);
    });

    test('existe compara el nombre completo normalizado', () {
      expect(BusquedaCatalogo.existe(catalogo, 'leche '), isTrue);
      expect(BusquedaCatalogo.existe(catalogo, 'lech'), isFalse);
      expect(BusquedaCatalogo.existe(catalogo, ''), isFalse);
    });
  });
}
