import '../valores/dinero.dart';
import 'item_lista.dart';
import 'tienda.dart';

/// Resultado para una tienda en el modo «En un solo lugar» (RN-40 a RN-46).
final class ResultadoTienda {
  const ResultadoTienda({
    required this.tienda,
    required this.total,
    required this.cantidadPrecios,
    required this.totalProductos,
    required this.faltantes,
    required this.esCompleta,
    required this.fechaMasReciente,
    this.conPrecioViejo = const [],
  });

  final Tienda tienda;
  final Dinero total;
  final int cantidadPrecios;
  final int totalProductos;
  final List<ItemLista> faltantes;
  final bool esCompleta;
  final DateTime? fechaMasReciente;

  /// RN-45: productos cuyo precio en esta tienda es viejo (RN-33).
  final List<ItemLista> conPrecioViejo;
}

/// Asignación de un producto a una tienda en la compra repartida (RN-44).
final class AsignacionProducto {
  const AsignacionProducto({
    required this.item,
    required this.tienda,
    required this.costo,
    required this.fechaPrecio,
    this.precioViejo = false,
  });

  final ItemLista item;
  final Tienda tienda;
  final Dinero costo;

  /// Fecha del precio usado (RN-44: desempate por fecha promedio).
  final DateTime fechaPrecio;

  /// RN-45: el precio usado es viejo (RN-33).
  final bool precioViejo;
}

/// Resultado completo del reparto (RN-43, RN-44, RN-45 y RN-73).
final class ResultadoRepartido {
  const ResultadoRepartido({
    required this.total,
    required this.asignaciones,
    required this.recomendado,
    this.ahorro,
    this.fechaPromedio,
  });

  final Dinero total;
  final List<AsignacionProducto> asignaciones;

  /// RN-43: ahorra más que `AHORRO_MINIMO_REPARTIR` frente a la mejor tienda
  /// completa. Sin tienda completa nunca se recomienda.
  final bool recomendado;

  /// Cuánto menos cuesta que la mejor tienda completa; null si no hay una.
  final Dinero? ahorro;
  final DateTime? fechaPromedio;

  /// RN-45: productos del reparto con precio viejo.
  List<ItemLista> get conPrecioViejo => [
    for (final a in asignaciones)
      if (a.precioViejo) a.item,
  ];

  int get preciosViejos => conPrecioViejo.length;

  List<Tienda> get tiendas {
    final ids = <int>{};
    return [
      for (final asignacion in asignaciones)
        if (ids.add(asignacion.tienda.id)) asignacion.tienda,
    ];
  }
}

/// Resultado del comparador para una selección de productos (RN-47).
final class ComparacionLista {
  const ComparacionLista({
    required this.tiendas,
    required this.sinPrecioEnNinguna,
    required this.repartido,
    required this.mejorUnLugar,
    this.avisosUnidad = const {},
  });

  final List<ResultadoTienda> tiendas;
  final List<ItemLista> sinPrecioEnNinguna;

  /// RN-42 y RN-25: id del producto sin precio → aviso de unidad
  /// ("hay precios por unidad, pero en la lista está en litros").
  final Map<int, String> avisosUnidad;
  final ResultadoRepartido? repartido;
  final ResultadoTienda? mejorUnLugar;

  /// RN-42: ningún producto tiene un precio compatible en las tiendas
  /// activas, así que no hay totales que comparar.
  bool get nadaQueComparar =>
      sinPrecioEnNinguna.isNotEmpty &&
      tiendas.every((resultado) => resultado.totalProductos == 0);

  /// RN-41: hay productos con precio, pero ninguna tienda los tiene todos.
  bool get ningunaTiendaCompleta =>
      !nadaQueComparar &&
      mejorUnLugar == null &&
      tiendas.isNotEmpty &&
      !tiendas.any((resultado) => resultado.esCompleta);

  /// RN-41 y RN-45: la tienda que se muestra primero (la más barata
  /// completa o, si no hay, la de más precios).
  ResultadoTienda? get destacada => mejorUnLugar ?? tiendas.firstOrNull;
}
