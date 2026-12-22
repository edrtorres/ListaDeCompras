import 'package:drift/drift.dart';

import '../../domain/entidades/panel.dart';
import '../../domain/entidades/producto.dart';
import '../../domain/entidades/tienda.dart';
import '../../domain/repositorios/repositorio_catalogo.dart';
import '../../domain/valores/categoria.dart';
import '../../domain/valores/unidad.dart';
import '../base_datos/base_datos.dart';
import '../base_datos/presentacion.dart';

/// Implementación Drift del catálogo local (RN-01, RN-30 a RN-37).
final class RepositorioCatalogoDrift implements RepositorioCatalogo {
  RepositorioCatalogoDrift(this._bd);

  final BaseDatos _bd;

  @override
  Future<T> transaccion<T>(Future<T> Function() accion) =>
      _bd.transaction(accion);

  @override
  Stream<List<Producto>> observarProductos() {
    final consulta = _bd.select(_bd.productos)
      ..orderBy([(p) => OrderingTerm.asc(p.nombre)]);
    return consulta.watch().map((filas) => filas.map(_aProducto).toList());
  }

  @override
  Future<Producto?> producto(int id) async {
    final fila = await (_bd.select(
      _bd.productos,
    )..where((p) => p.id.equals(id))).getSingleOrNull();
    return fila == null ? null : _aProducto(fila);
  }

  @override
  Future<Producto?> productoPorNombreNormalizado(
    String nombreNormalizado,
  ) async {
    final fila =
        await (_bd.select(_bd.productos)
              ..where((p) => p.nombreNormalizado.equals(nombreNormalizado)))
            .getSingleOrNull();
    return fila == null ? null : _aProducto(fila);
  }

  @override
  Future<int> crearProducto({
    required String nombre,
    required String nombreNormalizado,
    required Categoria categoria,
    required Unidad unidadDefecto,
    required int presentacionMilesimas,
    required DateTime creadoEn,
  }) => _bd
      .into(_bd.productos)
      .insert(
        ProductosCompanion.insert(
          nombre: nombre,
          nombreNormalizado: nombreNormalizado,
          categoria: categoria,
          unidadDefecto: unidadDefecto,
          presentacionMilesimas: Value(presentacionMilesimas),
          creadoEn: creadoEn,
        ),
      );

  @override
  Future<void> actualizarProducto({
    required int id,
    required String nombre,
    required String nombreNormalizado,
    required Categoria categoria,
    required Unidad unidadDefecto,
    required int presentacionMilesimas,
    Map<int, int>? preciosConvertidos,
  }) => _bd.transaction(() async {
    await (_bd.update(_bd.productos)..where((p) => p.id.equals(id))).write(
      ProductosCompanion(
        nombre: Value(nombre),
        nombreNormalizado: Value(nombreNormalizado),
        categoria: Value(categoria),
        unidadDefecto: Value(unidadDefecto),
        presentacionMilesimas: Value(presentacionMilesimas),
      ),
    );
    if (preciosConvertidos != null) {
      await aplicarPresentacion(
        _bd,
        productoId: id,
        unidad: unidadDefecto,
        presentacionMilesimas: presentacionMilesimas,
        preciosConvertidos: preciosConvertidos,
      );
    }
    // RN-38: solo las listas activas; las archivadas conservan su copia.
    final activas = _bd.selectOnly(_bd.listas)
      ..addColumns([_bd.listas.id])
      ..where(_bd.listas.archivada.equals(false));
    await (_bd.update(
          _bd.itemsLista,
        )..where((i) => i.productoId.equals(id) & i.listaId.isInQuery(activas)))
        .write(
          ItemsListaCompanion(
            nombreProducto: Value(nombre),
            categoria: Value(categoria),
          ),
        );
  });

  @override
  Stream<List<Tienda>> observarTiendas() {
    final consulta = _bd.select(_bd.tiendas)
      ..orderBy([
        (t) => OrderingTerm.asc(t.nombre),
        (t) => OrderingTerm.asc(t.id),
      ]);
    return consulta.watch().map(
      (filas) => [
        for (final fila in filas)
          Tienda(id: fila.id, nombre: fila.nombre, activa: fila.activa),
      ],
    );
  }

