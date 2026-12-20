import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../domain/valores/categoria.dart';
import '../../domain/valores/origen_precio.dart';
import '../../domain/valores/unidad.dart';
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
  ],
)
class BaseDatos extends _$BaseDatos {
  BaseDatos([QueryExecutor? ejecutor]) : super(ejecutor ?? _abrir());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (detalles) async {
      // SQLite no aplica las llaves foráneas si no se activan.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  static QueryExecutor _abrir() => driftDatabase(name: 'lista_de_compras');
}
