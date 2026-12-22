/// Apariencia de la app (RN-57): sigue el modo del teléfono, o siempre clara
/// u oscura.
enum Apariencia {
  automatico('automatico'),
  claro('claro'),
  oscuro('oscuro');

  const Apariencia(this.codigo);

  /// Cómo se guarda en Ajustes.
  final String codigo;

  /// La apariencia guardada con [codigo]; si no hay una válida, la del
  /// teléfono (RN-57).
  static Apariencia desdeCodigo(String? codigo) {
    for (final apariencia in values) {
      if (apariencia.codigo == codigo) return apariencia;
    }
    return automatico;
  }
}
