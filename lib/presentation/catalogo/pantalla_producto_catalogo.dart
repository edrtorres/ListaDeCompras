import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../tema/tema_app.dart';
import '../../app/dependencias.dart';
import '../../domain/casos_de_uso/casos_catalogo.dart';
import '../../domain/comun/resultado.dart';
import '../../domain/constantes/valores_configurables.dart';
import '../../domain/entidades/producto.dart';
import '../../domain/entidades/tienda.dart';
import '../../domain/reglas/calculo_precios.dart';
import '../../domain/reglas/guia.dart';
import '../../domain/valores/dinero.dart';
import '../comun/boton_mas.dart';
import '../comun/boton_icono.dart';
import '../comun/dialogos.dart';
import '../comun/fondo_app.dart';
import '../comun/tarjeta.dart';
import '../guia/control_guia.dart';
import '../guia/marca_guia.dart';
import 'dialogo_producto_catalogo.dart';
import '../textos/textos_app.dart';

/// RN-31 a RN-38: precios vigentes de un producto por tienda; desde aquí
/// también se edita (RN-38) o se borra (RN-37) el producto.
class PantallaProductoCatalogo extends ConsumerStatefulWidget {
  const PantallaProductoCatalogo({required this.productoId, super.key});

  final int productoId;

  @override
  ConsumerState<PantallaProductoCatalogo> createState() =>
      _PantallaProductoCatalogoState();
}

