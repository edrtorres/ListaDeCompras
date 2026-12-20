import '../entidades/producto.dart';
import '../valores/nombre.dart';

/// RN-20 y RN-29: búsqueda de productos del catálogo.
///
/// Compara sin mayúsculas, tildes ni espacios extra (RN-20). Primero van los
/// que empiezan con el texto y después los que lo contienen; dentro de cada
/// grupo, el orden en que llegan (alfabético en el catálogo).
abstract final class BusquedaCatalogo {
  static List<Producto> filtrar(List<Producto> productos, String texto) {
    final buscado = Nombre.normalizar(texto);
    if (buscado.isEmpty) return List.of(productos);
    final empiezan = <Producto>[];
    final contienen = <Producto>[];
    for (final producto in productos) {
      final nombre = Nombre.normalizar(producto.nombre);
      if (nombre.startsWith(buscado)) {
        empiezan.add(producto);
      } else if (nombre.contains(buscado)) {
        contienen.add(producto);
      }
    }
    return [...empiezan, ...contienen];
  }

  /// RN-20: ¿hay un producto con exactamente ese nombre normalizado?
  static bool existe(List<Producto> productos, String texto) {
    final buscado = Nombre.normalizar(texto);
    return buscado.isNotEmpty &&
        productos.any((p) => Nombre.normalizar(p.nombre) == buscado);
  }
}
