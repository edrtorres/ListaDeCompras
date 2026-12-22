import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../comun/espacio_final.dart';
import '../tema/tema_app.dart';
import '../../app/dependencias.dart';
import '../../domain/comun/resultado.dart';
import '../../domain/constantes/valores_configurables.dart';
import '../../domain/entidades/tienda.dart';
import '../../domain/reglas/busqueda_catalogo.dart';
import '../../domain/valores/categoria.dart';
import '../../domain/valores/nombre.dart';
import '../../domain/reglas/estado_pro.dart';
import '../../domain/reglas/guia.dart';
import '../../domain/casos_de_uso/casos_catalogo.dart';
import '../../domain/entidades/producto.dart';
import '../comun/borrar_deslizando.dart';
import '../comun/boton_icono.dart';
import '../comun/dialogos.dart';
import '../comun/pro.dart';
import '../comun/encabezado.dart';
import '../comun/entrada_animada.dart';
import '../comun/estado_vacio.dart';
import '../comun/fondo_app.dart';
import '../comun/tarjeta.dart';
import '../comun/icono_categoria.dart';
import '../guia/control_guia.dart';
import '../guia/marca_guia.dart';
import 'dialogo_producto_catalogo.dart';
import 'pantalla_producto_catalogo.dart';
import '../textos/textos_app.dart';

/// RN-30 a RN-37: catálogo de productos y tiendas.
class PantallaCatalogo extends ConsumerStatefulWidget {
  const PantallaCatalogo({super.key});

  @override
  ConsumerState<PantallaCatalogo> createState() => _PantallaCatalogoState();
}

class _PantallaCatalogoState extends ConsumerState<PantallaCatalogo> {
  String _busqueda = '';
  Categoria? _categoria;

  Future<void> _nuevaTienda() => crearTiendaNueva(context, ref);

  static String _clave(Producto producto) => 'producto-${producto.id}';

  /// RN-37: un producto que está en una lista activa no se borra: la fila
  /// vuelve a su lugar y se dice en qué listas está.
  Future<bool> _puedeBorrar(Producto producto) async {
    final listas = await ref
        .read(casosCatalogoProvider)
        .listasQueImpidenBorrar(producto.id);
    if (listas.isEmpty) return true;
    if (mounted) {
      mostrarAviso(context, CasosCatalogo.avisoProductoEnListas(listas));
    }
    return false;
  }

  /// RN-37: borra el producto (con sus precios) después del tiempo de
  /// "Deshacer".
  void _borrar(Producto producto) {
    final pendientes = ref.read(borradosPendientesProvider.notifier);
    final casos = ref.read(casosCatalogoProvider);
    final clave = _clave(producto);
    pendientes.programar(clave, () => casos.borrarProducto(producto.id));
    mostrarDeshacer(
      context,
      texto: context.t.productoBorrado(producto.nombre),
      onDeshacer: () => pendientes.deshacer(clave),
    );
  }

  /// RN-72: en la versión gratis el usuario elige qué tiendas quedan
  /// activas (hasta `MAX_TIENDAS_GRATIS`); las inactivas conservan sus
  /// precios pero no entran en el "desde", los estimados ni el comparador.
  Future<void> _cambiarActiva(Tienda tienda, bool activa) async {
    final resultado = await ref
        .read(casosCatalogoProvider)
        .cambiarTiendaActiva(
          tienda.id,
          activa: activa,
          esPro: ref.read(esProProvider),
        );
    if (resultado case Fallo(:final mensaje) when mounted) {
      mostrarAviso(context, mensaje);
    }
  }

  /// RN-30: cambiar el nombre de una tienda.
  Future<void> _renombrarTienda(BuildContext contexto, Tienda tienda) async {
    final casos = ref.read(casosCatalogoProvider);
    final nombre = await pedirTexto(
      contexto,
      titulo: context.t.cambiarNombre,
      etiqueta: context.t.nombreDeLaTienda,
      inicial: tienda.nombre,
      aceptar: context.t.guardar,
      largoMaximo: ValoresConfigurables.largoNombreTienda,
      validar: (texto) => switch (Nombre.validarTienda(texto)) {
        Fallo(:final mensaje) => mensaje,
        Exito() => null,
      },
    );
    if (nombre == null) return;
    final resultado = await casos.renombrarTienda(tienda.id, nombre);
    if (resultado case Fallo(:final mensaje) when contexto.mounted) {
      mostrarAviso(contexto, mensaje);
    }
  }

