import 'package:flutter/material.dart';

import '../../domain/entidades/lista.dart';
import '../../domain/reglas/resumen_lista.dart';
import '../../domain/valores/moneda.dart';
import '../comun/barra_progreso.dart';
import '../tema/fuentes.dart';
import '../tema/tema_app.dart';

/// Tarjeta de una lista en "Mis listas": nombre, progreso y total (RN-13,
/// RN-14). Las archivadas muestran cuándo se terminó.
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
    final secundario = TextStyle(fontSize: 13, color: esquema.onSurfaceVariant);
    final total = resumen.totalEstimado.formatear(moneda);
    final progreso = resumen.vacia
        ? 'Sin productos'
        : '${resumen.marcados} de ${resumen.totalProductos} productos';
    final nota = resumen.notaSinPrecio;
    final terminada = lista.lista.archivadaEn;

    return Semantics(
      button: true,
      label:
          '${lista.lista.nombre}. $progreso. Total estimado $total'
          '${nota == null ? '' : ', $nota'}',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: esquema.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(18),
          boxShadow: context.coloresApp.sombraTarjeta,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lista.lista.nombre,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: Fuentes.titulos,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (archivada && terminada != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      'Terminada el ${MaterialLocalizations.of(context).formatShortDate(terminada)}',
                      style: secundario,
                    ),
                  ],
                  if (!archivada) ...[
                    const SizedBox(height: 12),
                    BarraProgreso(valor: resumen.progreso),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: Text(progreso, style: secundario)),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            total,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: esquema.primary,
                            ),
                          ),
                          if (nota != null)
                            Text(
                              nota,
                              style: secundario.copyWith(fontSize: 12),
                            ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
