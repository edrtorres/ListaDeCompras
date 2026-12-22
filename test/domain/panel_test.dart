import 'package:flutter_test/flutter_test.dart';
import 'package:listadecompras/domain/constantes/valores_configurables.dart';
import 'package:listadecompras/domain/entidades/item_lista.dart';
import 'package:listadecompras/domain/entidades/lista.dart';
import 'package:listadecompras/domain/entidades/panel.dart';
import 'package:listadecompras/domain/entidades/producto.dart';
import 'package:listadecompras/domain/reglas/panel.dart';
import 'package:listadecompras/domain/valores/cantidad.dart';
import 'package:listadecompras/domain/valores/categoria.dart';
import 'package:listadecompras/domain/valores/dinero.dart';
import 'package:listadecompras/domain/valores/unidad.dart';

void main() {
  final hoy = DateTime(2026, 12, 21);
  var siguienteId = 1;

  ItemLista item(
    String nombre,
    int? centavos, {
    bool marcado = true,
    Categoria categoria = Categoria.otros,
  }) => ItemLista(
    id: siguienteId++,
    listaId: 0,
    productoId: null,
    nombre: nombre,
    cantidad: const Cantidad(1000),
    unidad: Unidad.unidad,
    categoria: categoria,
    orden: 0,
    marcado: marcado,
    agregadoEn: hoy,
    costoEstimado: centavos == null ? null : Dinero(centavos),
  );

  ListaConItems compra(
    DateTime fecha,
    List<ItemLista> items, {
    int? presupuesto,
    bool archivada = true,
  }) => ListaConItems(
    Lista(
      id: siguienteId++,
      nombre: 'Compra',
      archivada: archivada,
      creadaEn: fecha,
      archivadaEn: archivada ? fecha : null,
      presupuesto: presupuesto == null ? null : Dinero(presupuesto),
    ),
    items,
  );

  PrecioCatalogo precio(
    int centavos, {
    String tienda = 'Maxi',
    Unidad unidad = Unidad.lb,
    int milesimas = 1000,
    DateTime? fecha,
  }) => PrecioCatalogo(
    montoCentavos: centavos,
    cantidadMilesimas: milesimas,
    unidad: unidad,
    fecha: fecha ?? hoy,
    tiendaNombre: tienda,
  );

  group('RN-90 · Qué cuenta', () {
    test('solo las compras terminadas y solo lo tachado', () {
      final datos = PanelReglas.calcular(
        listas: [
          compra(hoy, [item('Pan', 1000), item('Café', 5000, marcado: false)]),
          compra(hoy, [item('Leche', 9000)], archivada: false),
        ],
        precios: PreciosPanel.vacio,
        hoy: hoy,
      );
      expect(datos.hayCompras, isTrue);
      expect(datos.mes.gastado, const Dinero(1000));
    });

    test('sin compras terminadas no hay datos', () {
      final datos = PanelReglas.calcular(
        listas: [
          compra(hoy, [item('Pan', 1000)], archivada: false),
        ],
        precios: PreciosPanel.vacio,
        hoy: hoy,
      );
      expect(datos.hayCompras, isFalse);
    });

    test('el periodo son MESES_PANEL meses contando el actual', () {
      expect(ValoresConfigurables.mesesPanel, 6);
      expect(PanelReglas.inicioPeriodo(hoy), DateTime(2026, 7));
      expect(
        PanelReglas.inicioPeriodo(DateTime(2026, 3, 5)),
        DateTime(2025, 10),
      );
    });
  });

  group('RN-91 · Gasto del mes', () {
    test('compara con el mes pasado y redondea el porcentaje', () {
      final mes = PanelReglas.resumenMes([
        compra(DateTime(2026, 11, 10), [item('A', 30000)]),
        compra(DateTime(2026, 12, 2), [item('B', 40000)]),
      ], hoy);
      expect(mes.gastado, const Dinero(40000));
      // 400 / 300 = 133.33 % → 33 % más.
      expect(mes.variacionPorcentaje, 33);
    });

    test('sin porcentaje si el mes pasado fue 0', () {
      final mes = PanelReglas.resumenMes([
        compra(DateTime(2026, 12, 2), [item('B', 40000)]),
      ], hoy);
      expect(mes.variacionPorcentaje, isNull);
    });

    test('bajar da un porcentaje negativo', () {
      final mes = PanelReglas.resumenMes([
        compra(DateTime(2026, 11, 2), [item('A', 40000)]),
        compra(DateTime(2026, 12, 2), [item('B', 30000)]),
      ], hoy);
      expect(mes.variacionPorcentaje, -25);
    });

    test('cuenta las compras del mes dentro del presupuesto', () {
      final mes = PanelReglas.resumenMes([
        compra(hoy, [item('A', 10000)], presupuesto: 10000),
        compra(hoy, [item('B', 20000)], presupuesto: 15000),
        compra(hoy, [item('C', 5000)]),
        compra(DateTime(2026, 11, 3), [item('D', 1)], presupuesto: 100),
      ], hoy);
      expect(mes.conPresupuesto, 2);
      expect(mes.dentroDelPresupuesto, 1);
    });

    test('enero se compara con diciembre del año anterior', () {
      final mes = PanelReglas.resumenMes([
        compra(DateTime(2026, 12, 20), [item('A', 10000)]),
        compra(DateTime(2027, 1, 3), [item('B', 15000)]),
      ], DateTime(2027, 1, 10));
      expect(mes.variacionPorcentaje, 50);
    });
  });

  group('RN-92 · Gasto por mes', () {
    test('seis meses del más viejo al actual, con ceros', () {
      final meses = PanelReglas.gastoPorMes([
        compra(DateTime(2026, 12, 1), [item('A', 1000)]),
        compra(DateTime(2026, 12, 9), [item('B', 500)]),
        compra(DateTime(2026, 9, 9), [item('C', 700)]),
        compra(DateTime(2026, 5, 9), [item('Vieja', 999)]),
      ], hoy);
      expect([for (final m in meses) m.mes], [7, 8, 9, 10, 11, 12]);
      expect(
        [for (final m in meses) m.total.centavos],
        [0, 0, 700, 0, 0, 1500],
      );
    });
  });

  group('RN-93 · Gasto por categoría', () {
    test('de mayor a menor, con porcentaje, sin categorías en 0', () {
      final filas = PanelReglas.gastoPorCategoria([
        compra(hoy, [
          item('Pollo', 30000, categoria: Categoria.carnes),
          item('Leche', 10000, categoria: Categoria.lacteosYHuevos),
          item('Res', 50000, categoria: Categoria.carnes),
          item('Jabón', null, categoria: Categoria.limpieza),
          item(
            'Queso',
            9000,
            marcado: false,
            categoria: Categoria.lacteosYHuevos,
          ),
        ]),
      ]);
      expect(
        [for (final f in filas) f.categoria],
        [Categoria.carnes, Categoria.lacteosYHuevos],
      );
      expect(filas.first.total, const Dinero(80000));
      expect([for (final f in filas) f.porcentaje], [89, 11]);
    });
  });

  group('RN-94 · Precios que cambiaron', () {
    test('compara por unidad base y separa subidas y bajadas', () {
      final precios = [
        // De L 20.00 a L 25.00 la libra: +25 %.
        PrecioConAnterior(
          productoNombre: 'Arroz',
          actual: precio(2500),
          anterior: precio(2000, fecha: DateTime(2026, 10)),
        ),
        // L 100.00 por 5 lb (20/lb) a L 18.00 por 1 lb: −10 %.
        PrecioConAnterior(
          productoNombre: 'Frijoles',
          actual: precio(1800),
          anterior: precio(10000, milesimas: 5000, fecha: DateTime(2026, 9)),
        ),
        // Igual: no cuenta.
        PrecioConAnterior(
          productoNombre: 'Sal',
          actual: precio(500),
          anterior: precio(500),
        ),
        // Vigente de hace más de 6 meses: no cuenta.
        PrecioConAnterior(
          productoNombre: 'Azúcar',
          actual: precio(3000, fecha: DateTime(2026, 5)),
          anterior: precio(1000, fecha: DateTime(2026, 4)),
        ),
      ];
      final subidas = PanelReglas.cambiosDePrecio(precios, hoy, subidas: true);
      final bajadas = PanelReglas.cambiosDePrecio(precios, hoy, subidas: false);
      expect(
        [for (final c in subidas) (c.productoNombre, c.porcentaje)],
        [('Arroz', 25)],
      );
      expect(
        [for (final c in bajadas) (c.productoNombre, c.porcentaje)],
        [('Frijoles', -10)],
      );
    });

    test('las MAX_CAMBIOS_PRECIO más grandes; empate: la más reciente', () {
      final precios = [
        for (final (i, sube) in [10, 50, 30, 50, 20].indexed)
          PrecioConAnterior(
            productoNombre: 'P$i',
            actual: precio(100 + sube, fecha: DateTime(2026, 12, 1 + i)),
            anterior: precio(100),
          ),
      ];
      final subidas = PanelReglas.cambiosDePrecio(precios, hoy, subidas: true);
      expect(subidas, hasLength(ValoresConfigurables.maxCambiosPrecio));
      expect([for (final c in subidas) c.productoNombre], ['P3', 'P1', 'P2']);
    });

    test('no compara entre dimensiones distintas', () {
      final cambios = PanelReglas.cambiosDePrecio(
        [
          PrecioConAnterior(
            productoNombre: 'Huevos',
            actual: precio(500, unidad: Unidad.unidad),
            anterior: precio(400, unidad: Unidad.lb),
          ),
        ],
        hoy,
        subidas: true,
      );
      expect(cambios, isEmpty);
    });
  });

  group('RN-95 · Tiendas que más convienen', () {
    PrecioDeProducto vigente(
      int producto,
      int centavos,
      String tienda, {
      Unidad unidad = Unidad.lb,
      int milesimas = 1000,
    }) => PrecioDeProducto(
      productoId: producto,
      productoNombre: 'P$producto',
      precio: precio(
        centavos,
        tienda: tienda,
        unidad: unidad,
        milesimas: milesimas,
      ),
    );

    test(
      'gana el menor por unidad base; empate o una sola tienda no cuentan',
      () {
        final filas = PanelReglas.tiendasQueConvienen([
          // 1 kg a L 40.00 = L 18.14/lb gana a L 20.00/lb.
          vigente(1, 4000, 'Maxi', unidad: Unidad.kg),
          vigente(1, 2000, 'Colonia'),
          vigente(2, 1500, 'Colonia'),
          vigente(2, 1600, 'Maxi'),
          vigente(3, 1000, 'Colonia'),
          vigente(3, 1000, 'Maxi'),
          vigente(4, 900, 'Colonia'),
          vigente(5, 700, 'Despensa'),
          vigente(5, 800, 'Maxi'),
        ]);
        expect(
          [for (final f in filas) (f.nombre, f.veces)],
          [('Colonia', 1), ('Despensa', 1), ('Maxi', 1)],
        );
      },
    );
  });

  group('RN-96 · Lo que más compras', () {
    test('cuenta compras con el producto tachado, en el periodo', () {
      final filas = PanelReglas.masComprados([
        compra(hoy, [
          item('Pan', 1),
          item('Leche', 1),
          item('Café', 1, marcado: false),
        ]),
        compra(hoy, [item('Pan', 1), item('Pan', 1)]),
        compra(hoy, [item('Leche', 1), item('Arroz', 1)]),
      ]);
      expect(
        [for (final f in filas) (f.nombre, f.veces)],
        [('Leche', 2), ('Pan', 2), ('Arroz', 1)],
      );
    });

    test('hasta MAX_MAS_COMPRADOS', () {
      final filas = PanelReglas.masComprados([
        compra(hoy, [for (var i = 0; i < 9; i++) item('P$i', 1)]),
      ]);
      expect(filas, hasLength(ValoresConfigurables.maxMasComprados));
    });
  });
}
