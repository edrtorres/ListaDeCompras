import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/dependencias.dart';
import '../../domain/entidades/panel.dart';
import '../../domain/reglas/estado_pro.dart';
import '../../domain/valores/moneda.dart';
import '../comun/entrada_animada.dart';
import '../comun/espacio_final.dart';
import '../comun/estado_vacio.dart';
import '../comun/fondo_app.dart';
import '../comun/icono_categoria.dart';
import '../comun/pro.dart';
import '../comun/tarjeta.dart';
import '../tema/fuentes.dart';
import '../tema/tema_app.dart';
import '../textos/textos_app.dart';
import 'graficos.dart';

/// Pestaña "Resumen" (RN-90 a RN-97): métricas de las compras terminadas y
/// de los precios guardados. Gasto del mes y por mes son gratis; lo demás es
/// de Pro.
class PantallaPanel extends ConsumerWidget {
  const PantallaPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final datos = ref.watch(panelProvider);
    final moneda = ref.watch(monedaActualProvider);
    final completo = EstadoPro.panelCompletoDisponible(
      esPro: ref.watch(esProProvider),
    );
    final colores = context.coloresApp;
    final tema = Theme.of(context);

    final secciones = <Widget>[
      if (datos == null)
        const Padding(
          padding: EdgeInsets.only(top: 80),
          child: Center(child: CircularProgressIndicator()),
        )
      else if (!datos.hayCompras)
        EstadoVacio(
          icono: Icons.insights_rounded,
          titulo: context.t.sinComprasTerminadas,
          mensaje: context.t.terminaTuPrimeraCompra,
        )
      else ...[
        _TarjetaMes(mes: datos.mes, moneda: moneda),
        _Seccion(
          titulo: context.t.gastoPorMes,
          child: GraficoMeses(meses: datos.porMes, moneda: moneda),
        ),
        ..._metricasPro(context, datos, moneda, completo),
      ],
    ];

