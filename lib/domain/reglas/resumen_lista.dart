import '../entidades/item_lista.dart';
import '../valores/dinero.dart';
import 'calculo_precios.dart';

/// Lo que se muestra de una lista: progreso y total estimado (RN-13, RN-14).
final class ResumenLista {
  const ResumenLista({
    required this.totalProductos,
    required this.marcados,
    required this.totalEstimado,
    required this.sinPrecio,
  });

  factory ResumenLista.de(List<ItemLista> items) {
    var marcados = 0;
    var sinPrecio = 0;
    var total = Dinero.cero;
    for (final item in items) {
      if (item.marcado) marcados++;
      final precio = item.precioEstimado;
      if (precio == null) {
        sinPrecio++;
      } else {
        // RN-55: el total suma los costos ya redondeados de cada producto.
        total += CalculoPrecios.costo(precio, item.cantidad);
      }
    }
    return ResumenLista(
      totalProductos: items.length,
      marcados: marcados,
      totalEstimado: total,
      sinPrecio: sinPrecio,
    );
  }

  final int totalProductos;
  final int marcados;
  final Dinero totalEstimado;

  /// Productos sin precio estimado: la nota "sin precio: N productos" (RN-14).
  final int sinPrecio;

  bool get vacia => totalProductos == 0;

  /// RN-13: marcados ÷ total, de 0 a 1. Una lista vacía da 0.
  double get progreso => vacia ? 0 : marcados / totalProductos;

  /// RN-13 en porcentaje entero, redondeado con la mitad hacia arriba.
  int get porcentaje =>
      vacia ? 0 : (marcados * 200 + totalProductos) ~/ (totalProductos * 2);

  /// Nota de RN-14, o null si todos tienen precio.
  String? get notaSinPrecio => sinPrecio == 0
      ? null
      : 'sin precio: $sinPrecio ${sinPrecio == 1 ? 'producto' : 'productos'}';
}