  Future<void> _gestionarTiendas() async {
    await mostrarHoja<void>(
      context,
      builder: (dialogContext) => Consumer(
        builder: (context, ref, _) {
          final tiendas = ref.watch(tiendasProvider).value ?? const <Tienda>[];
          final esPro = ref.watch(esProProvider);
          return _dialogoTiendas(dialogContext, tiendas, esPro: esPro);
        },
      ),
    );
  }

  Widget _dialogoTiendas(
    BuildContext dialogContext,
    List<Tienda> tiendas, {
    required bool esPro,
  }) => HojaFormulario(
    title: Text(context.t.tiendas),
    content: SizedBox(
      width: double.maxFinite,
      child: tiendas.isEmpty
          ? Text(context.t.aunNoHayTiendas)
          : ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: tiendas.length,
              separatorBuilder: (_, _) => const Divider(),
              itemBuilder: (context, indice) {
                final tienda = tiendas[indice];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(tienda.nombre),
                  onTap: () => _renombrarTienda(dialogContext, tienda),
                  subtitle: esPro
                      ? null
                      : Text(
                          tienda.activa ? context.t.activa : context.t.inactiva,
                        ),
                  leading: esPro
                      ? null
                      : Switch(
                          value: tienda.activa,
                          onChanged: (valor) => _cambiarActiva(tienda, valor),
                        ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: context.t.cambiarNombre,
                        onPressed: () =>
                            _renombrarTienda(dialogContext, tienda),
                        icon: const Icon(Icons.edit_outlined),
                      ),
                      IconButton(
                        tooltip: context.t.borrarTienda,
                        onPressed: () async {
                          final borrar = await confirmar(
                            dialogContext,
                            titulo: context.t.borrarTienda,
                            mensaje: context.t.seBorranPreciosTienda,
                            aceptar: context.t.borrar,
                            peligro: true,
                          );
                          if (!borrar || !dialogContext.mounted) return;
                          await ref
                              .read(casosCatalogoProvider)
                              .borrarTienda(tienda.id);
                          if (dialogContext.mounted) {
                            Navigator.pop(dialogContext);
                          }
                        },
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ],
                  ),
                );
              },
            ),
    ),
    actions: [
      BotonIcono(
        icono: Icons.close_rounded,
        etiqueta: context.t.cerrar,
        estilo: EstiloBoton.secundario,
        onPressed: () => Navigator.pop(dialogContext),
      ),
      MarcaGuia(
        objetivo: ObjetivoGuia.nuevaTienda,
        child: BotonIcono(
          icono: Icons.add_rounded,
          etiqueta: context.t.nuevaTienda,
          onPressed: () {
            Navigator.pop(dialogContext);
            _nuevaTienda();
          },
        ),
      ),
    ],
  );

  /// RN-20: crea un producto; con [nombre], ya escrito en el formulario.
  Future<void> _nuevoProducto({String nombre = ''}) async {
    final id = await crearProductoEnCatalogo(context, nombre: nombre);
    if (id != null && mounted) mostrarAviso(context, context.t.productoCreado);
  }

  @override
  Widget build(BuildContext context) {
    final productos = ref.watch(productosCatalogoProvider);
    final tiendas = ref.watch(tiendasProvider);

    return FondoApp(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: tiendas.when(
                  data: (lista) => Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Encabezado(
                          titulo: context.t.catalogo,
                          subtitulo: context.t.productosYTiendas(lista.length),
                        ),
                      ),
                      BotonGuia(
                        recorrido: RecorridoGuia.catalogo,
                        color: context.coloresApp.textoSobreFondo,
                      ),
                      MarcaGuia(
                        objetivo: ObjetivoGuia.botonTiendas,
                        child: IconButton(
                          tooltip: context.t.administrarTiendas,
                          onPressed: _gestionarTiendas,
                          color: context.coloresApp.textoSobreFondo,
                          icon: const Icon(Icons.storefront_outlined),
                        ),
                      ),
                    ],
                  ),
                  loading: () => Encabezado(
                    titulo: context.t.catalogo,
                    subtitulo: context.t.productosYTiendasSolo,
                  ),
                  error: (_, _) => Encabezado(
                    titulo: context.t.catalogo,
                    subtitulo: context.t.productosYTiendasSolo,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: SearchBar(
                  hintText: context.t.buscarProducto,
                  leading: const Icon(Icons.search_rounded),
                  onChanged: (texto) => setState(() => _busqueda = texto),
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(context.t.todos),
                        selected: _categoria == null,
                        onSelected: (_) => setState(() => _categoria = null),
                      ),
                    ),
                    for (final categoria in Categoria.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(categoria.etiqueta),
                          selected: _categoria == categoria,
                          onSelected: (_) =>
                              setState(() => _categoria = categoria),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: productos.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, _) => EstadoVacio(
                    icono: Icons.error_outline,
                    titulo: context.t.noSePudoCargar,
                    mensaje: error.toString(),
                  ),
                  data: (lista) {
                    // RN-37: los que se están borrando ya no se ven.
                    final pendientes = ref.watch(borradosPendientesProvider);
                    final filtrados = BusquedaCatalogo.filtrar(lista, _busqueda)
                        .where(
                          (p) =>
                              (_categoria == null ||
                                  p.categoria == _categoria) &&
                              !pendientes.contains(_clave(p)),
                        )
                        .toList();
                    final buscado = _busqueda.trim();
                    if (filtrados.isEmpty && buscado.isNotEmpty) {
                      return EstadoVacio(
                        icono: Icons.search_off_rounded,
                        titulo: context.t.noEstaEnCatalogo,
                        mensaje: context.t.quieresCrear(buscado),
                        accion: BotonIcono(
                          icono: Icons.add_rounded,
                          etiqueta: context.t.crearProducto,
                          onPressed: () => _nuevoProducto(nombre: buscado),
                        ),
                      );
                    }
                    if (filtrados.isEmpty) {
                      // RN-17: el estado vacío lleva a su paso.
                      return EstadoVacio(
                        icono: Icons.sell_outlined,
                        titulo: context.t.sinProductos,
                        mensaje: context.t.creaAquiTusProductos,
                        accion: BotonIcono(
                          icono: Icons.add_rounded,
                          etiqueta: context.t.crearProducto,
                          onPressed: _nuevoProducto,
                        ),
                      );
                    }
                    return ListView.separated(
                      padding: EdgeInsets.fromLTRB(
                        20,
                        12,
                        20,
                        espacioFinal(context),
                      ),
                      itemCount: filtrados.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, indice) {
                        final producto = filtrados[indice];
                        final tarjeta = EntradaAnimada(
                          retraso: EntradaAnimada.escalonado(indice),
                          // RN-37: deslizar hacia la izquierda borra, con
                          // "Deshacer"; si está en una lista activa, vuelve.
                          child: DeslizarParaBorrar(
                            key: ValueKey('borrar-producto-${producto.id}'),
                            etiqueta: context.t.borrar,
                            radio: 24,
                            puedeBorrar: () => _puedeBorrar(producto),
                            onBorrar: () => _borrar(producto),
                            child: Tarjeta(
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => PantallaProductoCatalogo(
                                    productoId: producto.id,
                                  ),
                                ),
                              ),
                              padding: const EdgeInsets.fromLTRB(
                                12,
                                12,
                                10,
                                12,
                              ),
                              child: Row(
                                children: [
                                  InsigniaCategoria(
                                    categoria: producto.categoria,
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          producto.nombre,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          producto.categoria.etiqueta,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .onSurfaceVariant,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                        // RN-17: la guía señala el primero.
                        return indice == 0
                            ? MarcaGuia(
                                objetivo: ObjetivoGuia.productoCatalogo,
                                child: tarjeta,
                              )
                            : tarjeta;
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// RN-30 y RN-71: pide el nombre y crea una tienda. Con el límite lleno
/// muestra la hoja de Pro en lugar del formulario. Devuelve true si se creó.
Future<bool> crearTiendaNueva(BuildContext context, WidgetRef ref) async {
  final puede = await ref
      .read(casosCatalogoProvider)
      .puedeCrearTienda(esPro: ref.read(esProProvider));
  if (!context.mounted) return false;
  if (!puede) {
    await mostrarHojaPro(context, titulo: EstadoPro.tituloTiendas);
    return false;
  }
  final nombre = await pedirTexto(
    context,
    titulo: context.t.nuevaTienda,
    etiqueta: context.t.nombreDeLaTienda,
    aceptar: context.t.crear,
    largoMaximo: ValoresConfigurables.largoNombreTienda,
    objetivoGuia: ObjetivoGuia.hojaTienda,
    validar: (texto) => switch (Nombre.validarTienda(texto)) {
      Fallo(:final mensaje) => mensaje,
      Exito() => null,
    },
  );
  if (nombre == null || !context.mounted) return false;
  final resultado = await ref
      .read(casosCatalogoProvider)
      .crearTienda(nombre, esPro: ref.read(esProProvider));
  if (!context.mounted) return false;
  switch (resultado) {
    case Exito():
      ref.read(controlGuiaProvider).avisar(EventoGuia.tiendaCreada);
      mostrarAviso(context, context.t.tiendaCreada);
      return true;
    case Fallo(:final mensaje):
      mostrarAviso(context, mensaje);
      return false;
  }
}
