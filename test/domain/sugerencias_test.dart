import 'package:flutter_test/flutter_test.dart';
import 'package:listadecompras/domain/entidades/producto.dart';
import 'package:listadecompras/domain/reglas/sugerencias.dart';
import 'package:listadecompras/domain/valores/categoria.dart';
import 'package:listadecompras/domain/valores/unidad.dart';

UsoProducto uso(int id, String nombre, int veces, {int dia = 10}) =>
    UsoProducto(
      producto: Producto(
        id: id,
        nombre: nombre,
        categoria: Categoria.otros,
        unidadDefecto: Unidad.unidad,
      ),
      veces: veces,
      ultimaVez: DateTime(2026, 12, dia),
    );

void main() {
  group('RN-27 · Compras frecuentes', () {
    test('los más agregados primero, sin los que ya están en la lista', () {
      final s = Sugerencias.frecuentes(
        [
          uso(1, 'Pan', 2),
          uso(2, 'Huevos', 5),
          uso(3, 'Leche', 9),
          uso(4, 'Azúcar', 3),
        ],
        enLaLista: {3},
      );
      expect(s.map((p) => p.nombre), ['Huevos', 'Azúcar', 'Pan']);
    });

    test('como máximo MAX_SUGERENCIAS (8)', () {
      final s = Sugerencias.frecuentes([
        for (var i = 1; i <= 12; i++) uso(i, 'P$i', i),
      ], enLaLista: {});
      expect(s, hasLength(8));
    });

    test('empates: el más reciente y luego el nombre', () {
      final s = Sugerencias.frecuentes([
        uso(1, 'Café', 2, dia: 5),
        uso(2, 'Arroz', 2, dia: 5),
        uso(3, 'Sal', 2, dia: 9),
      ], enLaLista: {});
      expect(s.map((p) => p.nombre), ['Sal', 'Arroz', 'Café']);
    });

    test('cuenta los últimos DIAS_FRECUENTES (60) días', () {
      expect(Sugerencias.desde(DateTime(2026, 12, 31)), DateTime(2026, 11, 1));
    });
  });
}
