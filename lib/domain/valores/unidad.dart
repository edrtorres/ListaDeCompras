/// Dimensión física de una unidad: solo se comparan precios de la misma (RN-35, RN-36).
enum Dimension { peso, volumen, conteo }

/// Unidades válidas de una cantidad (RN-22).
enum Unidad {
  unidad('unidad', 'unidades', Dimension.conteo),
  lb('lb', 'lb', Dimension.peso),
  kg('kg', 'kg', Dimension.peso),
  litro('litro', 'litros', Dimension.volumen),
  galon('galón', 'galones', Dimension.volumen),
  paquete('paquete', 'paquetes', Dimension.conteo);

  const Unidad(this.etiqueta, this.plural, this.dimension);

  /// Texto que ve el usuario.
  final String etiqueta;
  final String plural;
  final Dimension dimension;
}