class _PantallaProductoCatalogoState
    extends ConsumerState<PantallaProductoCatalogo> {
  late Future<Producto?> _producto;
  late Future<List<PrecioCatalogo>> _precios;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  void _cargar() {
    final repo = ref.read(repositorioCatalogoProvider);
    _producto = repo.producto(widget.productoId);
    _precios = repo.preciosDe(widget.productoId);
  }

  Future<void> _recargar() async {
    setState(_cargar);
  }

  /// RN-38: editar nombre, categoría y presentación.
  Future<void> _editarProducto(Producto producto) async {
    final guardado = await editarProductoDelCatalogo(context, producto);
    if (guardado && mounted) {
      await _recargar();
      if (mounted) mostrarAviso(context, context.t.productoActualizado);
    }
  }

  /// RN-37: primero revisa si está en listas activas; si no, pide
  /// confirmación y lo borra.
  Future<void> _borrarProducto(Producto producto) async {
    final casos = ref.read(casosCatalogoProvider);
    final listas = await casos.listasQueImpidenBorrar(producto.id);
    if (!mounted) return;
    if (listas.isNotEmpty) {
      mostrarAviso(context, CasosCatalogo.avisoProductoEnListas(listas));
      return;
    }
    final confirmarEliminar = await confirmar(
      context,
      titulo: context.t.borrarProducto,
      mensaje: context.t.seBorranPreciosProducto,
      aceptar: context.t.borrar,
      peligro: true,
    );
    if (!confirmarEliminar || !mounted) return;
    final resultado = await ref
        .read(casosCatalogoProvider)
        .borrarProducto(producto.id);
    if (!mounted) return;
    switch (resultado) {
      case Exito():
        Navigator.of(context).pop();
      case Fallo(:final mensaje):
        mostrarAviso(context, mensaje);
    }
  }

  Future<void> _editarPrecio({
    required Producto producto,
    required List<Tienda> tiendas,
    PrecioCatalogo? precio,
  }) async {
    if (tiendas.isEmpty) {
      mostrarAviso(context, context.t.primeroCreaTienda);
      return;
    }
    final datos = await mostrarHoja<_DatosPrecio>(
      context,
      builder: (_) => _DialogoPrecio(
        tiendas: tiendas,
        presentacion: producto.textoPresentacion,
        simbolo: ref.read(monedaActualProvider).simbolo,
        tiendaInicial: precio?.tiendaId,
        montoInicial: precio == null
            ? ''
            : Dinero(precio.montoCentavos).aTextoDeCampo(),
      ),
    );
    if (datos == null || !mounted) return;
    final resultado = await ref
        .read(casosCatalogoProvider)
        .guardarPrecio(
          productoId: producto.id,
          tiendaId: datos.tiendaId,
          monto: datos.monto,
        );
    if (!mounted) return;
    switch (resultado) {
      case Exito():
        ref.read(controlGuiaProvider).avisar(EventoGuia.precioGuardado);
        await _recargar();
        if (mounted) mostrarAviso(context, context.t.precioGuardado);
      case Fallo(:final mensaje):
        mostrarAviso(context, mensaje);
    }
  }

  @override
  Widget build(BuildContext context) {
    // RN-72: solo las tiendas activas reciben precios nuevos.
    final tiendas = [
      for (final t in ref.watch(tiendasProvider).value ?? const <Tienda>[])
        if (t.activa) t,
    ];
    final diasViejo =
        ref.watch(diasPrecioViejoProvider).value ??
        ValoresConfigurables.diasPrecioViejo;
    final ahora = DateTime.now();
    final moneda = ref.watch(monedaActualProvider);
    final tema = Theme.of(context);

    return FondoApp(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          leading: const MarcaGuia(
            objetivo: ObjetivoGuia.volverPrecios,
            child: BackButton(),
          ),
          title: Text(context.t.precios),
          actions: [
            const BotonGuia(recorrido: RecorridoGuia.precios),
            FutureBuilder<Producto?>(
              future: _producto,
              builder: (context, snapshot) {
                final producto = snapshot.data;
                return PopupMenuButton<String>(
                  tooltip: context.t.opciones,
                  onSelected: (opcion) {
                    if (producto == null) return;
                    if (opcion == 'editar') _editarProducto(producto);
                    if (opcion == 'borrar') _borrarProducto(producto);
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'editar',
                      child: Text(context.t.editarProducto),
                    ),
                    PopupMenuItem(
                      value: 'borrar',
                      child: Text(context.t.borrarProducto),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
        body: FutureBuilder<(Producto?, List<PrecioCatalogo>)>(
          future: Future.wait([_producto, _precios]).then(
            (datos) =>
                (datos[0] as Producto?, datos[1] as List<PrecioCatalogo>),
          ),
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            final producto = snapshot.data?.$1;
            final precios = snapshot.data?.$2 ?? const <PrecioCatalogo>[];
            if (producto == null) {
              return Center(child: Text(context.t.productoNoEncontrado));
            }

            final desde = CalculoPrecios.desdeCatalogo(
              precios,
              producto.unidadDefecto,
            );
            final ordenados = CalculoPrecios.ordenarParaCatalogo(
              precios,
              producto.unidadDefecto,
            );

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
              children: [
                Text(
                  producto.nombre,
                  style: tema.textTheme.headlineMedium?.copyWith(
                    color: context.coloresApp.textoSobreFondo,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${producto.categoria.etiqueta} · '
                  '${producto.textoPresentacion}',
                  style: tema.textTheme.bodyMedium?.copyWith(
                    color: context.coloresApp.textoSuaveSobreFondo,
                  ),
                ),
                if (desde != null) ...[
                  const SizedBox(height: 16),
                  Tarjeta(
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(context.t.masBarato),
                              Text(
                                desde.tiendaNombre ?? '',
                                style: tema.textTheme.titleMedium,
                              ),
                            ],
                          ),
                        ),
                        // RN-34 y RN-36: por la presentación del producto.
                        Text(
                          '${Dinero(desde.montoCentavos).formatear(moneda)}'
                          ' / ${producto.textoPresentacion}',
                          style: tema.textTheme.titleLarge?.copyWith(
                            color: tema.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                Text(
                  context.t.precioPorTienda,
                  style: tema.textTheme.titleSmall?.copyWith(
                    color: context.coloresApp.textoSuaveSobreFondo,
                  ),
                ),
                const SizedBox(height: 8),
                if (ordenados.isEmpty)
                  Tarjeta(
                    child: Text(
                      context.t.aunNoHayPrecios,
                      style: tema.textTheme.bodyMedium,
                    ),
                  )
                else
                  for (var indice = 0; indice < ordenados.length; indice++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Tarjeta(
                        onTap: () => _editarPrecio(
                          producto: producto,
                          tiendas: tiendas,
                          precio: ordenados[indice],
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(child: Text('${indice + 1}')),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(ordenados[indice].tiendaNombre ?? ''),
                                  Builder(
                                    builder: (context) {
                                      // RN-33 con el ajuste del usuario.
                                      final viejo =
                                          CalculoPrecios.precioEsViejo(
                                            ordenados[indice].fecha,
                                            ahora,
                                            dias: diasViejo,
                                          );
                                      return Text(
                                        viejo
                                            ? context.t.precioViejo
                                            : context.t.precioVigente,
                                        style: tema.textTheme.bodySmall
                                            ?.copyWith(
                                              color: viejo
                                                  ? tema.colorScheme.error
                                                  : tema
                                                        .colorScheme
                                                        .onSurfaceVariant,
                                            ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                            // RN-34: el monto, por la presentación del
                            // producto (la misma para todas las tiendas).
                            Text(
                              Dinero(ordenados[indice].montoCentavos)
                                  .formatear(moneda),
                              style: tema.textTheme.titleMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
              ],
            );
          },
        ),
        // Solo "+" (Edwin, 2026-12-21: nada de botones con texto).
        floatingActionButton: MarcaGuia(
          objetivo: ObjetivoGuia.masPrecio,
          child: BotonMas(
            tooltip: context.t.agregarPrecio,
            onPressed: () async {
              final producto = await _producto;
              if (producto == null || !mounted) return;
              await _editarPrecio(producto: producto, tiendas: tiendas);
            },
          ),
        ),
      ),
    );
  }
}

final class _DatosPrecio {
  const _DatosPrecio(this.tiendaId, this.monto);

  final int tiendaId;
  final String monto;
}

/// RN-34: la hoja del precio pide solo la tienda y el monto; la
/// presentación es la del producto y se muestra como referencia.
class _DialogoPrecio extends StatefulWidget {
  const _DialogoPrecio({
    required this.tiendas,
    required this.presentacion,
    required this.simbolo,
    this.tiendaInicial,
    this.montoInicial = '',
  });

  final List<Tienda> tiendas;
  final String presentacion;
  final String simbolo;
  final int? tiendaInicial;
  final String montoInicial;

  @override
  State<_DialogoPrecio> createState() => _DialogoPrecioState();
}

class _DialogoPrecioState extends State<_DialogoPrecio> {
  late int _tiendaId =
      widget.tiendaInicial ??
      (widget.tiendas.isEmpty ? 0 : widget.tiendas.first.id);
  late final _monto = TextEditingController(text: widget.montoInicial);

  @override
  void dispose() {
    _monto.dispose();
    super.dispose();
  }

  void _guardar() =>
      Navigator.pop(context, _DatosPrecio(_tiendaId, _monto.text));

  @override
  Widget build(BuildContext context) {
    return HojaFormulario(
      objetivoGuia: ObjetivoGuia.hojaPrecio,
      title: Text(context.t.precio),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<int>(
            initialValue: _tiendaId,
            decoration: InputDecoration(labelText: context.t.tienda),
            items: [
              for (final tienda in widget.tiendas)
                DropdownMenuItem(value: tienda.id, child: Text(tienda.nombre)),
            ],
            onChanged: (valor) =>
                setState(() => _tiendaId = valor ?? _tiendaId),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _monto,
            autofocus: widget.montoInicial.isEmpty,
            keyboardType: tecladoMonto,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _guardar(),
            decoration: InputDecoration(
              labelText: context.t.precio,
              prefixText: '${widget.simbolo} ',
              hintText: '0.00',
              // "por 1 lb": la presentación del producto (RN-34).
              suffixText: 'por ${widget.presentacion}',
            ),
          ),
        ],
      ),
      actions: [
        BotonIcono.cancelar(context),
        BotonIcono(
          icono: Icons.check_rounded,
          etiqueta: context.t.guardar,
          onPressed: _guardar,
        ),
      ],
    );
  }
}
