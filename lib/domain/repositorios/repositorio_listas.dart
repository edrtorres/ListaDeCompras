import '../entidades/item_lista.dart';
import '../entidades/lista.dart';
import '../entidades/producto.dart';
import '../valores/cantidad.dart';
import '../valores/categoria.dart';
import '../valores/dinero.dart';
import '../valores/unidad.dart';

/// Datos de un producto nuevo en una lista.
final class NuevoItem {
  const NuevoItem({
    required this.listaId,
    required this.productoId,
    required this.nombre,
    required this.cantidad,
    required this.unidad,
    required this.categoria,
    required this.orden,
    required this.agregadoEn,
  });

  final int listaId;
  final int productoId;
  final String nombre;
  final Cantidad cantidad;
  final Unidad unidad;
  final Categoria categoria;
  final int orden;
  final DateTime agregadoEn;
}

/// Cambios a un producto de una lista. Un campo nulo no cambia.
final class CambiosItem {
  const CambiosItem({this.cantidad, this.unidad, this.categoria, this.marcado});

  final Cantidad? cantidad;
  final Unidad? unidad;
  final Categoria? categoria;
  final bool? marcado;
}

/// Acceso a listas, sus productos y la parte del catálogo que necesitan.
/// La implementación vive en `data` (RN-01: base de datos del teléfono).
abstract interface class RepositorioListas {
  /// Ejecuta [accion] de forma atómica: o se guarda todo o nada.
  Future<T> transaccion<T>(Future<T> Function() accion);

  // ---- Listas ----
  Stream<List<ListaConItems>> observarListas();
  Stream<ListaConItems?> observarLista(int id);
  Future<Lista?> lista(int id);
  Future<int> contarListasActivas();
  Future<int> contarProductos();
  Future<int> crearLista(String nombre, DateTime creadaEn);
  Future<void> renombrarLista(int id, String nombre);
  Future<void> archivarLista(int id, DateTime archivadaEn);
  Future<void> actualizarPresupuesto(int id, Dinero? presupuesto);

  /// Listas activas, la más antigua primero (RN-65: combinar con una).
  Future<List<Lista>> listasActivas();

  /// Nombres de todas las listas, activas y archivadas (RN-11).
  Future<List<String>> nombresDeListas();
  Future<void> borrarLista(int id);
  Future<void> guardarResumenCompra({
    required String nombreLista,
    required Dinero gastado,
    required Dinero? presupuesto,
    required DateTime fecha,
  });

  // ---- Productos de una lista ----
  Future<List<ItemLista>> itemsDeLista(int listaId);
  Future<ItemLista?> item(int id);
  Future<int> insertarItem(NuevoItem item);
  Future<void> actualizarItem(int id, CambiosItem cambios);
  Future<void> borrarItem(int id);

  // ---- Catálogo ----
  Future<Producto?> producto(int id);
  Future<Producto?> productoPorNombreNormalizado(String nombreNormalizado);
  Future<int> crearProducto({
    required String nombre,
    required String nombreNormalizado,
    required Categoria categoria,
    required Unidad unidadDefecto,
    required DateTime creadoEn,
  });

  /// RN-22 y RN-25: precios vigentes del producto en tiendas activas.
  Future<List<PrecioCatalogo>> preciosActivosDe(int productoId);

  /// RN-22: unidad con la que se agregó el producto la última vez.
  Future<Unidad?> ultimaUnidadUsada(int productoId);

  /// RN-27: veces que se agregó cada producto a una lista desde [desde].
  Future<List<UsoProducto>> usosDesde(DateTime desde);
}
