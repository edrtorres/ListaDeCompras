import 'package:flutter_test/flutter_test.dart';
import 'package:listadecompras/domain/entidades/item_lista.dart';
import 'package:listadecompras/domain/entidades/producto.dart';
import 'package:listadecompras/domain/entidades/tienda.dart';
import 'package:listadecompras/domain/reglas/comparador.dart';
import 'package:listadecompras/domain/valores/cantidad.dart';
import 'package:listadecompras/domain/valores/categoria.dart';
import 'package:listadecompras/domain/valores/unidad.dart';

ItemLista item(
  int id,
  String nombre,
  Cantidad cantidad,
  Unidad unidad, {
  bool marcado = false,
  int orden = 1,
}) => ItemLista(
  id: id,
  listaId: 1,
  productoId: id,
  nombre: nombre,
  cantidad: cantidad,
  unidad: unidad,
  categoria: Categoria.otros,
  orden: orden,
  marcado: marcado,
  agregadoEn: DateTime(2026, 12, 1),
);

PrecioCatalogo precio(
  int tiendaId,
  int monto,
  int cantidad,
  Unidad unidad,
  DateTime fecha,
) => PrecioCatalogo(
  montoCentavos: monto,
  cantidadMilesimas: cantidad,
  unidad: unidad,
  fecha: fecha,
  tiendaId: tiendaId,
  tiendaNombre: 'Tienda $tiendaId',
);

