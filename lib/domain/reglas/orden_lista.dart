import '../entidades/item_lista.dart';
import '../entidades/lista.dart';
import '../valores/categoria.dart';

/// Productos de una categoría, como se muestran en la lista (RN-28).
final class GrupoCategoria {
  const GrupoCategoria(this.categoria, this.pendientes, this.marcados);

  final Categoria categoria;
  final List<ItemLista> pendientes;
  final List<ItemLista> marcados;
}

abstract final class OrdenLista {
  /// RN-28 y RN-26: agrupa por categoría en el orden fijo de
  /// `CATEGORIAS_VALIDAS`; dentro de cada una, primero los pendientes y
  /// después los marcados, y cada grupo por su campo `orden`.
  /// Solo devuelve las categorías que tienen productos.
  static List<GrupoCategoria> agrupar(List<ItemLista> items) {
    int porOrden(ItemLista a, ItemLista b) {
      final c = a.orden.compareTo(b.orden);
      return c != 0 ? c : a.id.compareTo(b.id);
    }

    final grupos = <GrupoCategoria>[];
    for (final categoria in Categoria.values) {
      final deCategoria = items.where((i) => i.categoria == categoria);
      if (deCategoria.isEmpty) continue;
      grupos.add(
        GrupoCategoria(
          categoria,
          deCategoria.where((i) => !i.marcado).toList()..sort(porOrden),
          deCategoria.where((i) => i.marcado).toList()..sort(porOrden),
        ),
      );
    }
    return grupos;
  }

  /// RN-28: orden para un producto nuevo, el último + 1.
  static int siguiente(List<ItemLista> items) =>
      items.fold(0, (max, i) => i.orden > max ? i.orden : max) + 1;

  /// RN-28: el usuario arrastró un producto de [desde] a [hasta] dentro de
  /// [grupo] (ya ordenado). Reparte entre esos productos los mismos valores
  /// de `orden` que tenían, así no cambia el lugar de ningún otro producto.
  /// Devuelve id → orden nuevo, solo de los que cambian.
  static Map<int, int> reordenar(List<ItemLista> grupo, int desde, int hasta) {
    if (desde == hasta) return const {};
    final valores = grupo.map((i) => i.orden).toList()..sort();
    final movidos = [...grupo];
    movidos.insert(hasta, movidos.removeAt(desde));
    final cambios = <int, int>{};
    for (var i = 0; i < movidos.length; i++) {
      if (movidos[i].orden != valores[i]) cambios[movidos[i].id] = valores[i];
    }
    return cambios;
  }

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
