import '../entidades/producto.dart';
import '../entidades/tienda.dart';
import '../valores/categoria.dart';
import '../valores/unidad.dart';

/// Acceso local al catálogo, tiendas y precios vigentes (RN-30 a RN-37).
abstract interface class RepositorioCatalogo {
  Future<T> transaccion<T>(Future<T> Function() accion);

  Stream<List<Producto>> observarProductos();
  Future<Producto?> producto(int id);
  Future<Producto?> productoPorNombreNormalizado(String nombreNormalizado);
  Future<int> crearProducto({
    required String nombre,
    required String nombreNormalizado,
    required Categoria categoria,
    required Unidad unidadDefecto,
    required DateTime creadoEn,
  });
  Future<void> actualizarUnidadProducto(int id, Unidad unidad);

  /// RN-38: cambia nombre, categoría y unidad por defecto del producto, y el
  /// nombre y la categoría de sus filas en listas activas (no en archivadas).
  Future<void> actualizarProducto({
    required int id,
    required String nombre,
    required String nombreNormalizado,
    required Categoria categoria,
    required Unidad unidadDefecto,
  });

  Stream<List<Tienda>> observarTiendas();
  Future<Tienda?> tiendaPorNombreNormalizado(String nombreNormalizado);
  Future<int> contarTiendasActivas();
  Future<int> crearTienda(
    String nombre,
    String nombreNormalizado,
    DateTime creadaEn,
  );
  Future<void> borrarTienda(int id);
  Future<void> renombrarTienda(int id, String nombre, String nombreNormalizado);
  Future<void> ponerTiendaActiva(int id, bool activa);

  /// RN-72: cuántos precios vigentes tiene cada tienda (id → cantidad).
  Future<Map<int, int>> contarPreciosPorTienda();

  Future<List<PrecioCatalogo>> preciosDe(int productoId);
  Future<void> guardarPrecio({
    required int productoId,
    required int tiendaId,
    required int montoCentavos,
    required int cantidadMilesimas,
    required Unidad unidad,
    required DateTime fecha,
  });

  Future<List<String>> listasActivasConProducto(int productoId);
  Future<void> borrarProducto(int productoId);
}
