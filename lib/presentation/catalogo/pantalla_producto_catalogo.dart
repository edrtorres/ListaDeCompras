import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/dependencias.dart';
import '../../domain/casos_de_uso/casos_catalogo.dart';
import '../../domain/comun/resultado.dart';
import '../../domain/constantes/valores_configurables.dart';
import '../../domain/entidades/producto.dart';
import '../../domain/entidades/tienda.dart';
import '../../domain/reglas/calculo_precios.dart';
import '../../domain/valores/cantidad.dart';
import '../../domain/valores/dinero.dart';
import '../../domain/valores/unidad.dart';
import '../comun/dialogos.dart';
import '../comun/fondo_app.dart';
import '../comun/tarjeta.dart';
import 'dialogo_producto_catalogo.dart';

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

  /// RN-38: editar nombre, categoría y unidad por defecto.
  Future<void> _editarProducto(Producto producto) async {
    final guardado = await editarProductoDelCatalogo(context, producto);
    if (guardado && mounted) {
      await _recargar();
      if (mounted) mostrarAviso(context, 'Producto actualizado');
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
      titulo: 'Borrar producto',
      mensaje:
          'Se borrarán sus precios y su historial. En las compras terminadas '
          'queda su nombre. No se puede deshacer.',
      aceptar: 'Borrar',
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
      mostrarAviso(context, 'Primero crea una tienda');
      return;
    }
    final datos = await showDialog<_DatosPrecio>(
      context: context,
      builder: (_) => _DialogoPrecio(
        tiendas: tiendas,
        unidadDefecto: precio?.unidad ?? producto.unidadDefecto,
        tiendaInicial: precio?.tiendaId,
        montoInicial: precio == null
            ? ''
            : Dinero(precio.montoCentavos).aTextoDeCampo(),
        cantidadInicial: precio == null
            ? Cantidad.uno.formatear()
            : Cantidad(precio.cantidadMilesimas).formatear(),
      ),
    );
    if (datos == null || !mounted) return;
    final resultado = await ref
        .read(casosCatalogoProvider)
        .guardarPrecio(
          productoId: producto.id,
          tiendaId: datos.tiendaId,
          monto: datos.monto,
          cantidad: datos.cantidad,
          unidad: datos.unidad,
        );
    if (!mounted) return;
    switch (resultado) {
      case Exito():
        await _recargar();
        if (mounted) mostrarAviso(context, 'Precio guardado');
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
          title: const Text('Precios'),
          actions: [
            FutureBuilder<Producto?>(
              future: _producto,
              builder: (context, snapshot) {
                final producto = snapshot.data;
                return PopupMenuButton<String>(
                  tooltip: 'Opciones',
                  onSelected: (opcion) {
                    if (producto == null) return;
                    if (opcion == 'editar') _editarProducto(producto);
                    if (opcion == 'borrar') _borrarProducto(producto);
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: 'editar',
                      child: Text('Editar producto'),
                    ),
                    PopupMenuItem(
                      value: 'borrar',
                      child: Text('Borrar producto'),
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
              return const Center(child: Text('Producto no encontrado'));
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
                Text(producto.nombre, style: tema.textTheme.headlineMedium),
                const SizedBox(height: 4),
                Text(
                  '${producto.categoria.etiqueta} · ${producto.unidadDefecto.etiqueta}',
                  style: tema.textTheme.bodyMedium?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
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
                              const Text('Más barato'),
                              Text(
                                desde.tiendaNombre ?? '',
                                style: tema.textTheme.titleMedium,
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${CalculoPrecios.precioDesde(desde, producto.unidadDefecto).formatear(moneda)}'
                          ' / ${producto.unidadDefecto.etiqueta}',
                          style: tema.textTheme.titleLarge?.copyWith(
                            color: tema.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                Text('Precio por tienda', style: tema.textTheme.titleSmall),
                const SizedBox(height: 8),
                if (ordenados.isEmpty)
                  Tarjeta(
                    child: Text(
                      'Aún no hay precios para este producto.',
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
                                            ? 'Precio viejo'
                                            : 'Precio vigente',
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
                            // RN-34: el monto con su presentación.
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  Dinero(ordenados[indice].montoCentavos)
                                      .formatear(moneda),
                                  style: tema.textTheme.titleMedium,
                                ),
                                Text(
                                  Cantidad(ordenados[indice].cantidadMilesimas)
                                      .conUnidad(ordenados[indice].unidad),
                                  style: tema.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
              ],
            );
          },
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: FilledButton.icon(
              onPressed: () async {
                final producto = await _producto;
                if (producto == null || !mounted) return;
                await _editarPrecio(producto: producto, tiendas: tiendas);
              },
              icon: const Icon(Icons.add_rounded),
              label: const Text('Agregar precio'),
            ),
          ),
        ),
      ),
    );
  }
}

final class _DatosPrecio {
  const _DatosPrecio(this.tiendaId, this.monto, this.cantidad, this.unidad);

  final int tiendaId;
  final String monto;
  final String cantidad;
  final Unidad unidad;
}

class _DialogoPrecio extends StatefulWidget {
  const _DialogoPrecio({
    required this.tiendas,
    required this.unidadDefecto,
    this.tiendaInicial,
    this.montoInicial = '',
    this.cantidadInicial = '1',
  });

  final List<Tienda> tiendas;
  final Unidad unidadDefecto;
  final int? tiendaInicial;
  final String montoInicial;
  final String cantidadInicial;

  @override
  State<_DialogoPrecio> createState() => _DialogoPrecioState();
}

class _DialogoPrecioState extends State<_DialogoPrecio> {
  late int _tiendaId =
      widget.tiendaInicial ??
      (widget.tiendas.isEmpty ? 0 : widget.tiendas.first.id);
  late final _monto = TextEditingController(text: widget.montoInicial);
  late final _cantidad = TextEditingController(text: widget.cantidadInicial);
  late Unidad _unidad = widget.unidadDefecto;

  @override
  void dispose() {
    _monto.dispose();
    _cantidad.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Precio'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<int>(
              initialValue: _tiendaId,
              decoration: const InputDecoration(labelText: 'Tienda'),
              items: [
                for (final tienda in widget.tiendas)
                  DropdownMenuItem(
                    value: tienda.id,
                    child: Text(tienda.nombre),
                  ),
              ],
              onChanged: (valor) =>
                  setState(() => _tiendaId = valor ?? _tiendaId),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _monto,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(labelText: 'Monto total'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _cantidad,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(labelText: 'Presentación'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<Unidad>(
              initialValue: _unidad,
              decoration: const InputDecoration(labelText: 'Unidad'),
              items: [
                for (final unidad in Unidad.values)
                  DropdownMenuItem(value: unidad, child: Text(unidad.etiqueta)),
              ],
              onChanged: (valor) => setState(() => _unidad = valor ?? _unidad),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(
            context,
            _DatosPrecio(_tiendaId, _monto.text, _cantidad.text, _unidad),
          ),
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
