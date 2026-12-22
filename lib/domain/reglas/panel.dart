import '../comun/fraccion.dart';
import '../constantes/valores_configurables.dart';
import '../entidades/lista.dart';
import '../entidades/panel.dart';
import '../valores/categoria.dart';
import '../valores/dinero.dart';
import 'calculo_precios.dart';
import 'cuentas_compra.dart';

/// Métricas de la pestaña Resumen (RN-90 a RN-96). Funciones puras: solo
/// usan las compras terminadas con sus montos guardados (RN-15) y los
/// precios del catálogo.
abstract final class PanelReglas {
  /// Calcula todo el panel para el día [hoy].
  static DatosPanel calcular({
    required List<ListaConItems> listas,
    required PreciosPanel precios,
    required DateTime hoy,
  }) {
    final compras = [
      for (final l in listas)
        if (l.lista.archivada && l.lista.archivadaEn != null) l,
    ];
    final desde = inicioPeriodo(hoy);
    final recientes = [
      for (final c in compras)
        if (!c.lista.archivadaEn!.isBefore(desde)) c,
    ];
    return DatosPanel(
      hayCompras: compras.isNotEmpty,
      mes: resumenMes(compras, hoy),
      porMes: gastoPorMes(compras, hoy),
      porCategoria: gastoPorCategoria(recientes),
      subidas: cambiosDePrecio(precios.conAnterior, hoy, subidas: true),
      bajadas: cambiosDePrecio(precios.conAnterior, hoy, subidas: false),
      tiendas: tiendasQueConvienen(precios.vigentes),
      masComprados: masComprados(recientes),
    );
  }

  /// RN-90: primer día del periodo: `MESES_PANEL` meses contando el actual.
  static DateTime inicioPeriodo(DateTime hoy) =>
      DateTime(hoy.year, hoy.month - (ValoresConfigurables.mesesPanel - 1));

  /// RN-90: lo gastado en una compra terminada: los costos guardados de lo
  /// tachado (igual que "Gastaste", RN-88).
  static Dinero gastoDe(ListaConItems compra) =>
      CuentasCompraReglas.calcular(compra.items, null).enElCarrito;

  static bool _mismoMes(DateTime fecha, int anio, int mes) =>
      fecha.year == anio && fecha.month == mes;

  static int _totalMes(List<ListaConItems> compras, int anio, int mes) {
    var total = 0;
    for (final c in compras) {
      if (_mismoMes(c.lista.archivadaEn!, anio, mes)) {
        total += gastoDe(c).centavos;
      }
    }
    return total;
  }

  /// RN-91: el mes actual contra el pasado y el presupuesto.
  static ResumenMes resumenMes(List<ListaConItems> compras, DateTime hoy) {
    final pasado = DateTime(hoy.year, hoy.month - 1);
    final actual = _totalMes(compras, hoy.year, hoy.month);
    final anterior = _totalMes(compras, pasado.year, pasado.month);
    var conPresupuesto = 0;
    var dentro = 0;
    for (final c in compras) {
      final presupuesto = c.lista.presupuesto;
      if (presupuesto == null ||
          !_mismoMes(c.lista.archivadaEn!, hoy.year, hoy.month)) {
        continue;
      }
      conPresupuesto++;
      if (gastoDe(c).centavos <= presupuesto.centavos) dentro++;
    }
    return ResumenMes(
      gastado: Dinero(actual),
      variacionPorcentaje: anterior == 0
          ? null
          : (Fraccion.cociente(actual * 100, anterior)).redondearMitadArriba() -
                100,
      conPresupuesto: conPresupuesto,
      dentroDelPresupuesto: dentro,
    );
  }

  /// RN-92: un total por mes, del más viejo al actual.
  static List<GastoMes> gastoPorMes(
    List<ListaConItems> compras,
    DateTime hoy,
  ) => [
    for (var i = ValoresConfigurables.mesesPanel - 1; i >= 0; i--)
      if (DateTime(hoy.year, hoy.month - i) case final m)
        GastoMes(
          anio: m.year,
          mes: m.month,
          total: Dinero(_totalMes(compras, m.year, m.month)),
        ),
  ];