void main() {
  final ahora = DateTime(2026, 12, 20);
  final tiendaA = const Tienda(id: 1, nombre: 'A', activa: true);
  final tiendaB = const Tienda(id: 2, nombre: 'B', activa: true);

  group('RN-40 · tiendas completas y faltantes', () {
    test('una tienda incompleta se muestra aparte y nunca gana', () {
      final leche = item(10, 'Leche', const Cantidad(1000), Unidad.litro);
      final arroz = item(11, 'Arroz', const Cantidad(2000), Unidad.lb);
      final resultado = Comparador.comparar(
        productos: [leche, arroz],
        datos: DatosComparacion(
          tiendas: [tiendaA, tiendaB],
          preciosPorProducto: {
            10: [precio(1, 1000, 1000, Unidad.litro, ahora)],
            11: [
              precio(1, 2000, 1000, Unidad.lb, ahora),
              precio(2, 3000, 1000, Unidad.lb, ahora),
            ],
          },
        ),
        ahora: ahora,
      );

      expect(resultado.mejorUnLugar?.tienda.id, 1);
      expect(resultado.ningunaTiendaCompleta, false);
      expect(
        resultado.tiendas.any((r) => r.tienda.id == 2 && r.esCompleta == false),
        true,
      );
    });

    test('sin tienda completa avisa y elige la de más precios', () {
      final leche = item(10, 'Leche', const Cantidad(1000), Unidad.litro);
      final arroz = item(11, 'Arroz', const Cantidad(1000), Unidad.lb);
      final resultado = Comparador.comparar(
        productos: [leche, arroz],
        datos: DatosComparacion(
          tiendas: [tiendaA, tiendaB],
          preciosPorProducto: {
            10: [precio(1, 1000, 1000, Unidad.litro, ahora)],
            11: [precio(2, 2000, 1000, Unidad.lb, ahora)],
          },
        ),
        ahora: ahora,
      );

      expect(resultado.mejorUnLugar, isNull);
      expect(resultado.ningunaTiendaCompleta, true);
      expect(resultado.tiendas.first.tienda.id, tiendaA.id);
      expect(resultado.repartido?.recomendado, false);
    });
  });

  group('RN-42 · productos sin precio', () {
    test('se excluyen de totales y se listan', () {
      final leche = item(10, 'Leche', const Cantidad(1000), Unidad.litro);
      final sin = item(12, 'Desconocido', const Cantidad(1000), Unidad.unidad);
      final resultado = Comparador.comparar(
        productos: [leche, sin],
        datos: DatosComparacion(
          tiendas: [tiendaA],
          preciosPorProducto: {
            10: [precio(1, 1000, 1000, Unidad.litro, ahora)],
          },
        ),
        ahora: ahora,
      );

      expect(resultado.sinPrecioEnNinguna, [sin]);
      expect(resultado.mejorUnLugar?.total.centavos, 1000);
    });
  });

  group('RN-44 · reparto determinista', () {
    test('asigna cada producto a la tienda más barata', () {
      final leche = item(10, 'Leche', const Cantidad(1000), Unidad.litro);
      final arroz = item(11, 'Arroz', const Cantidad(1000), Unidad.lb);
      final resultado = Comparador.comparar(
        productos: [leche, arroz],
        datos: DatosComparacion(
          tiendas: [tiendaA, tiendaB],
          preciosPorProducto: {
            10: [
              precio(1, 1200, 1000, Unidad.litro, ahora),
              precio(2, 1000, 1000, Unidad.litro, ahora),
            ],
            11: [
              precio(1, 1000, 1000, Unidad.lb, ahora),
              precio(2, 1100, 1000, Unidad.lb, ahora),
            ],
          },
        ),
        ahora: ahora,
      );

      expect(resultado.repartido?.total.centavos, 2000);
      expect(
        resultado.repartido?.asignaciones
            .singleWhere((a) => a.item.id == 10)
            .tienda
            .id,
        tiendaB.id,
      );
      expect(
        resultado.repartido?.asignaciones
            .singleWhere((a) => a.item.id == 11)
            .tienda
            .id,
        tiendaA.id,
      );
    });
  });

  group('RN-47 · selección de productos', () {
    test('si hay marcados ofrece todos y solo pendientes', () {
      final elecciones = Comparador.elecciones([
        item(1, 'Leche', const Cantidad(1000), Unidad.litro),
        item(2, 'Pan', const Cantidad(1000), Unidad.unidad, marcado: true),
      ]);

      expect(elecciones.todos.length, 2);
      expect(elecciones.soloPendientes?.length, 1);
      expect(elecciones.soloPendientes?.single.nombre, 'Leche');
    });
  });

  group('RN-43 a RN-45 · reparto, ahorro y precios viejos', () {
    test('el ahorro y la recomendación usan el ajuste del usuario', () {
      final leche = item(10, 'Leche', const Cantidad(1000), Unidad.litro);
      final arroz = item(11, 'Arroz', const Cantidad(1000), Unidad.lb);
      DatosComparacion datos(int ahorroMinimo) => DatosComparacion(
        tiendas: [tiendaA, tiendaB],
        preciosPorProducto: {
          10: [
            precio(1, 10000, 1000, Unidad.litro, ahora),
            precio(2, 5000, 1000, Unidad.litro, ahora),
          ],
          11: [
            precio(1, 1000, 1000, Unidad.lb, ahora),
            precio(2, 2000, 1000, Unidad.lb, ahora),
          ],
        },
        ahorroMinimoRepartir: ahorroMinimo,
      );
      final r = Comparador.comparar(
        productos: [leche, arroz],
        datos: datos(4000),
        ahora: ahora,
      );
      // Mejor tienda completa: B = 70.00; repartido = 60.00.
      expect(r.repartido!.ahorro!.centavos, 1000);
      expect(r.repartido!.recomendado, isFalse);
      final conAjuste = Comparador.comparar(
        productos: [leche, arroz],
        datos: datos(500),
        ahora: ahora,
      );
      expect(conAjuste.repartido!.recomendado, isTrue);
    });

    test('la fecha promedio usa la fecha de cada precio usado', () {
      // Mismo total en dos repartos de 2 tiendas: gana el de precios más
      // recientes según los precios usados, no la última fecha de la tienda.
      final a = item(10, 'A', const Cantidad(1000), Unidad.unidad);
      final b = item(11, 'B', const Cantidad(1000), Unidad.unidad);
      final viejo = ahora.subtract(const Duration(days: 40));
      final tiendaC = const Tienda(id: 3, nombre: 'C', activa: true);
      final r = Comparador.comparar(
        productos: [a, b],
        datos: DatosComparacion(
          tiendas: [tiendaA, tiendaB, tiendaC],
          preciosPorProducto: {
            10: [
              precio(1, 1000, 1000, Unidad.unidad, viejo),
              precio(3, 1000, 1000, Unidad.unidad, ahora),
            ],
            11: [
              precio(1, 9000, 1000, Unidad.unidad, ahora),
              precio(2, 1000, 1000, Unidad.unidad, ahora),
            ],
          },
          maxTiendasRepartir: 2,
        ),
        ahora: ahora,
      );
      final tiendas = r.repartido!.tiendas.map((t) => t.id).toSet();
      expect(tiendas, {2, 3});
      expect(r.repartido!.preciosViejos, 0);
    });

    test('RN-45 · cuenta los precios viejos de la tienda más barata', () {
      final leche = item(10, 'Leche', const Cantidad(1000), Unidad.litro);
      final r = Comparador.comparar(
        productos: [leche],
        datos: DatosComparacion(
          tiendas: [tiendaA],
          preciosPorProducto: {
            10: [
              precio(
                1,
                1000,
                1000,
                Unidad.litro,
                ahora.subtract(const Duration(days: 31)),
              ),
            ],
          },
        ),
        ahora: ahora,
      );
      expect(r.mejorUnLugar!.conPrecioViejo, [leche]);
    });

    test('RN-72 · los precios de tiendas que no están activas no cuentan', () {
      final leche = item(10, 'Leche', const Cantidad(1000), Unidad.litro);
      final r = Comparador.comparar(
        productos: [leche],
        datos: DatosComparacion(
          tiendas: [tiendaA],
          preciosPorProducto: {
            10: [precio(2, 1000, 1000, Unidad.litro, ahora)],
          },
        ),
        ahora: ahora,
      );
      expect(r.sinPrecioEnNinguna, [leche]);
    });
  });

  group('RN-42 y RN-25 · Aviso de unidad en el comparador', () {
    test('sin precio compatible: dice en qué unidad hay precios', () {
      // El caso del teléfono de Edwin: la lista pide 1 litro de leche y las
      // dos tiendas tienen el precio por unidad.
      final leche = item(10, 'Leche', const Cantidad(1000), Unidad.litro);
      final pan = item(11, 'Pan', const Cantidad(1000), Unidad.unidad);
      final resultado = Comparador.comparar(
        productos: [leche, pan],
        datos: DatosComparacion(
          tiendas: [tiendaA, tiendaB],
          preciosPorProducto: {
            10: [
              precio(1, 3000, 1000, Unidad.unidad, ahora),
              precio(2, 3100, 1000, Unidad.unidad, ahora),
            ],
          },
        ),
        ahora: ahora,
      );
      expect(resultado.sinPrecioEnNinguna.map((i) => i.nombre), [
        'Leche',
        'Pan',
      ]);
      expect(resultado.avisosUnidad, {
        10: 'hay precios por unidad, pero en la lista está en litros',
      }); // RN-42: sin nada que comparar no hay aviso de "tienda incompleta".
      expect(resultado.nadaQueComparar, isTrue);
      expect(resultado.ningunaTiendaCompleta, isFalse);
    });

    test('un precio de una tienda inactiva no cuenta para el aviso', () {
      final leche = item(10, 'Leche', const Cantidad(1000), Unidad.litro);
      final resultado = Comparador.comparar(
        productos: [leche],
        datos: DatosComparacion(
          tiendas: [tiendaA],
          preciosPorProducto: {
            10: [precio(2, 3100, 1000, Unidad.unidad, ahora)],
          },
        ),
        ahora: ahora,
      );
      expect(resultado.avisosUnidad, isEmpty);
    });
  });
}
