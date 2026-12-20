import 'dart:math' as math;

import '../constantes/valores_configurables.dart';
import '../entidades/comparacion.dart';
import '../entidades/item_lista.dart';
import '../entidades/producto.dart';
import '../entidades/tienda.dart';
import '../valores/dinero.dart';
import 'aviso_unidad.dart';
import 'calculo_precios.dart';

/// Datos disponibles para comparar un conjunto de productos (RN-40 a RN-46).
final class DatosComparacion {
  const DatosComparacion({
    required this.tiendas,
    required this.preciosPorProducto,
    this.diasPrecioViejo = ValoresConfigurables.diasPrecioViejo,
    this.ahorroMinimoRepartir = ValoresConfigurables.ahorroMinimoRepartir,
    this.maxTiendasRepartir = ValoresConfigurables.maxTiendasRepartir,
  });

  final List<Tienda> tiendas;
  final Map<int, List<PrecioCatalogo>> preciosPorProducto;
  final int diasPrecioViejo;
  final int ahorroMinimoRepartir;
  final int maxTiendasRepartir;
}

/// Costo de un producto en una tienda y el precio del que sale.
typedef _Costo = ({Dinero costo, PrecioCatalogo precio});

/// Comparador puro: no usa Flutter, SQLite ni dependencias externas.
abstract final class Comparador {
  /// RN-47: si hay marcados, devuelve el conjunto completo y el pendiente.
  static ({List<ItemLista> todos, List<ItemLista>? soloPendientes}) elecciones(
    List<ItemLista> items,
  ) {
    final hayMarcados = items.any((item) => item.marcado);
    return (
      todos: items,
      soloPendientes: hayMarcados
          ? items.where((item) => !item.marcado).toList()
          : null,
    );
  }

  /// RN-44: orden de RN-28 (categoría, pendientes antes que marcados y
  /// campo `orden`).
  static int _ordenLista(ItemLista a, ItemLista b) {
    final categoria = a.categoria.index.compareTo(b.categoria.index);
    if (categoria != 0) return categoria;
    if (a.marcado != b.marcado) return a.marcado ? 1 : -1;
    final orden = a.orden.compareTo(b.orden);
    return orden != 0 ? orden : a.id.compareTo(b.id);
  }

