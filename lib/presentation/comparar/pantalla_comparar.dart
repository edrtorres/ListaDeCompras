import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../comun/espacio_final.dart';
import '../tema/tema_app.dart';
import '../../app/dependencias.dart';
import '../../domain/entidades/comparacion.dart';
import '../../domain/entidades/item_lista.dart';
import '../../domain/entidades/lista.dart';
import '../../domain/reglas/comparador.dart';
import '../../domain/reglas/estado_pro.dart';
import '../../domain/valores/dinero.dart';
import '../../domain/valores/moneda.dart';
import '../comun/fondo_app.dart';
import '../catalogo/pantalla_producto_catalogo.dart';
import '../comun/pro.dart';
import '../comun/tarjeta.dart';
import '../textos/textos_app.dart';

/// RN-40 a RN-47: comparación en un solo lugar o repartida.
class PantallaComparar extends ConsumerStatefulWidget {
  const PantallaComparar({super.key, required this.lista});

  final ListaConItems lista;

  @override
  ConsumerState<PantallaComparar> createState() => _PantallaCompararState();
}

class _PantallaCompararState extends ConsumerState<PantallaComparar> {
  bool _soloPendientes = false;
  bool _repartido = false;
  late Future<ComparacionLista> _comparacion;
  late ListaConItems _lista = widget.lista;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  void _cargar() {
    final productos = _soloPendientes
        ? _lista.items.where((item) => !item.marcado).toList()
        : _lista.items;
    _comparacion = ref.read(casosComparadorProvider).comparar(productos);
  }

