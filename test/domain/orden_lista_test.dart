import 'package:flutter_test/flutter_test.dart';
import 'package:listadecompras/domain/reglas/orden_lista.dart';
import 'package:listadecompras/domain/valores/categoria.dart';

import '../ayudas/items.dart';

void main() {
  group('RN-28 · Orden en la lista', () {
    test(
      'agrupa en el orden fijo de CATEGORIAS_VALIDAS y omite las vacías',
      () {
        final grupos = OrdenLista.agrupar([
          item(1, categoria: Categoria.limpieza),
          item(2, categoria: Categoria.frutasYVerduras),
          item(3, categoria: Categoria.otros),
          item(4, categoria: Categoria.lacteosYHuevos),
        ]);
        expect(grupos.map((g) => g.categoria), [
          Categoria.frutasYVerduras,
          Categoria.lacteosYHuevos,
          Categoria.limpieza,
          Categoria.otros,
        ]);
      },
    );

    test(
      'RN-26 · los marcados se quedan en su lugar dentro de la categoría',
      () {
        final g = OrdenLista.agrupar([
          item(1, orden: 3, marcado: true),
          item(2, orden: 4),
          item(3, orden: 1),
          item(4, orden: 2, marcado: true),
        ]).single;
        expect(g.items.map((i) => i.id), [3, 4, 1, 2]);
      },
    );

    test('RN-26 · una categoría con todo tachado sigue apareciendo', () {
      final g = OrdenLista.agrupar([item(1, marcado: true)]).single;
      expect(g.items.map((i) => i.id), [1]);
    });

    test('al desmarcar vuelve a su lugar porque conserva su orden', () {
      final g = OrdenLista.agrupar([
        item(1, orden: 1),
        item(2, orden: 2), // estaba marcado y se desmarcó
        item(3, orden: 3),
      ]).single;
      expect(g.items.map((i) => i.id), [1, 2, 3]);
    });

    test('un producto nuevo va al final: último + 1', () {
      expect(OrdenLista.siguiente([]), 1);
      expect(OrdenLista.siguiente([item(1, orden: 4), item(2, orden: 9)]), 10);
    });

    test('RN-16 · para repetir: todos, por categoría y orden', () {
      final todos = OrdenLista.paraRepetir([
        item(1, categoria: Categoria.otros, orden: 1),
        item(2, categoria: Categoria.carnes, orden: 2, marcado: true),
        item(3, categoria: Categoria.carnes, orden: 1),
      ]);
      expect(todos.map((i) => i.id), [3, 2, 1]);
    });
  });
}
