import '../entidades/item_lista.dart';
import '../entidades/lista.dart';
import '../valores/categoria.dart';

/// Productos de una categoría, como se muestran en la lista (RN-28).
final class GrupoCategoria {
  const GrupoCategoria(this.categoria, this.items);

  final Categoria categoria;

  /// Pendientes y marcados juntos, por `orden` (RN-26).
  final List<ItemLista> items;
}

abstract final class OrdenLista {
  static int _porOrden(ItemLista a, ItemLista b) {
    final c = a.orden.compareTo(b.orden);
    return c != 0 ? c : a.id.compareTo(b.id);
  }

  /// RN-28: agrupa los productos por categoría en el orden fijo de
  /// `CATEGORIAS_VALIDAS`, cada grupo por su campo `orden`. Los marcados se
  /// quedan en su lugar (RN-26). Solo devuelve las categorías con productos.
  static List<GrupoCategoria> agrupar(List<ItemLista> items) {
    final grupos = <GrupoCategoria>[];
    for (final categoria in Categoria.values) {
      final deCategoria = items.where((i) => i.categoria == categoria).toList()
        ..sort(_porOrden);
      if (deCategoria.isNotEmpty) {
        grupos.add(GrupoCategoria(categoria, deCategoria));
      }
    }
    return grupos;
  }

  /// RN-16: todos los productos de una compra terminada, por categoría y
  /// luego por `orden`, para repetirla.
  static List<ItemLista> paraRepetir(List<ItemLista> items) =>
      _porCategoria(items);

  static List<ItemLista> _porCategoria(Iterable<ItemLista> items) =>
      items.toList()..sort((a, b) {
        final c = a.categoria.index.compareTo(b.categoria.index);
        return c != 0 ? c : _porOrden(a, b);
      });

  /// RN-28: orden para un producto nuevo, el último + 1.
  static int siguiente(List<ItemLista> items) =>
      items.fold(0, (max, i) => i.orden > max ? i.orden : max) + 1;

  /// Listas activas (la más antigua primero) y archivadas (la terminada más
  /// recientemente primero), para "Mis listas".
  static ({List<ListaConItems> activas, List<ListaConItems> archivadas})
  separarListas(List<ListaConItems> listas) {
    final activas = listas.where((l) => !l.lista.archivada).toList()
      ..sort((a, b) {
        final c = a.lista.creadaEn.compareTo(b.lista.creadaEn);
        return c != 0 ? c : a.lista.id.compareTo(b.lista.id);
      });
    final archivadas = listas.where((l) => l.lista.archivada).toList()
      ..sort((a, b) {
        final fa = a.lista.archivadaEn ?? a.lista.creadaEn;
        final fb = b.lista.archivadaEn ?? b.lista.creadaEn;
        final c = fb.compareTo(fa);
        return c != 0 ? c : b.lista.id.compareTo(a.lista.id);
      });
    return (activas: activas, archivadas: archivadas);
  }
}
