import '../entidades/panel.dart';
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
    required int presentacionMilesimas,
    required DateTime creadoEn,
  });

  /// RN-38: cambia nombre, categoría y presentación del producto, y el
  /// nombre y la categoría de sus filas en listas activas (no en archivadas).
  ///
  /// Si cambia la presentación (RN-34), cada precio vigente pasa al
  /// historial: el de las tiendas de [preciosConvertidos] (tienda → monto en
  /// centavos) queda vigente con el monto nuevo y la presentación nueva; los
  /// demás se quitan. Las filas de listas activas con una unidad de otra
  /// dimensión pasan a la unidad nueva (`UnidadesLista.ajustar`).
  Future<void> actualizarProducto({
    required int id,
    required String nombre,
    required String nombreNormalizado,
    required Categoria categoria,
    required Unidad unidadDefecto,
    required int presentacionMilesimas,
    Map<int, int>? preciosConvertidos,
  });

  /// RN-38: precios vigentes de [productoId] en todas las tiendas, también
  /// las inactivas (RN-72).
  Future<List<PrecioCatalogo>> preciosVigentesTodos(int productoId);

  Stream<List<Tienda>> observarTiendas();
  Future<Tienda?> tiendaPorNombreNormalizado(String nombreNormalizado);
  Future<int> contarTiendasActivas();
  Future<int> contarProductos();
  Future<int> crearTienda(
    String nombre,
    String nombreNormalizado,
    DateTime creadaEn,
  );
  Future<void> borrarTienda(int id);
  Future<void> renombrarTienda(int id, String nombre, String nombreNormalizado);
  Future<void> ponerTiendaActiva(int id, bool activa);

  /// RN-17: cuántos precios vigentes hay en total.
  Stream<int> observarCantidadPrecios();

  /// RN-94 y RN-95: precios vigentes de las tiendas activas y, para cada
  /// uno con historial, el anterior más reciente.
  Stream<PreciosPanel> observarPreciosPanel();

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