  /// Abre otra pantalla (cambiar la unidad o revisar un precio) y, al
  /// volver, compara otra vez con los precios de ese momento.
  Future<void> _abrir(Widget pantalla) async {
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => pantalla));
    if (mounted) setState(_cargar);
  }

  void _seleccionar(bool soloPendientes) {
    setState(() {
      _soloPendientes = soloPendientes;
      _cargar();
    });
  }

  @override
  Widget build(BuildContext context) {
    final moneda = ref.watch(monedaActualProvider);
    // Si la lista cambia (por ejemplo, otra unidad), se compara de nuevo.
    ref.listen(listaProvider(widget.lista.lista.id), (_, siguiente) {
      if (siguiente.value case final lista?) {
        setState(() {
          _lista = lista;
          _cargar();
        });
      }
    });
    final eleccion = Comparador.elecciones(_lista.items);
    final esPro = ref.watch(esProProvider);
    final tema = Theme.of(context);

    return FondoApp(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(context.t.dondeSaleMasBarato)),
        body: ListView(
          padding: EdgeInsets.fromLTRB(
            20,
            8,
            20,
            espacioFinal(context, extra: 28),
          ),
          children: [
            Text(
              _lista.lista.nombre,
              style: tema.textTheme.bodyMedium?.copyWith(
                color: context.coloresApp.textoSuaveSobreFondo,
              ),
            ),
            const SizedBox(height: 12),
            if (eleccion.soloPendientes != null) ...[
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: Text(context.t.todos),
                    selected: !_soloPendientes,
                    onSelected: (_) => _seleccionar(false),
                  ),
                  ChoiceChip(
                    label: Text(context.t.soloPendientes),
                    selected: _soloPendientes,
                    onSelected: (_) => _seleccionar(true),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            // Elegido en lima.
            SegmentedButton<bool>(
              style: SegmentedButton.styleFrom(
                backgroundColor: context.coloresApp.textoSuaveSobreFondo
                    .withValues(alpha: .10),
                foregroundColor: context.coloresApp.textoSobreFondo,
                selectedBackgroundColor: tema.colorScheme.secondary,
                selectedForegroundColor: tema.colorScheme.onSecondary,
                side: BorderSide(
                  color: context.coloresApp.textoSuaveSobreFondo.withValues(
                    alpha: .4,
                  ),
                ),
              ),
              segments: [
                ButtonSegment(
                  value: false,
                  label: Text(context.t.enUnSoloLugar),
                ),
                ButtonSegment(
                  value: true,
                  // RN-73: en gratis se ve con "PRO".
                  label: TextoConPro(
                    context.t.repartido,
                    mostrarPro: !EstadoPro.repartoDisponible(esPro: esPro),
                  ),
                ),
              ],
              selected: {_repartido},
              onSelectionChanged: (seleccion) =>
                  setState(() => _repartido = seleccion.first),
            ),
            const SizedBox(height: 16),
            FutureBuilder<ComparacionLista>(
              future: _comparacion,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }
                if (snapshot.hasError) {
                  return Text(context.t.noSePudoComparar(snapshot.error!));
                }
                final comparacion = snapshot.data!;
                if (!_repartido) {
                  return _UnoSolo(
                    comparacion: comparacion,
                    moneda: moneda,
                    listaId: _lista.lista.id,
                    abrir: _abrir,
                  );
                }
                return _Repartido(
                  comparacion: comparacion,
                  moneda: moneda,
                  esPro: esPro,
                  abrir: _abrir,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _UnoSolo extends StatelessWidget {
  const _UnoSolo({
    required this.comparacion,
    required this.moneda,
    required this.listaId,
    required this.abrir,
  });

  final ComparacionLista comparacion;
  final Moneda moneda;
  final int listaId;
  final Future<void> Function(Widget) abrir;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    if (comparacion.tiendas.isEmpty) {
      return Tarjeta(child: Text(context.t.agregaTiendasYPrecios));
    }
    // RN-42: si ningún producto tiene precio compatible, no se muestran
    // tiendas en L 0.00: solo qué falta y cómo resolverlo.
    if (comparacion.nadaQueComparar) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Tarjeta(child: Text(context.t.ningunProductoConPrecio)),
          const SizedBox(height: 10),
          _SinPrecio(comparacion: comparacion, listaId: listaId, abrir: abrir),
        ],
      );
    }
    final destacada = comparacion.destacada;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (comparacion.ningunaTiendaCompleta) const _AvisoIncompleto(),
        if (comparacion.sinPrecioEnNinguna.isNotEmpty) ...[
          const SizedBox(height: 10),
          _SinPrecio(comparacion: comparacion, listaId: listaId, abrir: abrir),
        ],
        const SizedBox(height: 10),
        for (final resultado in comparacion.tiendas)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Tarjeta(
              conBorde: resultado == comparacion.mejorUnLugar,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (resultado == comparacion.mejorUnLugar)
                    Text(
                      context.t.masBaratoMayus,
                      style: tema.textTheme.labelMedium?.copyWith(
                        color: tema.colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          resultado.tienda.nombre,
                          style: tema.textTheme.titleMedium,
                        ),
                      ),
                      Text(
                        resultado.total.formatear(moneda),
                        style: tema.textTheme.titleLarge,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    resultado.esCompleta
                        ? context.t.nDePrecios(
                            resultado.cantidadPrecios,
                            resultado.totalProductos,
                          )
                        : '${context.t.nDePrecios(resultado.cantidadPrecios, resultado.totalProductos)} · '
                              '${context.t.faltan(resultado.faltantes.map((item) => item.nombre).join(', '))}',
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: resultado.esCompleta
                          ? tema.colorScheme.onSurfaceVariant
                          : tema.colorScheme.error,
                    ),
                  ),
                ],
              ),
            ),
          ),
        // RN-45: precios viejos del resultado que se muestra primero.
        if (destacada != null && destacada.conPrecioViejo.isNotEmpty)
          _PreciosViejos(items: destacada.conPrecioViejo, abrir: abrir),
      ],
    );
  }
}

class _Repartido extends StatelessWidget {
  const _Repartido({
    required this.comparacion,
    required this.moneda,
    required this.esPro,
    required this.abrir,
  });

  final ComparacionLista comparacion;
  final Moneda moneda;
  final bool esPro;
  final Future<void> Function(Widget) abrir;

