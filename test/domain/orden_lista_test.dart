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
      'RN-26 · pendientes primero y marcados al final, cada uno por orden',
      () {
        final g = OrdenLista.agrupar([
          item(1, orden: 3, marcado: true),
          item(2, orden: 4),
          item(3, orden: 1),
          item(4, orden: 2, marcado: true),
        ]).single;
        expect(g.pendientes.map((i) => i.id), [3, 2]);
        expect(g.marcados.map((i) => i.id), [4, 1]);
      },
    );

    test('al desmarcar vuelve a su lugar porque conserva su orden', () {
      final g = OrdenLista.agrupar([
        item(1, orden: 1),
        item(2, orden: 2), // estaba marcado y se desmarcó
        item(3, orden: 3),
      ]).single;
      expect(g.pendientes.map((i) => i.id), [1, 2, 3]);
    });

    test('un producto nuevo va al final: último + 1', () {
      expect(OrdenLista.siguiente([]), 1);
      expect(OrdenLista.siguiente([item(1, orden: 4), item(2, orden: 9)]), 10);
    });

    test('arrastrar reparte los mismos órdenes y solo cambia los movidos', () {
      final grupo = [item(1, orden: 2), item(2, orden: 5), item(3, orden: 7)];
      // El tercero pasa al principio.
      expect(OrdenLista.reordenar(grupo, 2, 0), {3: 2, 1: 5, 2: 7});
      // El primero pasa al medio.
      expect(OrdenLista.reordenar(grupo, 0, 1), {2: 2, 1: 5});
      expect(OrdenLista.reordenar(grupo, 1, 1), isEmpty);
    });
  });
}
