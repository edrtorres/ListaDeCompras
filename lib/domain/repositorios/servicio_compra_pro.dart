/// RN-73 y RN-74: la compra permanente «Pro» en la tienda de apps.
///
/// El dominio solo conoce esta interfaz; la implementación con Google Play
/// Billing vive en `data/facturacion`. Así las pantallas no dependen de la
/// librería de pagos (inversión de dependencias).
abstract interface class ServicioCompraPro {
  /// Hay una consulta o una compra en curso.
  bool get cargando;

  /// Mensaje para mostrar si algo falló, o null.
  String? get error;

  /// Precio de Pro con el formato de la tienda, o null si todavía no se
  /// conoce o no está disponible.
  String? get precio;

  /// Avisa cada vez que cambia [cargando], [error] o [precio].
  Stream<void> get cambios;

  /// Consulta el producto y verifica las compras. Solo la primera llamada
  /// hace algo.
  Future<void> iniciar();

  Future<void> comprar();

  Future<void> restaurar();
}
