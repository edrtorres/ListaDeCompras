import 'package:flutter/material.dart';

import '../../domain/entidades/lista.dart';
import '../../domain/reglas/cuentas_compra.dart';
import '../../domain/reglas/resumen_lista.dart';
import '../../domain/valores/moneda.dart';
import '../comun/anillo_progreso.dart';
import '../comun/tarjeta.dart';
import '../tema/fuentes.dart';
import '../textos/textos_app.dart';

/// Tarjeta de una lista en "Mis listas" (RN-13, RN-14, RN-81): el anillo
/// muestra cuánto va comprado, al centro el nombre y a la derecha el
/// total. Con presupuesto, debajo del total dice cuánto queda. Las
/// archivadas muestran cuándo se terminó.
class TarjetaLista extends StatelessWidget {
  const TarjetaLista({
    super.key,
    required this.lista,
    required this.moneda,
    required this.onTap,
  });

  final ListaConItems lista;
  final Moneda moneda;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final resumen = ResumenLista.de(lista.items);
    final archivada = lista.lista.archivada;
    final terminada = lista.lista.archivadaEn;
    final presupuesto = lista.lista.presupuesto;
    final total = resumen.totalEstimado.formatear(moneda);
    final secundario = TextStyle(fontSize: 13, color: esquema.onSurfaceVariant);

    final detalle = archivada && terminada != null
        ? context.t.terminadaEl(
            MaterialLocalizations.of(context).formatShortDate(terminada),
          )
        : resumen.vacia
        ? context.t.sinProductos
        : [
            context.t.comprados(resumen.marcados, resumen.totalProductos),
            if (resumen.sinPrecio > 0) context.t.nSinPrecio(resumen.sinPrecio),
          ].join(' · ');

    // RN-81: con presupuesto, lo que queda (o cuánto se pasó).
    String? quedan;
    var pasado = false;
    if (!archivada && presupuesto != null) {
      final teQuedan = CuentasCompraReglas.calcular(
        lista.items,
        presupuesto,
      ).teQuedan;
      if (teQuedan != null) {
        pasado = teQuedan.esNegativo;
        quedan = pasado
            ? context.t.tePasaste(teQuedan.formatear(moneda))
            : context.t.teQuedanMonto(teQuedan.formatear(moneda));
      }
    }

    final completa =
        !resumen.vacia && resumen.marcados == resumen.totalProductos;
    final Widget centroAnillo = archivada || completa
        ? Icon(Icons.check_rounded, color: esquema.primary, size: 24)
        : Text(
            '${resumen.marcados}/${resumen.totalProductos}',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          );

    return Semantics(
      button: true,
      label: [
        lista.lista.nombre,
        detalle,
        context.t.totalEstimadoMonto(total),
        ?quedan,
      ].join('. '),
      excludeSemantics: true,
      child: Tarjeta(
        onTap: onTap,
        padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
        child: Row(
          children: [
            AnilloProgreso(
              valor: archivada ? 1 : resumen.progreso,
              centro: centroAnillo,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lista.lista.nombre,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: Fuentes.titulos,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: archivada
                          ? esquema.onSurfaceVariant
                          : esquema.onSurface,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(detalle, style: secundario),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  total,
                  style: TextStyle(
                    fontFamily: Fuentes.titulos,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: archivada
                        ? esquema.onSurfaceVariant
                        : esquema.primary,
                  ),
                ),
                if (quedan != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    quedan,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: pasado ? esquema.error : esquema.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
