import '../textos/textos.dart';

/// Categorías válidas, en el orden fijo en que se muestran (RN-23, RN-28).
///
/// No cambiar el orden: es el orden de la lista.
enum Categoria {
  frutasYVerduras,
  lacteosYHuevos,
  carnes,
  granosYDespensa,
  limpieza,
  otros;

  /// Texto que ve el usuario, en el idioma de la app (RN-56).
  String get etiqueta => Textos.actual.categoria(this);
}
