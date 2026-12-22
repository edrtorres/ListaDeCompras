/// Idioma de la app (RN-56): español o inglés.
enum Idioma {
  espanol('es', 'Español'),
  ingles('en', 'English');

  const Idioma(this.codigo, this.nombre);

  /// Código de idioma (ISO 639-1).
  final String codigo;

  /// Nombre del idioma en su propio idioma, como se muestra en Ajustes.
  final String nombre;

  /// RN-56: si el usuario no eligió, se usa el del teléfono: español si el
  /// teléfono está en español; inglés en cualquier otro caso.
  static Idioma delTelefono(String codigo) =>
      codigo.toLowerCase() == espanol.codigo ? espanol : ingles;

  /// El idioma guardado con [codigo], o null si no hay uno válido.
  static Idioma? desdeCodigo(String? codigo) {
    for (final idioma in values) {
      if (idioma.codigo == codigo) return idioma;
    }
    return null;
  }
}
