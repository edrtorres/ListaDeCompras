import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../comun/boton_icono.dart';
import '../comun/espacio_final.dart';
import '../tema/tema_app.dart';
import '../../app/dependencias.dart';
import '../../domain/casos_de_uso/casos_listas.dart';
import '../../domain/comun/resultado.dart';
import '../../domain/entidades/item_lista.dart';
import '../../domain/entidades/producto.dart';
import '../../domain/reglas/busqueda_catalogo.dart';
import '../../domain/reglas/guia.dart';
import '../catalogo/dialogo_producto_catalogo.dart';
import '../comun/boton_flotante.dart';
import '../comun/dialogos.dart';
import '../comun/estado_vacio.dart';
import '../comun/fondo_app.dart';
import '../comun/tarjeta.dart';
import '../guia/marca_guia.dart';
import '../tema/fuentes.dart';
import '../textos/textos_app.dart';

/// RN-27 y RN-29: agregado rápido. El buscador del catálogo queda abierto;
/// tocar un producto lo agrega con cantidad 1 en su unidad por defecto y,
/// si ya está, se ajusta con − y + en la misma fila. "Listo" vuelve a la
/// lista. En una lista no se crean productos: si no está, se ofrece crearlo
/// en el catálogo.
class PantallaAgregar extends ConsumerStatefulWidget {
  const PantallaAgregar({super.key, required this.listaId});

  final int listaId;

  @override
  ConsumerState<PantallaAgregar> createState() => _PantallaAgregarState();
}

class _PantallaAgregarState extends ConsumerState<PantallaAgregar> {
  final _busqueda = TextEditingController();

  late final Future<List<Producto>> _sugerencias = ref
      .read(casosListasProvider)
      .sugerencias(widget.listaId);

  @override
  void dispose() {
    _busqueda.dispose();
    super.dispose();
  }

  CasosListas get _casos => ref.read(casosListasProvider);

  Future<void> _agregar(Producto producto) async {
    HapticFeedback.selectionClick();
    final r = await _casos.agregarRapido(widget.listaId, producto.id);
    if (r case Fallo(:final mensaje) when mounted) {
      mostrarAviso(context, mensaje);
    }
  }

  Future<void> _ajustar(ItemLista item, {required bool sube}) async {
    HapticFeedback.selectionClick();
    final r = await _casos.ajustarCantidad(item.id, sube: sube);
    if (r case Fallo(:final mensaje) when mounted) {
      mostrarAviso(context, mensaje);
    }
  }

  /// RN-29: crea el producto en el catálogo con el nombre buscado y lo
  /// agrega a la lista.
  Future<void> _crearEnCatalogo() async {
    final id = await crearProductoEnCatalogo(context, nombre: _busqueda.text);
    if (id == null || !mounted) return;
    final producto = await ref.read(casosCatalogoProvider).producto(id);
    if (producto == null || !mounted) return;
    _busqueda.clear();
    setState(() {});
    await _agregar(producto);
  }

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final lista = ref.watch(listaProvider(widget.listaId)).value;
    final catalogo = ref.watch(productosCatalogoProvider).value;
    final items = lista?.items ?? const <ItemLista>[];
    // RN-24: un producto puede estar en varias filas (otra unidad); el
    // buscador ajusta la primera.
    final enLista = <int, ItemLista>{};
    for (final item in items) {
      final id = item.productoId;
      if (id != null) enLista.putIfAbsent(id, () => item);
    }
    final texto = _busqueda.text.trim();
    final encontrados = catalogo == null
        ? const <Producto>[]
        : BusquedaCatalogo.filtrar(catalogo, texto);
    final ofrecerCrear =
        catalogo != null &&
        texto.isNotEmpty &&
        !BusquedaCatalogo.existe(catalogo, texto);