  /// Compara los [productos] contra tiendas y precios vigentes.
  static ComparacionLista comparar({
    required List<ItemLista> productos,
    required DatosComparacion datos,
    required DateTime ahora,
  }) {
    final ordenados = [...productos]..sort(_ordenLista);
    final idsTiendas = {for (final t in datos.tiendas) t.id};
    bool esViejo(PrecioCatalogo p) => CalculoPrecios.precioEsViejo(
      p.fecha,
      ahora,
      dias: datos.diasPrecioViejo,
    );

    final sinPrecioEnNinguna = <ItemLista>[];
    // tienda → producto de la lista → costo (RN-34, RN-55).
    final costoPorTienda = <int, Map<int, _Costo>>{};

    for (final item in ordenados) {
      final productoId = item.productoId;
      var conPrecio = false;
      if (productoId != null) {
        for (final precio in datos.preciosPorProducto[productoId] ?? const []) {
          final tiendaId = precio.tiendaId;
          if (tiendaId == null || !idsTiendas.contains(tiendaId)) continue;
          final costo = CalculoPrecios.costoCatalogo(
            precio,
            item.unidad,
            item.cantidad,
          );
          if (costo == null) continue;
          conPrecio = true;
          costoPorTienda.putIfAbsent(tiendaId, () => {})[item.id] = (
            costo: costo,
            precio: precio,
          );
        }
      }
      if (!conPrecio) sinPrecioEnNinguna.add(item);
    }

    // RN-42 y RN-25: avisar si el producto sí tiene precios, pero en una
    // unidad de otra dimensión.
    final avisosUnidad = <int, String>{};
    for (final item in sinPrecioEnNinguna) {
      final aviso = AvisoUnidad.texto(item.unidad, [
        for (final p in datos.preciosPorProducto[item.productoId] ?? const [])
          if (idsTiendas.contains(p.tiendaId)) p.unidad,
      ]);
      if (aviso != null) avisosUnidad[item.id] = aviso;
    }

    final idsSinPrecio = {for (final i in sinPrecioEnNinguna) i.id};
    final comparables = [
      for (final item in ordenados)
        if (!idsSinPrecio.contains(item.id)) item,
    ];

    final resultados = <ResultadoTienda>[];
    for (final tienda in datos.tiendas) {
      final costos = costoPorTienda[tienda.id] ?? const {};
      var totalCentavos = 0;
      DateTime? masReciente;
      final faltantes = <ItemLista>[];
      final viejos = <ItemLista>[];
      for (final item in comparables) {
        final costo = costos[item.id];
        if (costo == null) {
          faltantes.add(item);
          continue;
        }
        totalCentavos += costo.costo.centavos;
        if (esViejo(costo.precio)) viejos.add(item);
        if (masReciente == null || costo.precio.fecha.isAfter(masReciente)) {
          masReciente = costo.precio.fecha;
        }
      }
      resultados.add(
        ResultadoTienda(
          tienda: tienda,
          total: Dinero(totalCentavos),
          cantidadPrecios: costos.length,
          totalProductos: comparables.length,
          faltantes: faltantes,
          esCompleta: comparables.isNotEmpty && faltantes.isEmpty,
          fechaMasReciente: masReciente,
          conPrecioViejo: viejos,
        ),
      );
    }

    // RN-40, RN-41 y RN-46.
    resultados.sort((a, b) {
      if (a.esCompleta != b.esCompleta) return a.esCompleta ? -1 : 1;
      if (!a.esCompleta) {
        final cantidad = b.cantidadPrecios.compareTo(a.cantidadPrecios);
        if (cantidad != 0) return cantidad;
      }
      final costo = a.total.centavos.compareTo(b.total.centavos);
      if (costo != 0) return costo;
      final fechaA = a.fechaMasReciente;
      final fechaB = b.fechaMasReciente;
      if (fechaA != null && fechaB != null) {
        final fecha = fechaB.compareTo(fechaA);
        if (fecha != 0) return fecha;
      }
      return a.tienda.nombre.compareTo(b.tienda.nombre);
    });

    final completas = resultados.where((r) => r.esCompleta).toList();
    final mejorUnLugar = completas.isEmpty ? null : completas.first;

    final repartido = _repartido(
      comparables: comparables,
      costoPorTienda: costoPorTienda,
      datos: datos,
      mejorUnLugar: mejorUnLugar,
      esViejo: esViejo,
    );

    return ComparacionLista(
      tiendas: resultados,
      sinPrecioEnNinguna: sinPrecioEnNinguna,
      avisosUnidad: avisosUnidad,
      repartido: repartido,
      mejorUnLugar: mejorUnLugar,
    );
  }

  /// RN-44: mejor combinación de 1 a `MAX_TIENDAS_REPARTIR` tiendas.
  static ResultadoRepartido? _repartido({
    required List<ItemLista> comparables,
    required Map<int, Map<int, _Costo>> costoPorTienda,
    required DatosComparacion datos,
    required ResultadoTienda? mejorUnLugar,
    required bool Function(PrecioCatalogo) esViejo,
  }) {
    if (comparables.isEmpty) return null;

    int preciosDe(Tienda t) => (costoPorTienda[t.id] ?? const {}).length;
    final candidatas = datos.tiendas.where((t) => preciosDe(t) > 0).toList()
      ..sort((a, b) {
        final cantidad = preciosDe(b).compareTo(preciosDe(a));
        return cantidad != 0 ? cantidad : a.nombre.compareTo(b.nombre);
      });
    if (candidatas.isEmpty) return null;

    final limitadas = candidatas
        .take(ValoresConfigurables.maxTiendasEvaluadas)
        .toList();
    final maximo = math.min(datos.maxTiendasRepartir, limitadas.length);
    ResultadoRepartido? mejor;
    for (var cantidad = 1; cantidad <= maximo; cantidad++) {
      for (final conjunto in _combinaciones(limitadas, cantidad)) {
        final candidato = _probar(
          conjunto,
          comparables: comparables,
          costoPorTienda: costoPorTienda,
          datos: datos,
          mejorUnLugar: mejorUnLugar,
          esViejo: esViejo,
        );
        if (candidato != null && _ganaRepartido(candidato, mejor)) {
          mejor = candidato;
        }
      }
    }
    return mejor;
  }

