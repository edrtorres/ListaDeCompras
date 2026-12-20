import '../valores/categoria.dart';
import '../valores/unidad.dart';

/// Producto dentro de un archivo compartido (RN-60).
final class ProductoCompartido {
  const ProductoCompartido({
    required this.nombre,
    required this.cantidadMilesimas,
    required this.unidad,
    required this.categoria,
  });

  final String nombre;
  final int cantidadMilesimas;
  final Unidad unidad;
  final Categoria categoria;
}

/// Lista leída de un archivo compartido (RN-60, RN-64).
final class ListaCompartida {
  const ListaCompartida({required this.nombre, required this.productos});

  final String nombre;
  final List<ProductoCompartido> productos;
}

/// Archivo listo para enviar con el menú Compartir de Android (RN-61).
final class ArchivoGenerado {
  const ArchivoGenerado({
    required this.nombreArchivo,
    required this.bytes,
    required this.texto,
  });

  /// `<nombre de la lista>.json`.
  final String nombreArchivo;
  final List<int> bytes;

  /// Texto que acompaña al archivo.
  final String texto;
}
