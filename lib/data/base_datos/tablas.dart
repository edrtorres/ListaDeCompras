import 'package:drift/drift.dart';

import '../../domain/valores/categoria.dart';
import '../../domain/valores/unidad.dart';

/// Esquema local (RN-01). Las filas se llaman `...Fila` para no confundirlas
/// con las entidades del dominio. Montos en centavos y cantidades en milésimas,
/// siempre enteros (RN-04, RN-21).

/// Ajustes del usuario como pares clave-valor (moneda, días de precio viejo...).
@DataClassName('AjusteFila')
class Ajustes extends Table {
  TextColumn get clave => text()();
  TextColumn get valor => text()();

  @override
  Set<Column<Object>> get primaryKey => {clave};
}

/// Tiendas (RN-30). El nombre normalizado es único.
@DataClassName('TiendaFila')
class Tiendas extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nombre => text().withLength(min: 1, max: 40)();
  TextColumn get nombreNormalizado => text().unique()();

  /// Inactiva al bajar de Pro a gratis (RN-72): conserva sus precios.
  BoolColumn get activa => boolean().withDefault(const Constant(true))();
  DateTimeColumn get creadaEn => dateTime()();
}

/// Catálogo de productos: uno por nombre normalizado (RN-20).
@DataClassName('ProductoFila')
class Productos extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nombre => text().withLength(min: 1, max: 50)();
  TextColumn get nombreNormalizado => text().unique()();
  TextColumn get categoria => textEnum<Categoria>()();

  /// RN-34: unidad de la presentación; todos los precios son por ella.
  TextColumn get unidadDefecto => textEnum<Unidad>()();

  /// RN-34: cantidad de la presentación en milésimas (1 = 1000).
  IntColumn get presentacionMilesimas =>
      integer().withDefault(const Constant(1000))();
  DateTimeColumn get creadoEn => dateTime()();
}

/// Precio vigente: uno por producto y tienda (RN-31). Su presentación es
/// siempre la del producto (RN-34); se guarda para el historial.
@DataClassName('PrecioFila')
class Precios extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get productoId =>
      integer().references(Productos, #id, onDelete: KeyAction.cascade)();
  IntColumn get tiendaId =>
      integer().references(Tiendas, #id, onDelete: KeyAction.cascade)();
  IntColumn get montoCentavos => integer()();
  IntColumn get cantidadMilesimas => integer()();
  TextColumn get unidad => textEnum<Unidad>()();
  DateTimeColumn get fecha => dateTime()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {productoId, tiendaId},
  ];
}

/// Precios reemplazados (RN-31). Se borran con su producto o su tienda (RN-30, RN-37).
@DataClassName('HistorialPrecioFila')
class HistorialPrecios extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get productoId =>
      integer().references(Productos, #id, onDelete: KeyAction.cascade)();
  IntColumn get tiendaId =>
      integer().references(Tiendas, #id, onDelete: KeyAction.cascade)();
  IntColumn get montoCentavos => integer()();
  IntColumn get cantidadMilesimas => integer()();
  TextColumn get unidad => textEnum<Unidad>()();
  DateTimeColumn get fecha => dateTime()();
}

/// Listas de compras (RN-10 a RN-15, RN-62, RN-80).
@DataClassName('ListaFila')
class Listas extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nombre => text().withLength(min: 1, max: 40)();
  IntColumn get presupuestoCentavos => integer().nullable()();
  BoolColumn get archivada => boolean().withDefault(const Constant(false))();
  DateTimeColumn get creadaEn => dateTime()();
  DateTimeColumn get archivadaEn => dateTime().nullable()();
}

/// Productos dentro de una lista (RN-20 a RN-28, RN-82).
@DataClassName('ItemListaFila')
class ItemsLista extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get listaId =>
      integer().references(Listas, #id, onDelete: KeyAction.cascade)();

  /// Nulo si el producto se borró del catálogo y la lista está archivada (RN-37).
  IntColumn get productoId => integer().nullable().references(
    Productos,
    #id,
    onDelete: KeyAction.setNull,
  )();

  /// Copia del nombre para el historial (RN-37).
  TextColumn get nombreProducto => text()();
  IntColumn get cantidadMilesimas => integer()();
  TextColumn get unidad => textEnum<Unidad>()();
  TextColumn get categoria => textEnum<Categoria>()();
  IntColumn get orden => integer()();
  BoolColumn get marcado => boolean().withDefault(const Constant(false))();
  DateTimeColumn get agregadoEn => dateTime()();

  /// RN-15: costo y tienda guardados al terminar la compra. Una lista
  /// archivada muestra estos montos, no los de los precios de hoy.
  IntColumn get costoGuardadoCentavos => integer().nullable()();
  TextColumn get tiendaGuardada => text().nullable()();
}

/// Resumen del modo compra que queda en el historial local (RN-88).
@DataClassName('ResumenCompraFila')
class ResumenesCompra extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nombreLista => text().withLength(min: 1, max: 40)();
  IntColumn get gastadoCentavos => integer()();
  IntColumn get presupuestoCentavos => integer().nullable()();
  DateTimeColumn get fecha => dateTime()();
}
