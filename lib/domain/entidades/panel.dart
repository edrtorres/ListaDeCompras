import '../valores/categoria.dart';
import '../valores/dinero.dart';
import 'producto.dart';

/// RN-95: precio vigente de un producto en una tienda activa.
final class PrecioDeProducto {
  const PrecioDeProducto({
    required this.productoId,
    required this.productoNombre,
    required this.precio,
  });

  final int productoId;
  final String productoNombre;
  final PrecioCatalogo precio;
}

/// RN-94: precio vigente de un producto en una tienda y el anterior, el más
/// reciente del historial.
final class PrecioConAnterior {
  const PrecioConAnterior({
    required this.productoNombre,
    required this.actual,
    required this.anterior,
  });

  final String productoNombre;

  /// Lleva la tienda (`tiendaNombre`).
  final PrecioCatalogo actual;
  final PrecioCatalogo anterior;
}

/// Los precios que necesita el panel (RN-94, RN-95).
final class PreciosPanel {
  const PreciosPanel({required this.vigentes, required this.conAnterior});

  static const vacio = PreciosPanel(vigentes: [], conAnterior: []);

  final List<PrecioDeProducto> vigentes;
  final List<PrecioConAnterior> conAnterior;
}

/// RN-92: lo gastado en un mes.
final class GastoMes {
  const GastoMes({required this.anio, required this.mes, required this.total});

  final int anio;
  final int mes;
  final Dinero total;
}

/// RN-91: el mes actual.
final class ResumenMes {
  const ResumenMes({
    required this.gastado,
    required this.variacionPorcentaje,
    required this.conPresupuesto,
    required this.dentroDelPresupuesto,
  });

  final Dinero gastado;

  /// Contra el mes pasado; nulo si el mes pasado fue 0.
  final int? variacionPorcentaje;

  /// Compras del mes con presupuesto, y cuántas quedaron dentro de él.
  final int conPresupuesto;
  final int dentroDelPresupuesto;
}

/// RN-93: lo gastado en una categoría y su parte del total.
final class GastoCategoria {
  const GastoCategoria({
    required this.categoria,
    required this.total,
    required this.porcentaje,
  });

  final Categoria categoria;
  final Dinero total;
  final int porcentaje;
}

/// RN-94: un precio que subió o bajó.
final class CambioPrecio {
  const CambioPrecio({
    required this.productoNombre,
    required this.tiendaNombre,
    required this.porcentaje,
    required this.fecha,
  });

  final String productoNombre;
  final String tiendaNombre;

  /// Positivo si subió, negativo si bajó.
  final int porcentaje;
  final DateTime fecha;
}

/// RN-95 y RN-96: un nombre con un conteo (tienda o producto).
final class Conteo {
  const Conteo(this.nombre, this.veces);

  final String nombre;
  final int veces;
}

/// Todo lo que muestra la pestaña Resumen (RN-90 a RN-96).
final class DatosPanel {
  const DatosPanel({
    required this.hayCompras,
    required this.mes,
    required this.porMes,
    required this.porCategoria,
    required this.subidas,
    required this.bajadas,
    required this.tiendas,
    required this.masComprados,
  });

  final bool hayCompras;
  final ResumenMes mes;
  final List<GastoMes> porMes;
  final List<GastoCategoria> porCategoria;
  final List<CambioPrecio> subidas;
  final List<CambioPrecio> bajadas;
  final List<Conteo> tiendas;
  final List<Conteo> masComprados;
}
