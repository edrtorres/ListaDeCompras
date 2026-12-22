import 'package:drift/drift.dart';

import '../../domain/entidades/item_lista.dart';
import '../../domain/entidades/lista.dart';
import '../../domain/entidades/producto.dart';
import '../../domain/reglas/calculo_precios.dart';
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
  Stream<List<ListaConItems>> observarListas() =>
      _senalCambiosListas().watch().asyncMap((_) => _leerListas());

  Future<List<ListaConItems>> _leerListas() async {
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
    final filas = await consulta.get();
    final porLista = <int, (Lista, List<ItemListaFila>)>{};
    for (final fila in filas) {
      final lista = fila.readTable(_bd.listas);
      final entrada = porLista.putIfAbsent(
        lista.id,
        () => (_aLista(lista), <ItemListaFila>[]),
      );
      final item = fila.readTableOrNull(_bd.itemsLista);
      if (item != null) entrada.$2.add(item);
    }
    return [
      for (final (lista, filasItems) in porLista.values)
        ListaConItems(lista, await _itemsConCostoEstimado(filasItems)),
    ];
  }

  @override
  Stream<ListaConItems?> observarLista(int id) =>
      _senalCambiosListas().watch().asyncMap((_) => _leerLista(id));

  Future<ListaConItems?> _leerLista(int id) async {
    final consulta = _bd.select(_bd.listas).join([
      leftOuterJoin(
        _bd.itemsLista,
        _bd.itemsLista.listaId.equalsExp(_bd.listas.id),
      ),
    ])..where(_bd.listas.id.equals(id));
    final filas = await consulta.get();
    if (filas.isEmpty) return null;
    final items = [
      for (final fila in filas) ?fila.readTableOrNull(_bd.itemsLista),
    ];
    return ListaConItems(
      _aLista(filas.first.readTable(_bd.listas)),
      await _itemsConCostoEstimado(items),
    );
  }

  Selectable<QueryRow> _senalCambiosListas() => _bd.customSelect(
    'SELECT 1',
    readsFrom: {_bd.listas, _bd.itemsLista, _bd.precios, _bd.tiendas},
  );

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
  Future<int> contarProductos() async {
    final cuenta = _bd.productos.id.count();
    final fila = await (_bd.selectOnly(
      _bd.productos,
    )..addColumns([cuenta])).getSingle();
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
  Future<void> actualizarPresupuesto(int id, Dinero? presupuesto) =>
      (_bd.update(_bd.listas)..where((l) => l.id.equals(id))).write(
        ListasCompanion(presupuestoCentavos: Value(presupuesto?.centavos)),
      );

  @override
  Future<List<Lista>> listasActivas() async {
    final filas =
        await (_bd.select(_bd.listas)
              ..where((l) => l.archivada.equals(false))
              ..orderBy([
                (l) => OrderingTerm.asc(l.creadaEn),
                (l) => OrderingTerm.asc(l.id),
              ]))
            .get();
    return filas.map(_aLista).toList();
  }

  @override
  Future<List<String>> nombresDeListas() async {
    final filas = await _bd.select(_bd.listas).get();
    return [for (final f in filas) f.nombre];
  }

  @override
  Future<void> borrarLista(int id) =>
      (_bd.delete(_bd.listas)..where((l) => l.id.equals(id))).go();

  @override
  Future<void> guardarResumenCompra({
    required String nombreLista,
    required Dinero gastado,
    required Dinero? presupuesto,
    required DateTime fecha,
  }) => _bd
      .into(_bd.resumenesCompra)
      .insert(
        ResumenesCompraCompanion.insert(
          nombreLista: nombreLista,
          gastadoCentavos: gastado.centavos,
          presupuestoCentavos: Value(presupuesto?.centavos),
          fecha: fecha,
        ),
      );

  // ──────────────────────── Productos de una lista ────────────────────────

  @override
  Future<List<ItemLista>> itemsDeLista(int listaId) async {
    final filas = await (_bd.select(
      _bd.itemsLista,
    )..where((i) => i.listaId.equals(listaId))).get();
    return _itemsConCostoEstimado(filas);
  }

  @override
  Future<ItemLista?> item(int id) async {
    final fila = await (_bd.select(
      _bd.itemsLista,
    )..where((i) => i.id.equals(id))).getSingleOrNull();
    return fila == null ? null : (await _itemsConCostoEstimado([fila])).single;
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
        ),
      );

  @override
  Future<void> borrarItem(int id) =>
      (_bd.delete(_bd.itemsLista)..where((i) => i.id.equals(id))).go();

  // ───────────────────────────── Catálogo ─────────────────────────────

  @override
  Future<Producto?> producto(int id) async {
    final fila = await (_bd.select(
      _bd.productos,
    )..where((p) => p.id.equals(id))).getSingleOrNull();
    return fila == null ? null : _aProducto(fila);
  }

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
  Future<List<PrecioCatalogo>> preciosActivosDe(int productoId) async =>
      (await _preciosActivos({productoId}))[productoId] ?? const [];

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
    presupuesto: f.presupuestoCentavos == null
        ? null
        : Dinero(f.presupuestoCentavos!),
  );

  static ItemLista _aItem(
    ItemListaFila f, {
    required PrecioCatalogo? precio,
    Unidad? unidadProducto,
  }) => ItemLista(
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
    costoEstimado: precio == null
        ? null
        : CalculoPrecios.costoCatalogo(
            precio,
            f.unidad,
            Cantidad(f.cantidadMilesimas),
          ),
    tiendaEstimado: precio?.tiendaNombre,
    unidadProducto: unidadProducto,
  );

  Future<List<ItemLista>> _itemsConCostoEstimado(
    List<ItemListaFila> filas,
  ) async {
    final ids = filas.map((fila) => fila.productoId).whereType<int>().toSet();
    final precios = await _preciosActivos(ids);
    // RN-22: la unidad de la presentación de cada producto.
    final unidades = {
      for (final p in await (_bd.select(
        _bd.productos,
      )..where((p) => p.id.isIn(ids))).get())
        p.id: p.unidadDefecto,
    };
    return [
      for (final fila in filas)
        _aItem(
          fila,
          unidadProducto: unidades[fila.productoId],
          precio: fila.productoId == null
              ? null
              : CalculoPrecios.masBaratoCompatible(
                  precios[fila.productoId] ?? const [],
                  fila.unidad,
                ),
        ),
    ];
  }

  /// RN-25: precios vigentes de [productoIds] en tiendas activas, con el
  /// nombre de su tienda.
  Future<Map<int, List<PrecioCatalogo>>> _preciosActivos(
    Set<int> productoIds,
  ) async {
    final precios = <int, List<PrecioCatalogo>>{};
    if (productoIds.isNotEmpty) {
      final resultados =
          await (_bd.select(_bd.precios).join([
                innerJoin(
                  _bd.tiendas,
                  _bd.tiendas.id.equalsExp(_bd.precios.tiendaId),
                ),
              ])..where(
                _bd.precios.productoId.isIn(productoIds) &
                    _bd.tiendas.activa.equals(true),
              ))
              .get();
      for (final fila in resultados) {
        final precio = fila.readTable(_bd.precios);
        final tienda = fila.readTable(_bd.tiendas);
        precios
            .putIfAbsent(precio.productoId, () => [])
            .add(
              PrecioCatalogo(
                montoCentavos: precio.montoCentavos,
                cantidadMilesimas: precio.cantidadMilesimas,
                unidad: precio.unidad,
                fecha: precio.fecha,
                tiendaId: tienda.id,
                tiendaNombre: tienda.nombre,
              ),
            );
      }
    }
    return precios;
  }

  static Producto _aProducto(ProductoFila f) => Producto(
    id: f.id,
    nombre: f.nombre,
    categoria: f.categoria,
    unidadDefecto: f.unidadDefecto,
    presentacionMilesimas: f.presentacionMilesimas,
  );
}