    return FondoApp(
      child: Scaffold(
        floatingActionButton: MarcaGuia(
          objetivo: ObjetivoGuia.botonListo,
          child: BotonFlotante(
            etiqueta: context.t.listo,
            icono: Icons.check_rounded,
            contador: items.isEmpty ? null : items.length,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 4, 20, 0),
                child: Row(
                  children: [
                    BackButton(color: context.coloresApp.textoSobreFondo),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          lista?.lista.nombre ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: Fuentes.titulos,
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: context.coloresApp.textoSobreFondo,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: SearchBar(
                  controller: _busqueda,
                  autoFocus: true,
                  hintText: context.t.buscarEnCatalogo,
                  textCapitalization: TextCapitalization.sentences,
                  leading: const Icon(Icons.search_rounded),
                  trailing: [
                    if (texto.isNotEmpty)
                      IconButton(
                        tooltip: context.t.borrarBusqueda,
                        onPressed: () => setState(_busqueda.clear),
                        icon: const Icon(Icons.close_rounded),
                      ),
                  ],
                  onChanged: (_) => setState(() {}),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    8,
                    16,
                    espacioFinal(context),
                  ),
                  children: [
                    if (texto.isEmpty)
                      _Frecuentes(
                        futuro: _sugerencias,
                        enLista: enLista.keys.toSet(),
                        onElegir: _agregar,
                      ),
                    if (catalogo != null && encontrados.isEmpty)
                      EstadoVacio(
                        icono: Icons.inventory_2_outlined,
                        titulo: CasosListas.avisoNoEnCatalogo,
                        mensaje: catalogo.isEmpty
                            ? context.t.creaTusProductos
                            : context.t.crealoParaAgregar,
                        accion: BotonIcono(
                          icono: Icons.add_rounded,
                          etiqueta: context.t.crearEnCatalogo,
                          onPressed: _crearEnCatalogo,
                        ),
                      )
                    else if (encontrados.isNotEmpty)
                      Tarjeta(
                        padding: EdgeInsets.zero,
                        radio: 22,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(22),
                          child: Column(
                            children: [
                              for (final (i, producto)
                                  in encontrados.indexed) ...[
                                if (i > 0)
                                  Divider(
                                    height: 1,
                                    indent: 18,
                                    color: esquema.outlineVariant,
                                  ),
                                _marcarPrimero(
                                  i,
                                  _FilaBuscador(
                                    producto: producto,
                                    item: enLista[producto.id],
                                    onAgregar: () => _agregar(producto),
                                    onAjustar: (item, sube) =>
                                        _ajustar(item, sube: sube),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    if (ofrecerCrear && encontrados.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Center(
                          child: BotonIcono(
                            icono: Icons.add_rounded,
                            etiqueta: context.t.crearTextoEnCatalogo(texto),
                            estilo: EstiloBoton.secundario,
                            onPressed: _crearEnCatalogo,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Un producto del catálogo en el buscador: "+" si no está en la lista, o
/// − cantidad + si ya está (RN-29).
class _FilaBuscador extends StatelessWidget {
  const _FilaBuscador({
    required this.producto,
    required this.item,
    required this.onAgregar,
    required this.onAjustar,
  });

  final Producto producto;
  final ItemLista? item;
  final VoidCallback onAgregar;
  final void Function(ItemLista item, bool sube) onAjustar;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final item = this.item;
    final agregado = item != null;
    return AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 200),
      color: agregado
          ? esquema.secondary.withValues(alpha: .16)
          : Colors.transparent,
      child: InkWell(
        onTap: agregado ? null : onAgregar,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 10, 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      producto.nombre,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      producto.categoria.etiqueta,
                      style: TextStyle(
                        fontSize: 13,
                        color: esquema.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              AnimatedSwitcher(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 200),
                transitionBuilder: (hijo, animacion) =>
                    ScaleTransition(scale: animacion, child: hijo),
                child: agregado
                    ? _Ajuste(
                        key: const ValueKey('ajuste'),
                        nombre: producto.nombre,
                        texto: item.cantidad.conUnidad(item.unidad),
                        onMenos: () => onAjustar(item, false),
                        onMas: () => onAjustar(item, true),
                      )
                    : IconButton.filled(
                        key: const ValueKey('agregar'),
                        tooltip: 'Agregar ${producto.nombre}',
                        style: IconButton.styleFrom(
                          minimumSize: const Size(48, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: onAgregar,
                        icon: const Icon(Icons.add_rounded),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Ajuste extends StatelessWidget {
  const _Ajuste({
    super.key,
    required this.nombre,
    required this.texto,
    required this.onMenos,
    required this.onMas,
  });

  final String nombre;
  final String texto;
  final VoidCallback onMenos;
  final VoidCallback onMas;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: esquema.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: esquema.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: context.t.menosDe(nombre),
            color: esquema.primary,
            onPressed: onMenos,
            icon: const Icon(Icons.remove_rounded),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 52),
            child: Text(
              texto,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
          ),
          IconButton(
            tooltip: context.t.masDe(nombre),
            color: esquema.primary,
            onPressed: onMas,
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
    );
  }
}

/// RN-27: "Compras frecuentes". Las que ya están en la lista llevan ✓.
class _Frecuentes extends StatelessWidget {
  const _Frecuentes({
    required this.futuro,
    required this.enLista,
    required this.onElegir,
  });

  final Future<List<Producto>> futuro;
  final Set<int> enLista;
  final ValueChanged<Producto> onElegir;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Producto>>(
      future: futuro,
      builder: (context, foto) {
        final productos = foto.data ?? const [];
        if (productos.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 8),
                child: Text(
                  context.t.comprasFrecuentes,
                  style: TextStyle(
                    fontSize: 13,
                    color: context.coloresApp.textoSuaveSobreFondo,
                  ),
                ),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final p in productos)
                    FilterChip(
                      label: Text(p.nombre),
                      selected: enLista.contains(p.id),
                      showCheckmark: true,
                      onSelected: (_) {
                        if (!enLista.contains(p.id)) onElegir(p);
                      },
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

/// RN-17: la guía señala el primer producto del buscador.
Widget _marcarPrimero(int indice, Widget fila) => indice == 0
    ? MarcaGuia(objetivo: ObjetivoGuia.productoBuscador, child: fila)
    : fila;
