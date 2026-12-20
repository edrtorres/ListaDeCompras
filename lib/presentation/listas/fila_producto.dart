import 'package:flutter/material.dart';

import '../../domain/constantes/valores_configurables.dart';
import '../../domain/entidades/item_lista.dart';
import '../../domain/valores/moneda.dart';

/// Un producto de la lista: casilla para marcar, nombre, cantidad y costo
/// (RN-14, RN-26). Con [onMarcar] nulo la casilla no se puede tocar. Con
/// [yaNoAlcanza], el pendiente cuesta más de lo que queda (RN-85).
class FilaProducto extends StatelessWidget {
  const FilaProducto({
    super.key,
    required this.item,
    required this.moneda,
    required this.onMarcar,
    required this.onTap,
    this.yaNoAlcanza = false,
  });

  final ItemLista item;
  final Moneda moneda;
  final ValueChanged<bool>? onMarcar;
  final VoidCallback? onTap;
  final bool yaNoAlcanza;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final marcado = item.marcado;
    final colorTexto = marcado ? esquema.onSurfaceVariant : esquema.onSurface;
    final costo = item.costoEstimado?.formatear(moneda) ?? 'sin precio';
    final cantidad = item.cantidad.conUnidad(item.unidad);
    // RN-25: hay precios, pero en una unidad de otra dimensión.
    final avisoUnidad = marcado ? null : item.avisoUnidad;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Row(
          children: [
            _Casilla(
              marcado: marcado,
              nombre: item.nombre,
              onChanged: onMarcar,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Semantics(
                button: onTap != null,
                hint: onTap != null ? 'Toca para editar' : null,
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
                        cantidad,
                        style: TextStyle(
                          fontSize: 13,
                          color: esquema.onSurfaceVariant,
                        ),
                      ),
                      if (yaNoAlcanza && !marcado) ...[
                        const SizedBox(height: 2),
                        Text(
                          'Ya no alcanza',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: esquema.error,
                          ),
                        ),
                      ],
                      if (avisoUnidad != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          '${avisoUnidad[0].toUpperCase()}'
                          '${avisoUnidad.substring(1)}',
                          style: TextStyle(fontSize: 13, color: esquema.error),
                        ),
                        if (onTap != null)
                          TextButton.icon(
                            onPressed: onTap,
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              visualDensity: VisualDensity.compact,
                            ),
                            icon: const Icon(Icons.straighten, size: 18),
                            label: const Text('Cambiar unidad'),
                          ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 8, right: 10),
              child: Text(
                costo,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: item.costoEstimado == null
                      ? FontWeight.w400
                      : FontWeight.w500,
                  fontStyle: item.costoEstimado == null
                      ? FontStyle.italic
                      : null,
                  color: item.costoEstimado == null
                      ? esquema.onSurfaceVariant
                      : colorTexto,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Casilla de 28 px dentro de un área táctil de `TAMANO_MIN_CASILLA` (48 px).
/// Al marcarse hace un pequeño "pop", salvo con "reducir movimiento".
class _Casilla extends StatelessWidget {
  const _Casilla({
    required this.marcado,
    required this.nombre,
    required this.onChanged,
  });

  final bool marcado;
  final String nombre;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final sinMovimiento = MediaQuery.disableAnimationsOf(context);
    const lado = ValoresConfigurables.tamanoMinCasilla;
    return Semantics(
      container: true,
      checked: marcado,
      enabled: onChanged != null,
      label: nombre,
      excludeSemantics: true,
      onTap: onChanged == null ? null : () => onChanged!(!marcado),
      child: InkResponse(
        onTap: onChanged == null ? null : () => onChanged!(!marcado),
        radius: lado / 2,
        child: SizedBox(
          width: lado,
          height: lado,
          child: Center(
            child: AnimatedContainer(
              duration: sinMovimiento
                  ? Duration.zero
                  : const Duration(milliseconds: 200),
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: marcado ? esquema.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: marcado ? esquema.primary : esquema.onSurfaceVariant,
                  width: 2,
                ),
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
                        size: 20,
                        color: esquema.onPrimary,
                      ),
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
