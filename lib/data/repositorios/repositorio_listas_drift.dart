import 'package:drift/drift.dart';

import '../../domain/entidades/item_lista.dart';
import '../../domain/entidades/lista.dart';
import '../../domain/entidades/producto.dart';
import '../../domain/repositorios/repositorio_listas.dart';
import '../../domain/valores/cantidad.dart';
import '../../domain/valores/categoria.dart';
import '../../domain/valores/dinero.dart';
import '../../domain/valores/unidad.dart';
import '../base_datos/base_datos.dart';

/// [RepositorioListas] sobre la base de datos SQLite del teléfono (RN-01).
final class RepositorioListasDrift implements RepositorioListas {
  RepositorioListasDrift(this._bd);

  final BaseDatos _bd;

  @override
  Future<T> transaccion<T>(Future<T> Function() accion) =>
      _bd.transaction(accion);

  // ───────────────────────────── Listas ─────────────────────────────

  @override
  Stream<List<ListaConItems>> observarListas() {
    final consulta =
        _bd.select(_bd.listas).join([
          leftOuterJoin(
            _bd.itemsLista,
            _bd.itemsLista.listaId.equalsExp(_bd.listas.id),
          ),
        ])..orderBy([
          OrderingTerm.asc(_bd.listas.creadaEn),
          OrderingTerm.asc(_bd.listas.id),
        ]);
    return consulta.watch().map((filas) {
      final porLista = <int, (Lista, List<ItemLista>)>{};
      for (final fila in filas) {
        final lista = fila.readTable(_bd.listas);
        final entrada = porLista.putIfAbsent(
          lista.id,
          () => (_aLista(lista), <ItemLista>[]),
        );
        final item = fila.readTableOrNull(_bd.itemsLista);
        if (item != null) entrada.$2.add(_aItem(item));
      }
      return [for (final (l, i) in porLista.values) ListaConItems(l, i)];
    });
  }

  @override
  Stream<ListaConItems?> observarLista(int id) {
    // Con el join, Drift vuelve a emitir si cambia la lista o sus productos.
    final consulta = _bd.select(_bd.listas).join([
      leftOuterJoin(
        _bd.itemsLista,
        _bd.itemsLista.listaId.equalsExp(_bd.listas.id),
      ),
    ])..where(_bd.listas.id.equals(id));
    return consulta.watch().map((filas) {
      if (filas.isEmpty) return null;
      return ListaConItems(_aLista(filas.first.readTable(_bd.listas)), [
        for (final fila in filas)
          if (fila.readTableOrNull(_bd.itemsLista) case final item?)
            _aItem(item),
      ]);
    });
  }

  @override
  Future<Lista?> lista(int id) async {
    final fila = await (_bd.select(
      _bd.listas,
    )..where((l) => l.id.equals(id))).getSingleOrNull();
    return fila == null ? null : _aLista(fila);
  }

  @override
  Future<int> contarListasActivas() async {
    final cuenta = _bd.listas.id.count();
    final fila =
        await (_bd.selectOnly(_bd.listas)
              ..addColumns([cuenta])
              ..where(_bd.listas.archivada.equals(false)))
            .getSingle();
    return fila.read(cuenta) ?? 0;
  }

  @override
  Future<int> crearLista(String nombre, DateTime creadaEn) => _bd
      .into(_bd.listas)
      .insert(ListasCompanion.insert(nombre: nombre, creadaEn: creadaEn));

  @override
  Future<void> renombrarLista(int id, String nombre) =>
      (_bd.update(_bd.listas)..where((l) => l.id.equals(id))).write(
        ListasCompanion(nombre: Value(nombre)),
      );

  @override
  Future<void> archivarLista(int id, DateTime archivadaEn) =>
      (_bd.update(_bd.listas)..where((l) => l.id.equals(id))).write(
        ListasCompanion(
          archivada: const Value(true),
          archivadaEn: Value(archivadaEn),
        ),
      );

  @override
  Future<void> borrarLista(int id) =>
      (_bd.delete(_bd.listas)..where((l) => l.id.equals(id))).go();

  // ──────────────────────── Productos de una lista ────────────────────────

  @override
  Future<List<ItemLista>> itemsDeLista(int listaId) async {
    final filas = await (_bd.select(
      _bd.itemsLista,
    )..where((i) => i.listaId.equals(listaId))).get();
    return filas.map(_aItem).toList();
  }

  @override
  Future<ItemLista?> item(int id) async {
    final fila = await (_bd.select(
      _bd.itemsLista,
    )..where((i) => i.id.equals(id))).getSingleOrNull();
    return fila == null ? null : _aItem(fila);
  }

  @override
  Future<int> insertarItem(NuevoItem item) => _bd
      .into(_bd.itemsLista)
      .insert(
        ItemsListaCompanion.insert(
          listaId: item.listaId,
          productoId: Value(item.productoId),
          nombreProducto: item.nombre,
          cantidadMilesimas: item.cantidad.milesimas,
          unidad: item.unidad,
          categoria: item.categoria,
          orden: item.orden,
          agregadoEn: item.agregadoEn,
          precioEstimadoCentavos: Value(item.precioEstimado?.centavos),
          origenPrecio: Value(item.origenPrecio),
        ),
      );