  /// RN-93: lo tachado de [compras] sumado por categoría, de mayor a menor.
  static List<GastoCategoria> gastoPorCategoria(List<ListaConItems> compras) {
    final totales = <Categoria, int>{};
    for (final c in compras) {
      for (final item in c.items) {
        final costo = item.costoEstimado;
        if (!item.marcado || costo == null) continue;
        totales[item.categoria] =
            (totales[item.categoria] ?? 0) + costo.centavos;
      }
    }
    final total = totales.values.fold(0, (a, b) => a + b);
    final filas = [
      for (final MapEntry(:key, :value) in totales.entries)
        if (value > 0)
          GastoCategoria(
            categoria: key,
            total: Dinero(value),
            porcentaje: Fraccion.cociente(
              value * 100,
              total,
            ).redondearMitadArriba(),
          ),
    ];
    filas.sort((a, b) {
      final porMonto = b.total.centavos.compareTo(a.total.centavos);
      return porMonto != 0
          ? porMonto
          : a.categoria.index.compareTo(b.categoria.index);
    });
    return filas;
  }

  /// RN-94: las subidas (o bajadas) más grandes del periodo.
  static List<CambioPrecio> cambiosDePrecio(
    List<PrecioConAnterior> precios,
    DateTime hoy, {
    required bool subidas,
  }) {
    final desde = inicioPeriodo(hoy);
    final cambios = <CambioPrecio>[];
    for (final p in precios) {
      if (p.actual.fecha.isBefore(desde)) continue;
      if (p.actual.unidad.dimension != p.anterior.unidad.dimension) continue;
      final anterior = CalculoPrecios.porUnidadBase(p.anterior);
      if (anterior == Fraccion.entero(0)) continue;
      final relacion = CalculoPrecios.porUnidadBase(p.actual) / anterior;
      final porcentaje =
          (relacion * Fraccion.entero(100)).redondearMitadArriba() - 100;
      if (porcentaje == 0 || (porcentaje > 0) != subidas) continue;
      cambios.add(
        CambioPrecio(
          productoNombre: p.productoNombre,
          tiendaNombre: p.actual.tiendaNombre ?? '',
          porcentaje: porcentaje,
          fecha: p.actual.fecha,
        ),
      );
    }
    cambios.sort((a, b) {
      final porTamano = b.porcentaje.abs().compareTo(a.porcentaje.abs());
      if (porTamano != 0) return porTamano;
      final porFecha = b.fecha.compareTo(a.fecha);
      return porFecha != 0
          ? porFecha
          : a.productoNombre.compareTo(b.productoNombre);
    });
    return cambios.take(ValoresConfigurables.maxCambiosPrecio).toList();
  }

  /// RN-95: cuántos productos gana cada tienda (el menor precio por unidad
  /// base sin empate, entre al menos 2 tiendas).
  static List<Conteo> tiendasQueConvienen(List<PrecioDeProducto> vigentes) {
    final porProducto = <int, List<PrecioDeProducto>>{};
    for (final p in vigentes) {
      porProducto.putIfAbsent(p.productoId, () => []).add(p);
    }
    final ganadas = <String, int>{};
    for (final precios in porProducto.values) {
      final tiendas = {for (final p in precios) p.precio.tiendaNombre};
      if (tiendas.length < 2) continue;
      final dimension = precios.first.precio.unidad.dimension;
      if (precios.any((p) => p.precio.unidad.dimension != dimension)) {
        continue;
      }
      final unitarios = [
        for (final p in precios) (p, CalculoPrecios.porUnidadBase(p.precio)),
      ]..sort((a, b) => a.$2.compareTo(b.$2));
      if (unitarios[0].$2 == unitarios[1].$2) continue;
      final ganadora = unitarios[0].$1.precio.tiendaNombre;
      if (ganadora == null) continue;
      ganadas[ganadora] = (ganadas[ganadora] ?? 0) + 1;
    }
    return _ordenar(ganadas);
  }

  /// RN-96: los productos tachados en más compras del periodo.
  static List<Conteo> masComprados(List<ListaConItems> compras) {
    final veces = <String, int>{};
    for (final c in compras) {
      final nombres = {
        for (final item in c.items)
          if (item.marcado) item.nombre,
      };
      for (final nombre in nombres) {
        veces[nombre] = (veces[nombre] ?? 0) + 1;
      }
    }
    return _ordenar(veces).take(ValoresConfigurables.maxMasComprados).toList();
  }

  static List<Conteo> _ordenar(Map<String, int> conteos) {
    final filas = [
      for (final MapEntry(:key, :value) in conteos.entries) Conteo(key, value),
    ];
    filas.sort((a, b) {
      final porVeces = b.veces.compareTo(a.veces);
      return porVeces != 0 ? porVeces : a.nombre.compareTo(b.nombre);
    });
    return filas;
  }
}
