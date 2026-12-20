import '../entidades/lista_compartida.dart';

/// Envío y recepción de listas como archivo (RN-61, RN-65).
abstract interface class RepositorioArchivos {
  /// Avisa cuando llega un archivo con la app ya abierta (por ejemplo, al
  /// tocarlo en WhatsApp). Se lee con [leerPendiente].
  Stream<void> get archivosDisponibles;

  /// Bytes del archivo con que se abrió la app, o null si no hay. Lee como
  /// máximo `MAX_TAMANO_ARCHIVO` + 1 bytes, para que RN-64 lo rechace.
  Future<List<int>?> leerPendiente();

  /// Abre el selector de archivos de Android. Null si el usuario cancela.
  Future<List<int>?> elegirArchivo();

  /// Abre el menú Compartir de Android con el archivo (RN-61).
  Future<void> compartir(ArchivoGenerado archivo);
}