  /// RN-44: asigna cada producto a su tienda más barata dentro de
  /// [conjunto]. Null si a algún producto le falta precio en el conjunto.
  static ResultadoRepartido? _probar(
    List<Tienda> conjunto, {
    required List<ItemLista> comparables,
    required Map<int, Map<int, _Costo>> costoPorTienda,
    required DatosComparacion datos,
    required ResultadoTienda? mejorUnLugar,
    required bool Function(PrecioCatalogo) esViejo,
  }) {
    final asignaciones = <AsignacionProducto>[];
    final asignadosPorTienda = <int, int>{};
    var total = 0;
    for (final item in comparables) {
      final opciones = <(Tienda, _Costo)>[
        for (final tienda in conjunto)
          if (costoPorTienda[tienda.id]?[item.id] case final costo?)
            (tienda, costo),
      ];
      if (opciones.isEmpty) return null;
      opciones.sort((a, b) {
        final costo = a.$2.costo.centavos.compareTo(b.$2.costo.centavos);
        if (costo != 0) return costo;
        final asignadas = (asignadosPorTienda[b.$1.id] ?? 0).compareTo(
          asignadosPorTienda[a.$1.id] ?? 0,
        );
        if (asignadas != 0) return asignadas;
        return a.$1.nombre.compareTo(b.$1.nombre);
      });
      final (tienda, costo) = opciones.first;
      asignaciones.add(
        AsignacionProducto(
          item: item,
          tienda: tienda,
          costo: costo.costo,
          fechaPrecio: costo.precio.fecha,
          precioViejo: esViejo(costo.precio),
        ),
      );
      asignadosPorTienda.update(tienda.id, (n) => n + 1, ifAbsent: () => 1);
      total += costo.costo.centavos;
    }

    final promedio = DateTime.fromMillisecondsSinceEpoch(
      asignaciones.fold<int>(
            0,
            (suma, a) => suma + a.fechaPrecio.millisecondsSinceEpoch,
          ) ~/
          asignaciones.length,
    );
    final ahorro = mejorUnLugar == null
        ? null
        : Dinero(mejorUnLugar.total.centavos - total);
    return ResultadoRepartido(
      total: Dinero(total),
      asignaciones: asignaciones,
      ahorro: ahorro,
      recomendado:
          ahorro != null && ahorro.centavos > datos.ahorroMinimoRepartir,
      fechaPromedio: promedio,
    );
  }

  static bool _ganaRepartido(
    ResultadoRepartido candidato,
    ResultadoRepartido? mejor,
  ) {
    if (mejor == null) return true;
    final costo = candidato.total.centavos.compareTo(mejor.total.centavos);
    if (costo != 0) return costo < 0;
    final tiendas = candidato.tiendas.length.compareTo(mejor.tiendas.length);
    if (tiendas != 0) return tiendas < 0;

    final promedioCandidato = candidato.fechaPromedio;
    final promedioMejor = mejor.fechaPromedio;
    if (promedioCandidato != null && promedioMejor != null) {
      final fecha = promedioMejor.compareTo(promedioCandidato);
      if (fecha != 0) return fecha < 0;
    }
    final nombresCandidato =
        candidato.tiendas.map((tienda) => tienda.nombre).toList()..sort();
    final nombresMejor = mejor.tiendas.map((tienda) => tienda.nombre).toList()
      ..sort();
    for (
      var i = 0;
      i < math.min(nombresCandidato.length, nombresMejor.length);
      i++
    ) {
      final nombre = nombresCandidato[i].compareTo(nombresMejor[i]);
      if (nombre != 0) return nombre < 0;
    }
    return false;
  }

  static Iterable<List<Tienda>> _combinaciones(
    List<Tienda> tiendas,
    int cantidad,
  ) sync* {
    Iterable<List<Tienda>> visitar(int inicio, List<Tienda> actual) sync* {
      if (actual.length == cantidad) {
        yield [...actual];
        return;
      }
      for (var i = inicio; i < tiendas.length; i++) {
        yield* visitar(i + 1, [...actual, tiendas[i]]);
      }
    }

    yield* visitar(0, const []);
  }
}
