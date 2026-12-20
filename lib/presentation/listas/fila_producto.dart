import 'package:flutter/material.dart';

import '../../domain/constantes/valores_configurables.dart';
import '../../domain/entidades/item_lista.dart';
import '../../domain/reglas/calculo_precios.dart';
import '../../domain/valores/moneda.dart';

/// Un producto de la lista: casilla para marcar, nombre, cantidad y costo
/// (RN-14, RN-26). Con [onMarcar] nulo la casilla no se puede tocar.
class FilaProducto extends StatelessWidget {
  const FilaProducto({
    super.key,
    required this.item,
    required this.moneda,
    required this.onMarcar,
    required this.onTap,
  });

  final ItemLista item;
  final Moneda moneda;
  final ValueChanged<bool>? onMarcar;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final marcado = item.marcado;
    final colorTexto = marcado ? esquema.onSurfaceVariant : esquema.onSurface;
    final precio = item.precioEstimado;
    final costo = precio == null
        ? 'sin precio'
        : CalculoPrecios.costo(precio, item.cantidad).formatear(moneda);
    final cantidad = item.cantidad.conUnidad(item.unidad);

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
                  fontWeight: precio == null
                      ? FontWeight.w400
                      : FontWeight.w500,
                  fontStyle: precio == null ? FontStyle.italic : null,
                  color: precio == null ? esquema.onSurfaceVariant : colorTexto,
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
