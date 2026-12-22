// La hoja de "Terminar compra" con el resumen (RN-15 y RN-88).
part of 'pantalla_lista.dart';

/// RN-88: resumen de la compra y, si quedan pendientes, las dos opciones de
/// RN-15.
class _HojaTerminar extends ConsumerWidget {
  const _HojaTerminar({required this.lista});

  final ListaConItems lista;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final esquema = Theme.of(context).colorScheme;
    final moneda = ref.watch(monedaActualProvider);
    final presupuesto = lista.lista.presupuesto;
    final cuentas = CuentasCompraReglas.calcular(lista.items, presupuesto);
    final pendientes = lista.items.where((i) => !i.marcado).length;
    final diferencia = cuentas.teQuedan;

    Widget cuadro(
      String etiqueta,
      Dinero monto, {
      Color? fondo,
      Color? color,
    }) => Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: fondo ?? esquema.surfaceContainerLow,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              etiqueta,
              style: TextStyle(fontSize: 13, color: esquema.onSurfaceVariant),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                monto.formatear(moneda),
                style: TextStyle(
                  fontFamily: Fuentes.titulos,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: esquema.secondary,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_rounded,
                  size: 34,
                  color: esquema.onSecondary,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              context.t.terminarCompra,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: Fuentes.titulos,
                fontSize: 26,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                cuadro(context.t.gastaste, cuentas.enElCarrito),
                if (diferencia != null) ...[
                  const SizedBox(width: 10),
                  diferencia.esNegativo
                      ? cuadro(
                          context.t.tePasasteCorto,
                          diferencia,
                          fondo: esquema.errorContainer,
                          color: esquema.onErrorContainer,
                        )
                      : cuadro(
                          context.t.teSobraron,
                          diferencia,
                          fondo: esquema.secondary.withValues(alpha: .25),
                          color: esquema.primary,
                        ),
                ],
              ],
            ),
            const SizedBox(height: 20),
            if (pendientes > 0) ...[
              Text(
                context.t.quedaronSinComprar(pendientes),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  BotonIcono(
                    icono: Icons.done_all_rounded,
                    etiqueta: context.t.terminarSinEllos(pendientes),
                    estilo: EstiloBoton.secundario,
                    onPressed: () =>
                        Navigator.pop(context, _Terminar.terminarSinEllos),
                  ),
                  const SizedBox(width: 16),
                  BotonIcono(
                    icono: Icons.playlist_add_rounded,
                    etiqueta: context.t.pasarANueva(pendientes),
                    onPressed: () =>
                        Navigator.pop(context, _Terminar.pasarPendientes),
                  ),
                ],
              ),
            ] else
              Align(
                alignment: Alignment.centerRight,
                child: BotonIcono(
                  icono: Icons.done_all_rounded,
                  etiqueta: context.t.terminarCompra,
                  onPressed: () =>
                      Navigator.pop(context, _Terminar.terminarSinEllos),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// RN-87: la pantalla no se apaga mientras una lista activa está abierta.
