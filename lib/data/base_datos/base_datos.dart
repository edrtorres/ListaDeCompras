import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../domain/valores/categoria.dart';
import '../../domain/valores/unidad.dart';
import 'montos_guardados.dart';
import 'presentacion.dart';
import 'tablas.dart';

part 'base_datos.g.dart';

/// Base de datos SQLite del teléfono (RN-01). No hay servidor.
@DriftDatabase(
  tables: [
    Ajustes,
    Tiendas,
    Productos,
    Precios,
    HistorialPrecios,
    Listas,
    ItemsLista,
    ResumenesCompra,
  ],
)
class BaseDatos extends _$BaseDatos {
  BaseDatos([QueryExecutor? ejecutor]) : super(ejecutor ?? _abrir());

  @override
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await migrator.createTable(resumenesCompra);
      }
      if (from < 3) {
        await migrator.alterTable(TableMigration(itemsLista));
      }
      if (from < 4) {
        // RN-61: ya no hay listas en partes; se quitan sus campos ocultos.
        await migrator.alterTable(TableMigration(listas));
      }
      if (from < 5) {
        // RN-81 y RN-82: ya no hay precio pagado; se quita su campo.
        await migrator.alterTable(TableMigration(itemsLista));
      }
      if (from < 6) {
        // RN-34: la presentación pasa a ser parte del producto.
        await migrator.addColumn(productos, productos.presentacionMilesimas);
        await normalizarPresentaciones(this);
      }
      if (from < 7) {
        // RN-15: las compras terminadas guardan sus montos.
        await migrator.addColumn(itemsLista, itemsLista.costoGuardadoCentavos);
        await migrator.addColumn(itemsLista, itemsLista.tiendaGuardada);
        await guardarMontosDeArchivadas(this);
      }
    },
    beforeOpen: (detalles) async {
      // SQLite no aplica las llaves foráneas si no se activan.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  static QueryExecutor _abrir() => driftDatabase(name: 'lista_de_compras');
}
