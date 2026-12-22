import 'package:drift/drift.dart';

import '../../domain/entidades/producto.dart';
import '../../domain/reglas/calculo_precios.dart';
import '../../domain/reglas/unidades_lista.dart';
import '../../domain/valores/cantidad.dart';
import '../../domain/valores/unidad.dart';
import 'base_datos.dart';

/// RN-34 y RN-38: deja los precios vigentes de [productoId] en su
/// presentación nueva. Cada precio vigente pasa al historial; el de las
/// tiendas de [preciosConvertidos] (tienda → centavos) queda vigente con el
/// monto convertido y su fecha original, y los demás se quitan. Las filas de
/// listas activas con una unidad de otra dimensión pasan a [unidad].
///
/// Debe correr dentro de una transacción.
Future<void> aplicarPresentacion(
  BaseDatos bd, {
  required int productoId,
  required Unidad unidad,
  required int presentacionMilesimas,
  required Map<int, int> preciosConvertidos,
}) async {
  final vigentes = await (bd.select(
    bd.precios,
  )..where((p) => p.productoId.equals(productoId))).get();
  for (final precio in vigentes) {
    final igual =
        precio.unidad == unidad &&
        precio.cantidadMilesimas == presentacionMilesimas;
    if (igual) continue;
    await bd
        .into(bd.historialPrecios)
        .insert(
          HistorialPreciosCompanion.insert(
            productoId: precio.productoId,
            tiendaId: precio.tiendaId,
            montoCentavos: precio.montoCentavos,
            cantidadMilesimas: precio.cantidadMilesimas,
            unidad: precio.unidad,
            fecha: precio.fecha,
          ),
        );
    final monto = preciosConvertidos[precio.tiendaId];
    if (monto == null) {
      await (bd.delete(bd.precios)..where((p) => p.id.equals(precio.id))).go();
    } else {
      await (bd.update(bd.precios)..where((p) => p.id.equals(precio.id))).write(
        PreciosCompanion(
          montoCentavos: Value(monto),
          cantidadMilesimas: Value(presentacionMilesimas),
          unidad: Value(unidad),
        ),
      );
    }
  }

  // RN-22: en las listas activas, solo unidades compatibles.
  final activas = bd.selectOnly(bd.listas)
    ..addColumns([bd.listas.id])
    ..where(bd.listas.archivada.equals(false));
  final filas =
      await (bd.select(bd.itemsLista)..where(
            (i) =>
                i.productoId.equals(productoId) & i.listaId.isInQuery(activas),
          ))
          .get();
  for (final fila in filas) {
    final ajuste = UnidadesLista.ajustar(
      Cantidad(fila.cantidadMilesimas),
      fila.unidad,
      unidad,
    );
    if (ajuste.unidad == fila.unidad) continue;
    await (bd.update(bd.itemsLista)..where((i) => i.id.equals(fila.id))).write(
      ItemsListaCompanion(
        cantidadMilesimas: Value(ajuste.cantidad.milesimas),
        unidad: Value(ajuste.unidad),
      ),
    );
  }
}

/// RN-34 (migración a la versión 6 de la base): cada producto toma como
/// presentación "1 + su unidad por defecto" y sus precios se llevan a ella.
/// Los de otra dimensión pasan al historial.
Future<void> normalizarPresentaciones(BaseDatos bd) async {
  final productos = await bd.select(bd.productos).get();
  for (final producto in productos) {
    final vigentes = await (bd.select(
      bd.precios,
    )..where((p) => p.productoId.equals(producto.id))).get();
    final convertidos = CalculoPrecios.convertirAPresentacion(
      [
        for (final p in vigentes)
          PrecioCatalogo(
            montoCentavos: p.montoCentavos,
            cantidadMilesimas: p.cantidadMilesimas,
            unidad: p.unidad,
            fecha: p.fecha,
            tiendaId: p.tiendaId,
          ),
      ],
      producto.unidadDefecto,
      Cantidad(producto.presentacionMilesimas),
    );
    await aplicarPresentacion(
      bd,
      productoId: producto.id,
      unidad: producto.unidadDefecto,
      presentacionMilesimas: producto.presentacionMilesimas,
      preciosConvertidos: convertidos,
    );
  }
}
