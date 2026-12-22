import 'package:drift/drift.dart';

import '../../domain/entidades/producto.dart';
import '../../domain/reglas/calculo_precios.dart';
import '../../domain/valores/cantidad.dart';
import '../../domain/valores/dinero.dart';
import 'base_datos.dart';

/// RN-25: precios vigentes de [productoIds] en tiendas activas, con el
/// nombre de su tienda.
Future<Map<int, List<PrecioCatalogo>>> preciosActivos(
  BaseDatos bd,
  Set<int> productoIds,
) async {
  final precios = <int, List<PrecioCatalogo>>{};
  if (productoIds.isEmpty) return precios;
  final resultados =
      await (bd.select(bd.precios).join([
            innerJoin(bd.tiendas, bd.tiendas.id.equalsExp(bd.precios.tiendaId)),
          ])..where(
            bd.precios.productoId.isIn(productoIds) &
                bd.tiendas.activa.equals(true),
          ))
          .get();
  for (final fila in resultados) {
    final precio = fila.readTable(bd.precios);
    final tienda = fila.readTable(bd.tiendas);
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
  return precios;
}

/// RN-25: costo estimado de [fila] con los precios de hoy, y la tienda de
/// donde sale. Nulo si no hay precio compatible.
(Dinero, String?)? costoDeHoy(
  ItemListaFila fila,
  Map<int, List<PrecioCatalogo>> precios,
) {
  final productoId = fila.productoId;
  if (productoId == null) return null;
  final precio = CalculoPrecios.masBaratoCompatible(
    precios[productoId] ?? const [],
    fila.unidad,
  );
  if (precio == null) return null;
  final costo = CalculoPrecios.costoCatalogo(
    precio,
    fila.unidad,
    Cantidad(fila.cantidadMilesimas),
  );
  if (costo == null) return null;
  return (costo, precio.tiendaNombre);
}

/// RN-15: guarda en cada producto de [listaId] su costo y su tienda con los
/// precios de hoy. Desde ahí la compra terminada muestra esos montos y no
/// cambia aunque cambien los precios.
///
/// Debe correr dentro de una transacción.
Future<void> guardarMontos(BaseDatos bd, int listaId) async {
  final filas = await (bd.select(
    bd.itemsLista,
  )..where((i) => i.listaId.equals(listaId))).get();
  final precios = await preciosActivos(
    bd,
    filas.map((f) => f.productoId).whereType<int>().toSet(),
  );
  for (final fila in filas) {
    final costo = costoDeHoy(fila, precios);
    await (bd.update(bd.itemsLista)..where((i) => i.id.equals(fila.id))).write(
      ItemsListaCompanion(
        costoGuardadoCentavos: Value(costo?.$1.centavos),
        tiendaGuardada: Value(costo?.$2),
      ),
    );
  }
}

/// RN-15, base de datos v7: las compras que ya estaban terminadas guardan
/// sus montos con los precios del día de la actualización (no se sabe cuáles
/// tenían el día de la compra).
Future<void> guardarMontosDeArchivadas(BaseDatos bd) async {
  final archivadas = await (bd.select(
    bd.listas,
  )..where((l) => l.archivada.equals(true))).get();
  for (final lista in archivadas) {
    await guardarMontos(bd, lista.id);
  }
}
