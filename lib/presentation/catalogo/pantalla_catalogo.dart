import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/dependencias.dart';
import '../../domain/comun/resultado.dart';
import '../../domain/constantes/valores_configurables.dart';
import '../../domain/entidades/tienda.dart';
import '../../domain/valores/categoria.dart';
import '../../domain/valores/nombre.dart';
import '../../domain/valores/unidad.dart';
import '../comun/boton_principal.dart';
import '../comun/dialogos.dart';
import '../comun/encabezado.dart';
import '../comun/entrada_animada.dart';
import '../comun/estado_vacio.dart';
import '../comun/fondo_app.dart';
import '../comun/tarjeta.dart';
import 'pantalla_producto_catalogo.dart';

/// RN-30 a RN-37: catálogo de productos y tiendas.
class PantallaCatalogo extends ConsumerStatefulWidget {
  const PantallaCatalogo({super.key});

  @override
  ConsumerState<PantallaCatalogo> createState() => _PantallaCatalogoState();
}

class _PantallaCatalogoState extends ConsumerState<PantallaCatalogo> {
  String _busqueda = '';
  Categoria? _categoria;

  Future<void> _nuevaTienda() async {
    final nombre = await pedirTexto(
      context,
      titulo: 'Nueva tienda',
      etiqueta: 'Nombre de la tienda',
      aceptar: 'Crear',
      largoMaximo: ValoresConfigurables.largoNombreTienda,
      validar: (texto) => switch (Nombre.validarTienda(texto)) {
        Fallo(:final mensaje) => mensaje,
        Exito() => null,
      },
    );
    if (nombre == null || !mounted) return;
    final resultado = await ref
        .read(casosCatalogoProvider)
        .crearTienda(nombre, esPro: ref.read(esProProvider));
    if (!mounted) return;
    switch (resultado) {
      case Exito():
        mostrarAviso(context, 'Tienda creada');
      case Fallo(:final mensaje):
        mostrarAviso(context, mensaje);
    }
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

  Future<void> _gestionarTiendas() async {
    await showDialog<void>(
      context: context,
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
  }) => AlertDialog(
    title: const Text('Tiendas'),
    content: SizedBox(
      width: double.maxFinite,
      child: tiendas.isEmpty
          ? const Text('Aún no hay tiendas.')
          : ListView.separated(
              shrinkWrap: true,
              itemCount: tiendas.length,
              separatorBuilder: (_, _) => const Divider(),
              itemBuilder: (context, indice) {
                final tienda = tiendas[indice];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(tienda.nombre),
                  subtitle: esPro
                      ? null
                      : Text(tienda.activa ? 'Activa' : 'Inactiva'),
                  leading: esPro
                      ? null
                      : Switch(
                          value: tienda.activa,
                          onChanged: (valor) => _cambiarActiva(tienda, valor),
                        ),
                  trailing: IconButton(
                    tooltip: 'Borrar tienda',
                    onPressed: () async {
                      final borrar = await confirmar(
                        dialogContext,
                        titulo: 'Borrar tienda',
                        mensaje:
                            'Se borrarán sus precios vigentes e historial.',
                        aceptar: 'Borrar',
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
                );
              },
            ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(dialogContext),
        child: const Text('Cerrar'),
      ),
      FilledButton(
        onPressed: () {
          Navigator.pop(dialogContext);
          _nuevaTienda();
        },
        child: const Text('Nueva tienda'),
      ),
    ],
  );

  Future<void> _nuevoProducto() async {
    final datos = await showDialog<_DatosNuevoProducto>(
      context: context,
      builder: (_) => const _DialogoNuevoProducto(),
    );
    if (datos == null || !mounted) return;
    final resultado = await ref
        .read(casosCatalogoProvider)
        .crearProducto(
          nombre: datos.nombre,
          categoria: datos.categoria,
          unidad: datos.unidad,
        );
    if (!mounted) return;
    switch (resultado) {
      case Exito():
        mostrarAviso(context, 'Producto creado');
      case Fallo(:final mensaje):
        mostrarAviso(context, mensaje);
    }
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
                          titulo: 'Catálogo',
                          subtitulo:
                              'Productos y ${lista.length} ${lista.length == 1 ? 'tienda' : 'tiendas'}',
                        ),
                      ),
                      IconButton(
                        tooltip: 'Administrar tiendas',
                        onPressed: _gestionarTiendas,
                        icon: const Icon(Icons.storefront_outlined),
                      ),
                    ],
                  ),
                  loading: () => const Encabezado(
                    titulo: 'Catálogo',
                    subtitulo: 'Productos y tiendas',
                  ),
                  error: (_, _) => const Encabezado(
                    titulo: 'Catálogo',
                    subtitulo: 'Productos y tiendas',
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: SearchBar(
                  hintText: 'Buscar producto',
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
                        label: const Text('Todos'),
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
                    titulo: 'No se pudo cargar',
                    mensaje: error.toString(),
                  ),
                  data: (lista) {
                    final filtrados = lista.where((producto) {
                      final coincideNombre = Nombre.normalizar(producto.nombre)
                          .contains(Nombre.normalizar(_busqueda));
                      final coincideCategoria =
                          _categoria == null ||
                          producto.categoria == _categoria;
                      return coincideNombre && coincideCategoria;
                    }).toList();
                    if (filtrados.isEmpty) {
                      return const EstadoVacio(
                        icono: Icons.sell_outlined,
                        titulo: 'Sin productos',
                        mensaje: 'Crea un producto para comenzar.',
                      );
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
                      itemCount: filtrados.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, indice) {
                        final producto = filtrados[indice];
                        return EntradaAnimada(
                          retraso: EntradaAnimada.escalonado(indice),
                          child: Tarjeta(
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => PantallaProductoCatalogo(
                                  productoId: producto.id,
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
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
                                      const SizedBox(height: 4),
                                      Text(
                                        producto.categoria.etiqueta,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .secondary,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.chevron_right_rounded),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        floatingActionButton: EntradaAnimada(
          retraso: const Duration(milliseconds: 350),
          child: BotonPrincipal(
            etiqueta: 'Nuevo producto',
            icono: Icons.add_rounded,
            onPressed: _nuevoProducto,
          ),
        ),
      ),
    );
  }
}

final class _DatosNuevoProducto {
  const _DatosNuevoProducto(this.nombre, this.categoria, this.unidad);

  final String nombre;
  final Categoria categoria;
  final Unidad unidad;
}

class _DialogoNuevoProducto extends StatefulWidget {
  const _DialogoNuevoProducto();

  @override
  State<_DialogoNuevoProducto> createState() => _DialogoNuevoProductoState();
}

class _DialogoNuevoProductoState extends State<_DialogoNuevoProducto> {
  final _nombre = TextEditingController();
  Categoria _categoria = Categoria.otros;
  Unidad _unidad = Unidad.unidad;
  String? _error;

  @override
  void dispose() {
    _nombre.dispose();
    super.dispose();
  }

  void _aceptar() {
    final valido = Nombre.validarProducto(_nombre.text);
    if (valido is Fallo<String>) {
      setState(() => _error = valido.mensaje);
      return;
    }
    final limpio = (valido as Exito<String>).valor;
    Navigator.pop(context, _DatosNuevoProducto(limpio, _categoria, _unidad));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nuevo producto'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nombre,
              maxLength: 50,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: 'Nombre',
                errorText: _error,
              ),
            ),
            DropdownButtonFormField<Categoria>(
              initialValue: _categoria,
              decoration: const InputDecoration(labelText: 'Categoría'),
              items: [
                for (final categoria in Categoria.values)
                  DropdownMenuItem(
                    value: categoria,
                    child: Text(categoria.etiqueta),
                  ),
              ],
              onChanged: (valor) =>
                  setState(() => _categoria = valor ?? Categoria.otros),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<Unidad>(
              initialValue: _unidad,
              decoration: const InputDecoration(labelText: 'Unidad'),
              items: [
                for (final unidad in Unidad.values)
                  DropdownMenuItem(value: unidad, child: Text(unidad.etiqueta)),
              ],
              onChanged: (valor) =>
                  setState(() => _unidad = valor ?? Unidad.unidad),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _aceptar, child: const Text('Crear')),
      ],
    );
  }
}