    return FondoApp(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: ListView(
            padding: EdgeInsets.fromLTRB(20, 24, 20, espacioFinal(context)),
            children: [
              Semantics(
                header: true,
                child: Text(
                  context.t.resumen,
                  style: tema.textTheme.headlineMedium?.copyWith(
                    color: colores.textoSobreFondo,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                context.t.estimadoConTusPrecios,
                style: tema.textTheme.bodyMedium?.copyWith(
                  color: colores.textoSuaveSobreFondo,
                ),
              ),
              const SizedBox(height: 20),
              for (final (i, seccion) in secciones.indexed)
                EntradaAnimada(
                  retraso: EntradaAnimada.escalonado(i),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: seccion,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// RN-93 a RN-97: en Pro, los datos; en gratis, cada métrica con "PRO".
  List<Widget> _metricasPro(
    BuildContext context,
    DatosPanel datos,
    Moneda moneda,
    bool completo,
  ) {
    final titulos = [
      context.t.gastoPorCategoria,
      context.t.preciosQueCambiaron,
      context.t.tiendasQueConvienen,
      context.t.loQueMasCompras,
    ];
    if (!completo) {
      return [for (final t in titulos) _TarjetaPro(titulo: t)];
    }
    return [
      _Seccion(
        titulo: titulos[0],
        child: _Categorias(filas: datos.porCategoria, moneda: moneda),
      ),
      _Seccion(
        titulo: titulos[1],
        child: _Cambios(subidas: datos.subidas, bajadas: datos.bajadas),
      ),
      _Seccion(
        titulo: titulos[2],
        child: _Tiendas(filas: datos.tiendas),
      ),
      _Seccion(
        titulo: titulos[3],
        child: _MasComprados(filas: datos.masComprados),
      ),
    ];
  }
}

/// Una tarjeta con su título.
class _Seccion extends StatelessWidget {
  const _Seccion({required this.titulo, required this.child});

  final String titulo;
  final Widget child;

  @override
  Widget build(BuildContext context) => Tarjeta(
    padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            titulo,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 10),
        child,
      ],
    ),
  );
}

/// Texto pequeño cuando una métrica todavía no tiene datos.
class _SinDatos extends StatelessWidget {
  const _SinDatos(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) => Text(
    texto,
    style: Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
  );
}

/// RN-91: lo gastado este mes, contra el mes pasado y el presupuesto.
class _TarjetaMes extends StatelessWidget {
  const _TarjetaMes({required this.mes, required this.moneda});

  final ResumenMes mes;
  final Moneda moneda;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final esquema = tema.colorScheme;
    final variacion = mes.variacionPorcentaje;
    final (IconData? icono, Color color, String? texto) = switch (variacion) {
      null => (null, esquema.onSurfaceVariant, null),
      0 => (
        Icons.trending_flat_rounded,
        esquema.onSurfaceVariant,
        context.t.igualQueMesPasado,
      ),
      final v when v > 0 => (
        Icons.trending_up_rounded,
        esquema.error,
        context.t.masQueMesPasado(v),
      ),
      final v => (
        Icons.trending_down_rounded,
        esquema.primary,
        context.t.menosQueMesPasado(-v),
      ),
    };

    return _Seccion(
      titulo: context.t.esteMes,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CifraAnimada(
            dinero: mes.gastado,
            moneda: moneda,
            estilo: tema.textTheme.displaySmall?.copyWith(
              fontFamily: Fuentes.titulos,
              fontWeight: FontWeight.w700,
              color: esquema.onSurface,
            ),
          ),
          if (texto != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(icono, size: 20, color: color),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    texto,
                    style: tema.textTheme.bodyMedium?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (mes.conPresupuesto > 0) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 20,
                  color: esquema.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    context.t.dentroDelPresupuesto(
                      mes.dentroDelPresupuesto,
                      mes.conPresupuesto,
                    ),
                    style: tema.textTheme.bodyMedium?.copyWith(
                      color: esquema.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// RN-93: barras por categoría.
class _Categorias extends StatelessWidget {
  const _Categorias({required this.filas, required this.moneda});

  final List<GastoCategoria> filas;
  final Moneda moneda;

  @override
  Widget build(BuildContext context) {
    if (filas.isEmpty) return _SinDatos(context.t.sinDatosTodavia);
    final maximo = filas.first.total.centavos;
    return Column(
      children: [
        for (final (i, f) in filas.indexed)
          BarraHorizontal(
            indice: i,
            icono: Icon(
              f.categoria.icono,
              size: 22,
              color: Theme.of(context).colorScheme.primary,
            ),
            etiqueta: f.categoria.etiqueta,
            valor:
                '${f.total.formatear(moneda)} · '
                '${context.t.porcentaje(f.porcentaje)}',
            fraccion: maximo == 0 ? 0 : f.total.centavos / maximo,
          ),
      ],
    );
  }
}

/// RN-94: subidas y bajadas, con flecha y texto (no solo color).
class _Cambios extends StatelessWidget {
  const _Cambios({required this.subidas, required this.bajadas});

  final List<CambioPrecio> subidas;
  final List<CambioPrecio> bajadas;

  @override
  Widget build(BuildContext context) {
    if (subidas.isEmpty && bajadas.isEmpty) {
      return _SinDatos(context.t.sinDatosTodavia);
    }
    final esquema = Theme.of(context).colorScheme;
    Widget grupo(String titulo, List<CambioPrecio> cambios, bool sube) =>
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              titulo,
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: esquema.onSurfaceVariant),
            ),
            for (final c in cambios)
              _FilaCambio(
                cambio: c,
                icono: sube
                    ? Icons.arrow_upward_rounded
                    : Icons.arrow_downward_rounded,
                color: sube ? esquema.error : esquema.primary,
              ),
          ],
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (subidas.isNotEmpty) grupo(context.t.subieron, subidas, true),
        if (subidas.isNotEmpty && bajadas.isNotEmpty)
          const SizedBox(height: 12),
        if (bajadas.isNotEmpty) grupo(context.t.bajaron, bajadas, false),
      ],
    );
  }
}

class _FilaCambio extends StatelessWidget {
  const _FilaCambio({
    required this.cambio,
    required this.icono,
    required this.color,
  });

  final CambioPrecio cambio;
  final IconData icono;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final porcentaje = context.t.porcentajeCambio(cambio.porcentaje);
    return Semantics(
      label: '${cambio.productoNombre}, ${cambio.tiendaNombre}, $porcentaje',
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              Icon(icono, size: 20, color: color),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cambio.productoNombre,
                      style: tema.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      cambio.tiendaNombre,
                      style: tema.textTheme.bodySmall?.copyWith(
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                porcentaje,
                style: tema.textTheme.titleSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// RN-95: cuántos productos gana cada tienda.
class _Tiendas extends StatelessWidget {
  const _Tiendas({required this.filas});

  final List<Conteo> filas;

  @override
  Widget build(BuildContext context) {
    if (filas.isEmpty) return _SinDatos(context.t.ponPreciosEnDosTiendas);
    final maximo = filas.first.veces;
    return Column(
      children: [
        for (final (i, f) in filas.indexed)
          BarraHorizontal(
            indice: i,
            icono: Icon(
              Icons.storefront_outlined,
              size: 22,
              color: Theme.of(context).colorScheme.primary,
            ),
            etiqueta: f.nombre,
            valor: context.t.ganaEnProductos(f.veces),
            fraccion: maximo == 0 ? 0 : f.veces / maximo,
          ),
      ],
    );
  }
}

/// RN-96: los productos tachados en más compras.
class _MasComprados extends StatelessWidget {
  const _MasComprados({required this.filas});

  final List<Conteo> filas;

  @override
  Widget build(BuildContext context) {
    if (filas.isEmpty) return _SinDatos(context.t.sinDatosTodavia);
    final tema = Theme.of(context);
    final esquema = tema.colorScheme;
    return Column(
      children: [
        for (final (i, f) in filas.indexed)
          Semantics(
            label: '${i + 1}. ${f.nombre}, ${context.t.nCompras(f.veces)}',
            child: ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: esquema.primary.withValues(alpha: .12),
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${i + 1}',
                        style: tema.textTheme.labelLarge?.copyWith(
                          color: esquema.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        f.nombre,
                        style: tema.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      context.t.nCompras(f.veces),
                      style: tema.textTheme.bodySmall?.copyWith(
                        color: esquema.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// RN-97: una métrica de Pro en la versión gratis: su título con "PRO", sin
/// datos inventados. Al tocarla se abre la hoja de Pro.
class _TarjetaPro extends StatelessWidget {
  const _TarjetaPro({required this.titulo});

  final String titulo;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final esquema = tema.colorScheme;
    return Semantics(
      button: true,
      child: Tarjeta(
        onTap: () => mostrarHojaPro(context, titulo: EstadoPro.tituloPanel),
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
        child: Row(
          children: [
            Icon(Icons.lock_outline_rounded, color: esquema.onSurfaceVariant),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextoConPro(titulo, mostrarPro: true),
                  const SizedBox(height: 2),
                  Text(
                    context.t.verConPro,
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: esquema.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