  @override
  Future<Tienda?> tiendaPorNombreNormalizado(String nombreNormalizado) async {
    final fila =
        await (_bd.select(_bd.tiendas)
              ..where((t) => t.nombreNormalizado.equals(nombreNormalizado)))
            .getSingleOrNull();
    return fila == null
        ? null
        : Tienda(id: fila.id, nombre: fila.nombre, activa: fila.activa);
  }

  @override
  Future<int> contarTiendasActivas() async {
    final cuenta = _bd.tiendas.id.count();
    final fila =
        await (_bd.selectOnly(_bd.tiendas)
              ..addColumns([cuenta])
              ..where(_bd.tiendas.activa.equals(true)))
            .getSingle();
    return fila.read(cuenta) ?? 0;
  }

  @override
  Stream<int> observarCantidadPrecios() {
    final cuenta = _bd.precios.id.count();
    return (_bd.selectOnly(_bd.precios)..addColumns([cuenta]))
        .watchSingle()
        .map((fila) => fila.read(cuenta) ?? 0);
  }

  @override
  Stream<PreciosPanel> observarPreciosPanel() => _bd
      .customSelect(
        'SELECT 1',
        readsFrom: {
          _bd.precios,
          _bd.historialPrecios,
          _bd.tiendas,
          _bd.productos,
        },
      )
      .watch()
      .asyncMap((_) => _leerPreciosPanel());

  Future<PreciosPanel> _leerPreciosPanel() async {
    final filas = await (_bd.select(_bd.precios).join([
      innerJoin(_bd.tiendas, _bd.tiendas.id.equalsExp(_bd.precios.tiendaId)),
      innerJoin(
        _bd.productos,
        _bd.productos.id.equalsExp(_bd.precios.productoId),
      ),
    ])..where(_bd.tiendas.activa.equals(true))).get();
    // El anterior de cada producto y tienda: el registro más reciente del
    // historial (RN-31).
    final anteriores = <(int, int), HistorialPrecioFila>{};
    for (final h in await _bd.select(_bd.historialPrecios).get()) {
      final clave = (h.productoId, h.tiendaId);
      final previo = anteriores[clave];
      if (previo == null || h.fecha.isAfter(previo.fecha)) {
        anteriores[clave] = h;
      }
    }
    final vigentes = <PrecioDeProducto>[];
    final conAnterior = <PrecioConAnterior>[];
    for (final fila in filas) {
      final precio = fila.readTable(_bd.precios);
      final tienda = fila.readTable(_bd.tiendas);
      final producto = fila.readTable(_bd.productos);
      final actual = PrecioCatalogo(
        montoCentavos: precio.montoCentavos,
        cantidadMilesimas: precio.cantidadMilesimas,
        unidad: precio.unidad,
        fecha: precio.fecha,
        tiendaId: tienda.id,
        tiendaNombre: tienda.nombre,
      );
      vigentes.add(
        PrecioDeProducto(
          productoId: producto.id,
          productoNombre: producto.nombre,
          precio: actual,
        ),
      );
      final anterior = anteriores[(producto.id, tienda.id)];
      if (anterior != null) {
        conAnterior.add(
          PrecioConAnterior(
            productoNombre: producto.nombre,
            actual: actual,
            anterior: PrecioCatalogo(
              montoCentavos: anterior.montoCentavos,
              cantidadMilesimas: anterior.cantidadMilesimas,
              unidad: anterior.unidad,
              fecha: anterior.fecha,
              tiendaId: tienda.id,
              tiendaNombre: tienda.nombre,
            ),
          ),
        );
      }
    }
    return PreciosPanel(vigentes: vigentes, conAnterior: conAnterior);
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
  Future<int> crearTienda(
    String nombre,
    String nombreNormalizado,
    DateTime creadaEn,
  ) => _bd
      .into(_bd.tiendas)
      .insert(
        TiendasCompanion.insert(
          nombre: nombre,
          nombreNormalizado: nombreNormalizado,
          creadaEn: creadaEn,
        ),
      );

  @override
  Future<void> borrarTienda(int id) =>
      (_bd.delete(_bd.tiendas)..where((t) => t.id.equals(id))).go();

  @override
  Future<void> renombrarTienda(
    int id,
    String nombre,
    String nombreNormalizado,
  ) => (_bd.update(_bd.tiendas)..where((t) => t.id.equals(id))).write(
    TiendasCompanion(
      nombre: Value(nombre),
      nombreNormalizado: Value(nombreNormalizado),
    ),
  );

  @override
  Future<void> ponerTiendaActiva(int id, bool activa) =>
      (_bd.update(_bd.tiendas)..where((t) => t.id.equals(id))).write(
        TiendasCompanion(activa: Value(activa)),
      );

  @override
  Future<Map<int, int>> contarPreciosPorTienda() async {
    final tiendaId = _bd.precios.tiendaId;
    final cuenta = _bd.precios.id.count();
    final filas =
        await (_bd.selectOnly(_bd.precios)
              ..addColumns([tiendaId, cuenta])
              ..groupBy([tiendaId]))
            .get();
    return {
      for (final fila in filas) fila.read(tiendaId)!: fila.read(cuenta) ?? 0,
    };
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
        _aPrecio(fila.readTable(_bd.precios), fila.readTable(_bd.tiendas)),
    ];
  }