  @override
  Future<void> actualizarItem(int id, CambiosItem c) =>
      (_bd.update(_bd.itemsLista)..where((i) => i.id.equals(id))).write(
        ItemsListaCompanion(
          cantidadMilesimas: c.cantidad == null
              ? const Value.absent()
              : Value(c.cantidad!.milesimas),
          unidad: Value.absentIfNull(c.unidad),
          categoria: Value.absentIfNull(c.categoria),
          marcado: Value.absentIfNull(c.marcado),
          precioEstimadoCentavos: c.cambiarPrecio
              ? Value(c.precioEstimado?.centavos)
              : const Value.absent(),
          origenPrecio: c.cambiarPrecio
              ? Value(c.origenPrecio)
              : const Value.absent(),
        ),
      );

  @override
  Future<void> cambiarOrdenes(Map<int, int> ordenPorItem) =>
      _bd.transaction(() async {
        for (final MapEntry(key: id, value: orden) in ordenPorItem.entries) {
          await (_bd.update(_bd.itemsLista)..where((i) => i.id.equals(id)))
              .write(ItemsListaCompanion(orden: Value(orden)));
        }
      });

  @override
  Future<void> borrarItem(int id) =>
      (_bd.delete(_bd.itemsLista)..where((i) => i.id.equals(id))).go();

  // ───────────────────────────── Catálogo ─────────────────────────────

  @override
  Future<Producto?> productoPorNombreNormalizado(String normalizado) async {
    final fila = await (_bd.select(
      _bd.productos,
    )..where((p) => p.nombreNormalizado.equals(normalizado))).getSingleOrNull();
    return fila == null ? null : _aProducto(fila);
  }

  @override
  Future<int> crearProducto({
    required String nombre,
    required String nombreNormalizado,
    required Categoria categoria,
    required Unidad unidadDefecto,
    required DateTime creadoEn,
  }) => _bd
      .into(_bd.productos)
      .insert(
        ProductosCompanion.insert(
          nombre: nombre,
          nombreNormalizado: nombreNormalizado,
          categoria: categoria,
          unidadDefecto: unidadDefecto,
          creadoEn: creadoEn,
        ),
      );

  @override
  Future<Unidad?> ultimaUnidadUsada(int productoId) async {
    final fila =
        await (_bd.select(_bd.itemsLista)
              ..where((i) => i.productoId.equals(productoId))
              ..orderBy([
                (i) => OrderingTerm.desc(i.agregadoEn),
                (i) => OrderingTerm.desc(i.id),
              ])
              ..limit(1))
            .getSingleOrNull();
    return fila?.unidad;
  }

  @override
  Future<List<PrecioCatalogo>> preciosDe(int productoId) async {
    final filas =
        await (_bd.select(_bd.precios).join([
              innerJoin(
                _bd.tiendas,
                _bd.tiendas.id.equalsExp(_bd.precios.tiendaId),
              ),
            ])..where(
              _bd.precios.productoId.equals(productoId) &
                  _bd.tiendas.activa.equals(true),
            ))
            .get();
    return [
      for (final fila in filas)
        PrecioCatalogo(
          montoCentavos: fila.readTable(_bd.precios).montoCentavos,
          cantidadMilesimas: fila.readTable(_bd.precios).cantidadMilesimas,
          unidad: fila.readTable(_bd.precios).unidad,
          fecha: fila.readTable(_bd.precios).fecha,
        ),
    ];
  }

  @override
  Future<List<UsoProducto>> usosDesde(DateTime desde) async {
    final productoId = _bd.itemsLista.productoId;
    final veces = _bd.itemsLista.id.count();
    final ultima = _bd.itemsLista.agregadoEn.max();
    final filas =
        await (_bd.selectOnly(_bd.itemsLista)
              ..addColumns([productoId, veces, ultima])
              ..where(
                _bd.itemsLista.agregadoEn.isBiggerOrEqualValue(desde) &
                    productoId.isNotNull(),
              )
              ..groupBy([productoId]))
            .get();
    final ids = [for (final f in filas) f.read(productoId)!];
    final productos = {
      for (final p in await (_bd.select(
        _bd.productos,
      )..where((p) => p.id.isIn(ids))).get())
        p.id: _aProducto(p),
    };
    return [
      for (final f in filas)
        if (productos[f.read(productoId)] case final producto?)
          UsoProducto(
            producto: producto,
            veces: f.read(veces) ?? 0,
            ultimaVez: f.read(ultima) ?? desde,
          ),
    ];
  }

  // ───────────────────────────── Conversión ─────────────────────────────

  static Lista _aLista(ListaFila f) => Lista(
    id: f.id,
    nombre: f.nombre,
    archivada: f.archivada,
    creadaEn: f.creadaEn,
    archivadaEn: f.archivadaEn,
  );

  static ItemLista _aItem(ItemListaFila f) => ItemLista(
    id: f.id,
    listaId: f.listaId,
    productoId: f.productoId,
    nombre: f.nombreProducto,
    cantidad: Cantidad(f.cantidadMilesimas),
    unidad: f.unidad,
    categoria: f.categoria,
    orden: f.orden,
    marcado: f.marcado,
    agregadoEn: f.agregadoEn,
    precioEstimado: f.precioEstimadoCentavos == null
        ? null
        : Dinero(f.precioEstimadoCentavos!),
    origenPrecio: f.origenPrecio,
    precioPagado: f.precioPagadoCentavos == null
        ? null
        : Dinero(f.precioPagadoCentavos!),
  );

  static Producto _aProducto(ProductoFila f) => Producto(
    id: f.id,
    nombre: f.nombre,
    categoria: f.categoria,
    unidadDefecto: f.unidadDefecto,
  );
}
