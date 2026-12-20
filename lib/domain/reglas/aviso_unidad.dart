import '../valores/unidad.dart';

/// RN-25 y RN-42: aviso cuando un producto no tiene precio compatible con la
/// unidad de la lista, pero sí tiene precios en otra dimensión (RN-35).
/// Nunca se convierte entre dimensiones: solo se avisa.
abstract final class AvisoUnidad {
  /// "hay precios por unidad, pero en la lista está en litros", o null si
  /// hay algún precio compatible o si no hay ningún precio.
  static String? texto(Unidad unidadLista, Iterable<Unidad> unidadesConPrecio) {
    if (unidadesConPrecio.any((u) => u.dimension == unidadLista.dimension)) {
      return null;
    }
    final otras = unidadesConPrecio.toSet().toList()
      ..sort((a, b) => a.index.compareTo(b.index));
    if (otras.isEmpty) return null;
    return 'hay precios por ${_enumerar([for (final u in otras) u.etiqueta])}, '
        'pero en la lista está en ${unidadLista.plural}';
  }

  /// "Leche: hay precios por unidad, pero en la lista está en litros".
  static String? conNombre(
    String nombre,
    Unidad unidadLista,
    Iterable<Unidad> unidadesConPrecio,
  ) {
    final aviso = texto(unidadLista, unidadesConPrecio);
    return aviso == null ? null : '$nombre: $aviso';
  }

  static String _enumerar(List<String> partes) => partes.length == 1
      ? partes.single
      : '${partes.sublist(0, partes.length - 1).join(', ')} y ${partes.last}';
}
