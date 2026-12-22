// La tarjeta de arriba de la lista: la cifra grande, el chip y el detalle de las cuentas (RN-81 a RN-86).
part of 'pantalla_lista.dart';

/// RN-14 y RN-81: una sola cifra grande. Con presupuesto, "Te quedan" (o
/// "Te pasaste por"); sin él, el total. Tocarla muestra el detalle.
class _Encabezado extends StatelessWidget {
  const _Encabezado({
    required this.resumen,
    required this.cuentas,
    required this.presupuesto,
    required this.moneda,
    required this.onTap,
  });

  final ResumenLista resumen;
  final CuentasCompra cuentas;
  final Dinero? presupuesto;
  final Moneda moneda;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final etiqueta = TextStyle(fontSize: 13, color: esquema.onSurfaceVariant);
    final presupuesto = this.presupuesto;

    final String titulo;
    final Dinero cifra;
    var alerta = false;
    double barra;
    Widget? chip;
    if (presupuesto != null) {
      final teQuedan = cuentas.teQuedan!;
      titulo = teQuedan.esNegativo
          ? context.t.tePasastePor
          : context.t.teQuedan;
      cifra = teQuedan;
      // RN-86: cerca del límite o pasado, color de alerta.
      alerta =
          teQuedan.esNegativo ||
          CuentasCompraReglas.cercaDelLimite(cuentas, presupuesto);
      barra = CuentasCompraReglas.avanceGasto(cuentas, presupuesto);
      // RN-85: si al comprar todo se pasa, se avisa antes.
      final pasa = CuentasCompraReglas.excedenteSiCompraTodo(
        cuentas,
        presupuesto,
      );
      final sobra = CuentasCompraReglas.sobranSiCompraTodo(
        cuentas,
        presupuesto,
      );
      if (pasa != null) {
        chip = _Chip(
          texto: context.t.tePasas(pasa.formatear(moneda)),
          fondo: esquema.errorContainer,
          color: esquema.onErrorContainer,
        );
      } else if (sobra != null) {
        chip = _Chip(
          texto: context.t.sobran(sobra.formatear(moneda)),
          fondo: esquema.secondary.withValues(alpha: .35),
          color: esquema.onSurface,
        );
      }
    } else {
      titulo = context.t.total;
      cifra = resumen.totalEstimado;
      barra = resumen.progreso;
    }

    final linea = [
      context.t.comprados(resumen.marcados, resumen.totalProductos),
      if (resumen.sinPrecio > 0) context.t.nSinPrecio(resumen.sinPrecio),
    ].join(' · ');

    return Semantics(
      button: true,
      hint: context.t.tocaParaVerDetalle,
      child: Tarjeta(
        radio: 22,
        padding: const EdgeInsets.all(18),
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // El ícono de la derecha indica que se toca para ver el detalle.
            Row(
              children: [
                Expanded(child: Text(titulo, style: etiqueta)),
                Icon(
                  Icons.expand_more_rounded,
                  size: 22,
                  color: esquema.onSurfaceVariant,
                ),
              ],
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: _Cifra(
                    dinero: cifra,
                    moneda: moneda,
                    color: alerta ? esquema.error : esquema.onSurface,
                  ),
                ),
                if (chip != null) ...[const SizedBox(width: 8), chip],
              ],
            ),
            const SizedBox(height: 10),
            BarraProgreso(valor: barra, color: alerta ? esquema.error : null),
            const SizedBox(height: 8),
            Text(linea, style: etiqueta),
          ],
        ),
      ),
    );
  }
}

/// Monto grande que cuenta hasta su valor nuevo en lugar de saltar (sin
/// animación con "reducir movimiento"). Solo es para mostrar: el valor
/// final es el exacto del dominio.
class _Cifra extends StatelessWidget {
  const _Cifra({
    required this.dinero,
    required this.moneda,
    required this.color,
  });

  final Dinero dinero;
  final Moneda moneda;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final estilo = TextStyle(
      fontFamily: Fuentes.titulos,
      fontSize: 34,
      height: 1.15,
      fontWeight: FontWeight.w700,
      color: color,
    );
    final sinMovimiento = MediaQuery.disableAnimationsOf(context);
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Semantics(
        label: dinero.formatear(moneda),
        excludeSemantics: true,
        child: TweenAnimationBuilder<int>(
          tween: IntTween(end: dinero.centavos),
          duration: sinMovimiento
              ? Duration.zero
              : const Duration(milliseconds: 450),
          curve: Curves.easeOutCubic,
          builder: (_, centavos, _) =>
              Text(Dinero(centavos).formatear(moneda), style: estilo),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.texto, required this.fondo, required this.color});

  final String texto;
  final Color fondo;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        texto,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

/// RN-81, RN-83 y RN-85: el detalle de las cuentas, al tocar la cifra.
Future<void> _mostrarDetalle(
  BuildContext context, {
  required ResumenLista resumen,
  required CuentasCompra cuentas,
  required Dinero? presupuesto,
  required Moneda moneda,
}) {
  final pasa = presupuesto == null
      ? null
      : CuentasCompraReglas.excedenteSiCompraTodo(cuentas, presupuesto);
  final nota = presupuesto == null
      ? resumen.notaSinPrecio
      : CuentasCompraReglas.avisoSinPrecio(cuentas);
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (context) {
      final esquema = Theme.of(context).colorScheme;
      Widget fila(String etiqueta, Dinero monto, {bool fuerte = false}) =>
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    etiqueta,
                    style: TextStyle(color: esquema.onSurfaceVariant),
                  ),
                ),
                Text(
                  monto.formatear(moneda),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: fuerte ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
              ],
            ),
          );
      final teQuedan = cuentas.teQuedan;
      // La última línea queda encima de la barra de Android.
      return SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    context.t.cuentasDeLaCompra,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                const SizedBox(height: 8),
                fila(context.t.totalEstimado, resumen.totalEstimado),
                fila(context.t.comprado, cuentas.enElCarrito),
                fila(context.t.faltaComprar, cuentas.faltaComprar),
                if (presupuesto != null && teQuedan != null) ...[
                  const Divider(height: 20),
                  fila(context.t.presupuesto, presupuesto),
                  fila(
                    teQuedan.esNegativo
                        ? context.t.tePasastePor
                        : context.t.teQuedan,
                    teQuedan,
                    fuerte: true,
                  ),
                ],
                if (pasa != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      context.t.siCompraTodoTePasas(pasa.formatear(moneda)),
                      style: TextStyle(
                        color: esquema.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                if (nota != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      nota,
                      style: TextStyle(color: esquema.onSurfaceVariant),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// RN-88: resumen de la compra y, si quedan pendientes, las dos opciones de
/// RN-15.
