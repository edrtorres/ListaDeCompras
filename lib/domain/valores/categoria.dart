/// Categorías válidas, en el orden fijo en que se muestran (RN-23, RN-28).
///
/// No cambiar el orden: es el orden de la lista.
enum Categoria {
  frutasYVerduras('Frutas y verduras'),
  lacteosYHuevos('Lácteos y huevos'),
  carnes('Carnes'),
  granosYDespensa('Granos y despensa'),
  limpieza('Limpieza'),
  otros('Otros');

  const Categoria(this.etiqueta);

  final String etiqueta;
}