  @override
  Future<void> guardarPrecio({
    required int productoId,
    required int tiendaId,
    required int montoCentavos,
    required int cantidadMilesimas,
    required Unidad unidad,
    required DateTime fecha,
  }) => _bd.transaction(() async {
    final actual =
        await (_bd.select(_bd.precios)..where(
              (p) =>
                  p.productoId.equals(productoId) & p.tiendaId.equals(tiendaId),
            ))
            .getSingleOrNull();
    if (actual != null) {
      await _bd
          .into(_bd.historialPrecios)
          .insert(
            HistorialPreciosCompanion.insert(
              productoId: productoId,
              tiendaId: tiendaId,
              montoCentavos: actual.montoCentavos,
              cantidadMilesimas: actual.cantidadMilesimas,
              unidad: actual.unidad,
              fecha: actual.fecha,
            ),
          );
      await (_bd.update(
        _bd.precios,
      )..where((p) => p.id.equals(actual.id))).write(
        PreciosCompanion(
          montoCentavos: Value(montoCentavos),
          cantidadMilesimas: Value(cantidadMilesimas),
          unidad: Value(unidad),
          fecha: Value(fecha),
        ),
      );
    } else {
      await _bd
          .into(_bd.precios)
          .insert(
            PreciosCompanion.insert(
              productoId: productoId,
              tiendaId: tiendaId,
              montoCentavos: montoCentavos,
              cantidadMilesimas: cantidadMilesimas,
              unidad: unidad,
              fecha: fecha,
            ),
          );
    }
  });

  @override
  Future<List<String>> listasActivasConProducto(int productoId) async {
    final filas =
        await (_bd.select(_bd.listas).join([
              innerJoin(
                _bd.itemsLista,
                _bd.itemsLista.listaId.equalsExp(_bd.listas.id),
              ),
            ])..where(
              _bd.listas.archivada.equals(false) &
                  _bd.itemsLista.productoId.equals(productoId),
            ))
            .get();
    return {for (final fila in filas) fila.readTable(_bd.listas).nombre}
        .toList();
  }

  @override
  Future<void> borrarProducto(int productoId) =>
      (_bd.delete(_bd.productos)..where((p) => p.id.equals(productoId))).go();

  @override
  Future<List<PrecioCatalogo>> preciosVigentesTodos(int productoId) async {
    final filas = await (_bd.select(_bd.precios).join([
      innerJoin(_bd.tiendas, _bd.tiendas.id.equalsExp(_bd.precios.tiendaId)),
    ])..where(_bd.precios.productoId.equals(productoId))).get();
    return [
      for (final fila in filas)
        _aPrecio(fila.readTable(_bd.precios), fila.readTable(_bd.tiendas)),
    ];
  }

  static Producto _aProducto(ProductoFila fila) => Producto(
    id: fila.id,
    nombre: fila.nombre,
    categoria: fila.categoria,
    unidadDefecto: fila.unidadDefecto,
    presentacionMilesimas: fila.presentacionMilesimas,
  );

  static PrecioCatalogo _aPrecio(PrecioFila precio, TiendaFila tienda) =>
      PrecioCatalogo(
        montoCentavos: precio.montoCentavos,
        cantidadMilesimas: precio.cantidadMilesimas,
        unidad: precio.unidad,
        fecha: precio.fecha,
        tiendaId: tienda.id,
        tiendaNombre: tienda.nombre,
      );
}
