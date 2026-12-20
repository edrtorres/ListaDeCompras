import '../comun/resultado.dart';
import '../constantes/valores_configurables.dart';

/// Nombres de listas y productos (RN-10, RN-20).
abstract final class Nombre {
  /// Forma de comparar nombres de RN-20: sin mayúsculas, sin tildes y sin
  /// espacios extra. "Plátano" y "platano " dan lo mismo. La ñ se conserva:
  /// "año" y "ano" son nombres distintos.
  static String normalizar(String texto) {
    final buffer = StringBuffer();
    // La ñ escrita como n + tilde combinable se une antes de quitar marcas.
    final base = texto.toLowerCase().replaceAll('n\u0303', 'ñ');
    for (final runa in base.runes) {
      if (runa >= 0x0300 && runa <= 0x036F) continue; // marcas combinables
      final letra = String.fromCharCode(runa);
      buffer.write(_sinTilde[letra] ?? letra);
    }
    return buffer.toString().trim().replaceAll(RegExp(r'\s+'), ' ');
  }

  /// RN-10: nombre de lista sin espacios al inicio ni al final, entre
  /// `LARGO_MIN_NOMBRE` y `LARGO_NOMBRE_LISTA` caracteres.
  static Resultado<String> validarLista(String texto) => _validar(
    texto,
    maximo: ValoresConfigurables.largoNombreLista,
    vacio: 'Escribe un nombre para la lista',
    largo:
        'El nombre puede tener hasta '
        '${ValoresConfigurables.largoNombreLista} caracteres',
  );

  /// RN-20: nombre de producto entre `LARGO_MIN_NOMBRE` y
  /// `LARGO_NOMBRE_PRODUCTO` caracteres.
  static Resultado<String> validarProducto(String texto) => _validar(
    texto,
    maximo: ValoresConfigurables.largoNombreProducto,
    vacio: 'Escribe el nombre del producto',
    largo:
        'El nombre puede tener hasta '
        '${ValoresConfigurables.largoNombreProducto} caracteres',
  );

  /// RN-30: nombre de tienda entre [largoMinNombre] y [largoNombreTienda].
  static Resultado<String> validarTienda(String texto) => _validar(
    texto,
    maximo: ValoresConfigurables.largoNombreTienda,
    vacio: 'Escribe el nombre de la tienda',
    largo:
        'El nombre puede tener hasta '
        '${ValoresConfigurables.largoNombreTienda} caracteres',
  );

  static Resultado<String> _validar(
    String texto, {
    required int maximo,
    required String vacio,
    required String largo,
  }) {
    final limpio = texto.trim();
    final caracteres = limpio.runes.length;
    if (caracteres < ValoresConfigurables.largoMinNombre) return Fallo(vacio);
    if (caracteres > maximo) return Fallo(largo);
    return Exito(limpio);
  }

  static const _sinTilde = {
    'á': 'a', 'à': 'a', 'ä': 'a', 'â': 'a', //
    'é': 'e', 'è': 'e', 'ë': 'e', 'ê': 'e', //
    'í': 'i', 'ì': 'i', 'ï': 'i', 'î': 'i', //
    'ó': 'o', 'ò': 'o', 'ö': 'o', 'ô': 'o', //
    'ú': 'u', 'ù': 'u', 'ü': 'u', 'û': 'u', //
  };
}
