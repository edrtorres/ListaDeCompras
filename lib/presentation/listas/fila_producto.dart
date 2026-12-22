import 'package:flutter/material.dart';

import '../../domain/constantes/valores_configurables.dart';
import '../../domain/entidades/item_lista.dart';
import '../../domain/valores/moneda.dart';
import '../textos/textos_app.dart';

/// Un producto de la lista (RN-14, RN-25, RN-26, RN-87). Tocar la fila lo
/// tacha o destacha; mantener presionado abre la hoja para editarlo. Con
/// [onMarcar] nulo (lista terminada) solo se lee. Con [yaNoAlcanza], el
/// pendiente cuesta más de lo que queda (RN-85).
class FilaProducto extends StatelessWidget {
  const FilaProducto({
    super.key,
    required this.item,
    required this.moneda,
    required this.onMarcar,
    this.onEditar,
    this.onPonerPrecio,
    this.yaNoAlcanza = false,
  });

  final ItemLista item;
  final Moneda moneda;
  final ValueChanged<bool>? onMarcar;
  final VoidCallback? onEditar;

  /// RN-25: abre el producto en el catálogo para ponerle precio.
  final VoidCallback? onPonerPrecio;
  final bool yaNoAlcanza;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final marcado = item.marcado;
    final colorTexto = marcado ? esquema.onSurfaceVariant : esquema.onSurface;
    final costo = item.costoEstimado;
    final cantidad = item.cantidad.conUnidad(item.unidad);
    final alerta = yaNoAlcanza && !marcado;
    final activa = onMarcar != null;

    final etiqueta = [
      item.nombre,
      cantidad,
      costo == null
          ? context.t.sinPrecio
          : [costo.formatear(moneda), ?item.tiendaEstimado].join(', '),
      if (alerta) context.t.noAlcanza,
    ].join(', ');

    return Semantics(
      checked: marcado,
      label: etiqueta,
      hint: activa ? context.t.pistaFila(marcado: marcado) : null,
      excludeSemantics: true,
      onTap: activa ? () => onMarcar!(!marcado) : null,
      onLongPress: onEditar,
      child: InkWell(
        onTap: activa ? () => onMarcar!(!marcado) : null,
        onLongPress: onEditar,
        borderRadius: BorderRadius.circular(14),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Row(
            children: [
              _Casilla(marcado: marcado, alerta: alerta),
              const SizedBox(width: 4),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.nombre,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: colorTexto,
                          decoration: marcado
                              ? TextDecoration.lineThrough
                              : null,
                          decorationColor: colorTexto,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        alerta
                            ? context.t.noAlcanzaCantidad(cantidad)
                            : cantidad,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: alerta ? FontWeight.w600 : null,
                          color: alerta
                              ? esquema.error
                              : esquema.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 8, right: 12),
                child: costo != null
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            costo.formatear(moneda),
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: colorTexto,
                            ),
                          ),
                          if (item.tiendaEstimado case final tienda?)
                            Text(
                              tienda,
                              style: TextStyle(
                                fontSize: 12,
                                color: esquema.onSurfaceVariant,
                              ),
                            ),
                        ],
                      )
                    : onPonerPrecio != null && !marcado
                    ? IconButton.filledTonal(
                        tooltip: context.t.ponerPrecio,
                        onPressed: onPonerPrecio,
                        icon: const Icon(Icons.sell_outlined),
                      )
                    : Text(
                        context.t.sinPrecio,
                        style: TextStyle(
                          fontSize: 14,
                          fontStyle: FontStyle.italic,
                          color: esquema.onSurfaceVariant,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Círculo de 26 px dentro de un área de `TAMANO_MIN_CASILLA` (48 px). Al
/// tacharse hace un pequeño "pop", salvo con "reducir movimiento".
class _Casilla extends StatelessWidget {
  const _Casilla({required this.marcado, required this.alerta});

  final bool marcado;
  final bool alerta;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final sinMovimiento = MediaQuery.disableAnimationsOf(context);
    const lado = ValoresConfigurables.tamanoMinCasilla;
    final borde = marcado
        ? esquema.primary
        : alerta
        ? esquema.error
        : esquema.onSurfaceVariant;
    return SizedBox(
      width: lado,
      height: lado,
      child: Center(
        child: AnimatedContainer(
          duration: sinMovimiento
              ? Duration.zero
              : const Duration(milliseconds: 200),
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: marcado ? esquema.primary : Colors.transparent,
            shape: BoxShape.circle,
            border: Border.all(color: borde, width: 2),
          ),
          child: marcado
              ? TweenAnimationBuilder<double>(
                  tween: Tween(begin: sinMovimiento ? 1 : .3, end: 1),
                  duration: sinMovimiento
                      ? Duration.zero
                      : const Duration(milliseconds: 350),
                  curve: const Cubic(.2, 1.5, .4, 1),
                  builder: (_, escala, hijo) =>
                      Transform.scale(scale: escala, child: hijo),
                  child: Icon(
                    Icons.check_rounded,
                    size: 18,
                    color: esquema.onPrimary,
                  ),
                )
              : null,
        ),
      ),
    );
  }
}
