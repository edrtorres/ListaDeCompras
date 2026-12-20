import '../comun/resultado.dart';
import '../constantes/valores_configurables.dart';
import '../entidades/cuentas_compra.dart';
import '../entidades/item_lista.dart';
import '../valores/dinero.dart';

/// Cálculos puros del presupuesto de una lista (RN-81 a RN-86).
abstract final class CuentasCompraReglas {
  /// RN-80: valida el presupuesto opcional.
  static Resultado<Dinero?> presupuesto(String texto) {
    if (texto.trim().isEmpty) return const Exito(null);
    return Dinero.desdeTexto(texto);
  }

  /// RN-81 y RN-83: cada costo es el estimado de RN-25; los productos sin
  /// precio no suman.
  static CuentasCompra calcular(List<ItemLista> items, Dinero? presupuesto) {
    var carrito = 0;
    var pendiente = 0;
    var sinPrecio = 0;
    final costoPendiente = <int, Dinero?>{};

    for (final item in items) {
      final costo = item.costoEstimado;
      if (item.marcado) {
        if (costo == null) {
          sinPrecio++;
        } else {
          carrito += costo.centavos;
        }
      } else {
        costoPendiente[item.id] = costo;
        if (costo == null) {
          sinPrecio++;
        } else {
          pendiente += costo.centavos;
        }
      }
    }

    final teQuedan = presupuesto == null
        ? null
        : Dinero(presupuesto.centavos - carrito);
    return CuentasCompra(
      enElCarrito: Dinero(carrito),
      faltaComprar: Dinero(pendiente),
      teQuedan: teQuedan,
      sinPrecio: sinPrecio,
      costoPendiente: costoPendiente,
    );
  }

  /// RN-84: cuánto se pasa al marcar un costo adicional.
  static Dinero? excedenteAlMarcar(
    CuentasCompra cuentas,
    Dinero? presupuesto,
    Dinero costo,
  ) {
    if (presupuesto == null) return null;
    final nuevo = cuentas.enElCarrito.centavos + costo.centavos;
    if (nuevo <= presupuesto.centavos) return null;
    return Dinero(nuevo - presupuesto.centavos);
  }

  /// RN-85: cuánto se pasa si se compra todo.
  static Dinero? excedenteSiCompraTodo(
    CuentasCompra cuentas,
    Dinero? presupuesto,
  ) {
    if (presupuesto == null) return null;
    final total = cuentas.enElCarrito.centavos + cuentas.faltaComprar.centavos;
    if (total <= presupuesto.centavos) return null;
    return Dinero(total - presupuesto.centavos);
  }

  /// RN-86: indica si queda igual o menos del porcentaje configurado.
  static bool cercaDelLimite(CuentasCompra cuentas, Dinero presupuesto) {
    final teQuedan = cuentas.teQuedan?.centavos;
    if (teQuedan == null) return false;
    // teQuedan ≤ presupuesto × % ÷ 100, en enteros (sin double).
    return teQuedan * 100 <=
        presupuesto.centavos * ValoresConfigurables.porcentajeAvisoPresupuesto;
  }

  /// RN-85: el producto pendiente [itemId] cuesta más de lo que queda.
  static bool yaNoAlcanza(CuentasCompra cuentas, int itemId) {
    final costo = cuentas.costoPendiente[itemId];
    final teQuedan = cuentas.teQuedan;
    return costo != null &&
        teQuedan != null &&
        costo.centavos > teQuedan.centavos;
  }

  /// RN-83: aviso de productos que no suman por no tener precio.
  static String? avisoSinPrecio(CuentasCompra cuentas) {
    final n = cuentas.sinPrecio;
    if (n == 0) return null;
    return 'El presupuesto no incluye $n '
        '${n == 1 ? 'producto' : 'productos'} sin precio';
  }
}
