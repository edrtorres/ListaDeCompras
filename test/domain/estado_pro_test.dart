import 'package:flutter_test/flutter_test.dart';
import 'package:listadecompras/domain/constantes/valores_configurables.dart';
import 'package:listadecompras/domain/entidades/tienda.dart';
import 'package:listadecompras/domain/reglas/estado_pro.dart';

void main() {
  group('RN-70 · Estado Pro', () {
    test('RN-12 · gratis permite hasta 2 listas activas', () {
      expect(EstadoPro.puedeCrearLista(activas: 1, esPro: false), true);
      expect(EstadoPro.puedeCrearLista(activas: 2, esPro: false), false);
    });

    test('RN-75 · gratis permite hasta 50 productos en el catálogo', () {
      expect(ValoresConfigurables.maxProductosGratis, 50);
      expect(EstadoPro.puedeCrearProducto(total: 49, esPro: false), true);
      expect(EstadoPro.puedeCrearProducto(total: 50, esPro: false), false);
      expect(EstadoPro.puedeCrearProducto(total: 500, esPro: true), true);
    });

    test('RN-76 y RN-77 · repetir y compartir son de Pro', () {
      expect(EstadoPro.repetirDisponible(esPro: false), false);
      expect(EstadoPro.repetirDisponible(esPro: true), true);
      expect(EstadoPro.compartirDisponible(esPro: false), false);
      expect(EstadoPro.compartirDisponible(esPro: true), true);
    });

    test('Pro elimina el límite de listas', () {
      expect(EstadoPro.puedeCrearLista(activas: 100, esPro: true), true);
    });

    test('gratis permite hasta 2 tiendas activas', () {
      expect(EstadoPro.puedeCrearTienda(activas: 1, esPro: false), true);
      expect(EstadoPro.puedeCrearTienda(activas: 2, esPro: false), false);
    });

    test('RN-72 · al bajar a gratis quedan las tiendas con más precios', () {
      Tienda t(int id, String nombre) =>
          Tienda(id: id, nombre: nombre, activa: true);
      final quedan = EstadoPro.tiendasQueQuedanActivas([
        (tienda: t(1, 'Colonia'), precios: 3),
        (tienda: t(2, 'Despensa'), precios: 9),
        (tienda: t(3, 'Antorcha'), precios: 3),
      ]);
      expect(quedan, hasLength(ValoresConfigurables.maxTiendasGratis));
      // Empate en 3 precios: gana la primera alfabéticamente.
      expect(quedan, {2, 3});
    });

    test('RN-73 · solo Pro puede ver el reparto detallado', () {
      expect(EstadoPro.repartoDisponible(esPro: false), false);
      expect(EstadoPro.repartoDisponible(esPro: true), true);
    });
  });
}