  @override
  Widget build(BuildContext context) {
    final reparto = comparacion.repartido;
    final tema = Theme.of(context);
    if (reparto == null) {
      return Tarjeta(child: Text(context.t.noHayPreciosParaRepartir));
    }
    final ahorro = reparto.ahorro;

    // RN-73: en gratis se calcula el reparto, pero solo se muestra el ahorro
    // cuando supera `AHORRO_MINIMO_REPARTIR` (es decir, cuando se recomienda).
    if (!EstadoPro.repartoDisponible(esPro: esPro)) {
      return Tarjeta(
        onTap: () => mostrarHojaPro(context, titulo: EstadoPro.tituloReparto),
        child: Text(
          reparto.recomendado && ahorro != null
              ? context.t.repartiendoAhorrarias(ahorro.formatear(moneda))
              : context.t.repartoConPro,
          style: tema.textTheme.titleMedium,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // RN-43: sin tienda completa se muestra, sin recomendarlo y con aviso.
        if (comparacion.ningunaTiendaCompleta) ...[
          const _AvisoIncompleto(),
          const SizedBox(height: 10),
        ],
        Tarjeta(
          conBorde: reparto.recomendado,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                reparto.recomendado
                    ? context.t.recomendado
                    : context.t.noRecomendado,
                style: tema.textTheme.labelMedium?.copyWith(
                  color: reparto.recomendado
                      ? tema.colorScheme.primary
                      : tema.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                context.t.comprandoEn(reparto.tiendas.length),
                style: tema.textTheme.bodySmall,
              ),
              Text(
                reparto.total.formatear(moneda),
                style: tema.textTheme.headlineSmall,
              ),
              if (ahorro != null && ahorro.centavos > 0)
                Text(
                  context.t.menosQueUnLugar(ahorro.formatear(moneda)),
                  style: tema.textTheme.bodyMedium?.copyWith(
                    color: tema.colorScheme.primary,
                  ),
                ),
              if (!reparto.recomendado && ahorro != null)
                Text(context.t.ahorroNoLlega, style: tema.textTheme.bodySmall),
            ],
          ),
        ),
        const SizedBox(height: 10),
        for (final tienda in reparto.tiendas)
          Builder(
            builder: (context) {
              final asignaciones = reparto.asignaciones
                  .where((asignacion) => asignacion.tienda.id == tienda.id)
                  .toList();
              final total = asignaciones.fold(
                Dinero.cero,
                (suma, asignacion) => suma + asignacion.costo,
              );
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Tarjeta(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              tienda.nombre,
                              style: tema.textTheme.titleMedium,
                            ),
                          ),
                          Text(total.formatear(moneda)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        asignaciones
                            .map((asignacion) => asignacion.item.nombre)
                            .join(', '),
                        style: tema.textTheme.bodyMedium?.copyWith(
                          color: tema.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        if (reparto.conPrecioViejo.isNotEmpty)
          _PreciosViejos(items: reparto.conPrecioViejo, abrir: abrir),
      ],
    );
  }
}

class _AvisoIncompleto extends StatelessWidget {
  const _AvisoIncompleto();

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Tarjeta(
      child: Text(
        context.t.ningunaTiendaCompleta,
        style: tema.textTheme.titleSmall?.copyWith(
          color: tema.colorScheme.error,
        ),
      ),
    );
  }
}

/// RN-45: cuántos precios viejos usa el resultado, con acceso a revisarlos.
class _PreciosViejos extends StatelessWidget {
  const _PreciosViejos({required this.items, required this.abrir});

  final List<ItemLista> items;
  final Future<void> Function(Widget) abrir;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Tarjeta(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.t.preciosViejosUsados(items.length),
            style: tema.textTheme.bodyMedium,
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            children: [
              for (final item in items)
                if (item.productoId case final id?)
                  ActionChip(
                    label: Text(item.nombre),
                    onPressed: () =>
                        abrir(PantallaProductoCatalogo(productoId: id)),
                  ),
            ],
          ),
        ],
      ),
    );
  }
}

/// RN-42: productos sin precio en ninguna tienda.
class _SinPrecio extends StatelessWidget {
  const _SinPrecio({
    required this.comparacion,
    required this.listaId,
    required this.abrir,
  });

  final ComparacionLista comparacion;
  final int listaId;
  final Future<void> Function(Widget) abrir;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final sinAviso = comparacion.sinPrecioEnNinguna;
    return Tarjeta(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.t.sinPrecioEnNinguna, style: tema.textTheme.titleSmall),
          if (sinAviso.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(sinAviso.map((item) => item.nombre).join(', ')),
          ],
        ],
      ),
    );
  }
}
