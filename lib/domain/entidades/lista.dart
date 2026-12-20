import 'item_lista.dart';
import '../valores/dinero.dart';

/// Una lista de compras (RN-10 a RN-15).
final class Lista {
  const Lista({
    required this.id,
    required this.nombre,
    required this.archivada,
    required this.creadaEn,
    this.archivadaEn,
    this.presupuesto,
  });

  final int id;
  final String nombre;
  final bool archivada;
  final DateTime creadaEn;
  final DateTime? archivadaEn;
  final Dinero? presupuesto;
}

/// Una lista con todos sus productos.
final class ListaConItems {
  const ListaConItems(this.lista, this.items);

  final Lista lista;
  final List<ItemLista> items;
}
