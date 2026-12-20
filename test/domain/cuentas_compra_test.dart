import 'package:flutter_test/flutter_test.dart';
import 'package:listadecompras/domain/comun/resultado.dart';
import 'package:listadecompras/domain/entidades/item_lista.dart';
import 'package:listadecompras/domain/reglas/cuentas_compra.dart';
import 'package:listadecompras/domain/valores/cantidad.dart';
import 'package:listadecompras/domain/valores/categoria.dart';
import 'package:listadecompras/domain/valores/dinero.dart';
import 'package:listadecompras/domain/valores/unidad.dart';

ItemLista item({
  required int id,
  required bool marcado,
  Dinero? estimado,
  Dinero? pagado,
}) => ItemLista(
  id: id,
  listaId: 1,
  productoId: id,
  nombre: 'Producto $id',
  cantidad: const Cantidad(1000),
  unidad: Unidad.unidad,
  categoria: Categoria.otros,
  orden: id,
  marcado: marcado,
  agregadoEn: DateTime(2026, 12, 1),
  costoEstimado: estimado,
  precioPagado: pagado,
);

void main() {
  group('RN-80 · Presupuesto', () {
    test('vacío significa sin presupuesto', () {
      expect(CuentasCompraReglas.presupuesto(''), isA<Exito<Dinero?>>());
      expect(
        (CuentasCompraReglas.presupuesto('') as Exito<Dinero?>).valor,
        isNull,
      );
    });

    test('el monto debe estar dentro de RN-32', () {
      expect(CuentasCompraReglas.presupuesto('0'), isA<Fallo<Dinero?>>());
      expect(CuentasCompraReglas.presupuesto('100.00'), isA<Exito<Dinero?>>());
    });
  });

  group('RN-81 y RN-82 · Cuentas con precio pagado', () {
    test('pagado reemplaza al estimado en el carrito', () {
      final cuentas = CuentasCompraReglas.calcular([
        item(
          id: 1,
          marcado: true,
          estimado: const Dinero(500),
          pagado: const Dinero(700),
        ),
      ], const Dinero(1000));

      expect(cuentas.enElCarrito, const Dinero(700));
      expect(cuentas.teQuedan, const Dinero(300));
      expect(cuentas.faltaComprar, Dinero.cero);
    });

    test('sin precio estimado ni pagado no suma', () {
      final cuentas = CuentasCompraReglas.calcular([
        item(id: 1, marcado: true),
        item(id: 2, marcado: false),
      ], const Dinero(1000));

      expect(cuentas.enElCarrito, Dinero.cero);
      expect(cuentas.faltaComprar, Dinero.cero);
      expect(cuentas.sinPrecio, 2);
    });
  });

  group('RN-84 a RN-86 · Avisos', () {
    test('detecta el excedente al marcar', () {
      final cuentas = CuentasCompraReglas.calcular([
        item(id: 1, marcado: true, estimado: const Dinero(800)),
      ], const Dinero(1000));
      expect(
        CuentasCompraReglas.excedenteAlMarcar(
          cuentas,
          const Dinero(1000),
          const Dinero(300),
        ),
        const Dinero(100),
      );
    });

    test('avisa si comprar todo supera el presupuesto', () {
      final cuentas = CuentasCompraReglas.calcular([
        item(id: 1, marcado: true, estimado: const Dinero(600)),
        item(id: 2, marcado: false, estimado: const Dinero(500)),
      ], const Dinero(1000));
      expect(
        CuentasCompraReglas.excedenteSiCompraTodo(cuentas, const Dinero(1000)),
        const Dinero(100),
      );
    });

    test('cerca del límite usa el 10 por ciento', () {
      final cuentas = CuentasCompraReglas.calcular([
        item(id: 1, marcado: true, estimado: const Dinero(910)),
      ], const Dinero(1000));
      expect(
        CuentasCompraReglas.cercaDelLimite(cuentas, const Dinero(1000)),
        true,
      );
    });
  });

  group('RN-83, RN-85 y RN-86 · Avisos calculados en el dominio', () {
    test('RN-86 · cerca del límite: igual o menos del 10 %', () {
      const presupuesto = Dinero(10000);
      final justo = CuentasCompraReglas.calcular([
        item(id: 1, marcado: true, estimado: const Dinero(9000)),
      ], presupuesto);
      expect(CuentasCompraReglas.cercaDelLimite(justo, presupuesto), isTrue);
      final holgado = CuentasCompraReglas.calcular([
        item(id: 1, marcado: true, estimado: const Dinero(8999)),
      ], presupuesto);
      expect(CuentasCompraReglas.cercaDelLimite(holgado, presupuesto), isFalse);
    });

    test(
      'RN-85 · "Ya no alcanza" cuando el pendiente cuesta más que lo que queda',
      () {
        final cuentas = CuentasCompraReglas.calcular([
          item(id: 1, marcado: true, estimado: const Dinero(8000)),
          item(id: 2, marcado: false, estimado: const Dinero(3000)),
          item(id: 3, marcado: false, estimado: const Dinero(1000)),
        ], const Dinero(10000));
        expect(CuentasCompraReglas.yaNoAlcanza(cuentas, 2), isTrue);
        expect(CuentasCompraReglas.yaNoAlcanza(cuentas, 3), isFalse);
      },
    );

    test('RN-83 · aviso de productos sin precio', () {
      final cuentas = CuentasCompraReglas.calcular([
        item(id: 1, marcado: true),
        item(id: 2, marcado: false, estimado: const Dinero(100)),
      ], const Dinero(10000));
      expect(
        CuentasCompraReglas.avisoSinPrecio(cuentas),
        'El presupuesto no incluye 1 producto sin precio',
      );
    });
  });
}
