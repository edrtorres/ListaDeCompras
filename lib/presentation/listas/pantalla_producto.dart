import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/dependencias.dart';
import '../../domain/casos_de_uso/casos_listas.dart';
import '../../domain/comun/resultado.dart';
import '../../domain/constantes/valores_configurables.dart';
import '../../domain/entidades/item_lista.dart';
import '../../domain/entidades/producto.dart';
import '../../domain/reglas/busqueda_catalogo.dart';
import '../../domain/valores/cantidad.dart';
import '../../domain/valores/unidad.dart';
import '../comun/boton_principal.dart';
import '../comun/dialogos.dart';
import '../comun/entrada_animada.dart';
import '../comun/estado_vacio.dart';
import '../comun/fondo_app.dart';
import '../comun/tarjeta.dart';
import '../catalogo/dialogo_producto_catalogo.dart';
import '../tema/fuentes.dart';

/// Agregar a una lista un producto del catálogo o, con [item], editar su
/// cantidad y unidad (RN-21 a RN-24, RN-27, RN-29). En una lista no se crean
/// productos: se eligen del catálogo; si no está, se ofrece crearlo allí.
///
/// La pantalla solo junta lo que el usuario elige; validar y guardar lo hace
/// el dominio (RN-03).
class PantallaProducto extends ConsumerStatefulWidget {
  const PantallaProducto({super.key, required this.listaId, this.item});

  final int listaId;
  final ItemLista? item;

  @override
  ConsumerState<PantallaProducto> createState() => _PantallaProductoState();
}

class _PantallaProductoState extends ConsumerState<PantallaProducto> {
  late final ItemLista? _item = widget.item;
  bool get _editando => _item != null;

  /// RN-29: producto del catálogo elegido para agregar.
  Producto? _elegido;

  final _busqueda = TextEditingController();
  late final _cantidad = TextEditingController(
    text: (_item?.cantidad ?? Cantidad.uno).formatear(),
  );

  late Unidad _unidad = _item?.unidad ?? Unidad.unidad;
  String? _avisoCantidad;
  bool _guardando = false;

  late final Future<List<Producto>> _sugerencias = _editando
      ? Future.value(const [])
      : ref.read(casosListasProvider).sugerencias(widget.listaId);

  @override
  void dispose() {
    _busqueda.dispose();
    _cantidad.dispose();
    super.dispose();
  }

  /// RN-22 y RN-29: al elegir un producto se propone su última unidad usada
  /// o la del catálogo.
  Future<void> _elegir(Producto producto) async {
    FocusScope.of(context).unfocus();
    final unidad = await ref
        .read(casosListasProvider)
        .unidadPorDefecto(producto);
    if (!mounted) return;
    setState(() {
      _elegido = producto;
      _aplicarUnidad(unidad);
    });
  }

  /// RN-29: crea el producto en el catálogo con el nombre buscado y lo deja
  /// elegido para la lista.
  Future<void> _crearEnCatalogo() async {
    final id = await crearProductoEnCatalogo(context, nombre: _busqueda.text);
    if (id == null || !mounted) return;
    final producto = await ref.read(casosCatalogoProvider).producto(id);
    if (producto != null && mounted) await _elegir(producto);
  }

  /// RN-21: si la cantidad tiene decimales y la unidad nueva es unidad o
  /// paquete, no se redondea: se borra y se pide de nuevo.
  void _aplicarUnidad(Unidad nueva) {
    final actual = Cantidad.desdeTexto(_cantidad.text, _unidad);
    _unidad = nueva;
    _avisoCantidad = null;
    if (actual case Exito(:final valor)) {
      final aviso = valor.avisoPara(nueva);
      if (aviso != null) {
        _cantidad.clear();
        _avisoCantidad = aviso;
      }
    }
  }

  void _paso({required bool sube}) {
    final actual = switch (Cantidad.desdeTexto(_cantidad.text, _unidad)) {
      Exito(:final valor) => valor,
      Fallo() => null,
    };
    setState(() {
      _cantidad.text = (actual?.paso(sube: sube) ?? Cantidad.uno).formatear();
      _avisoCantidad = null;
    });
  }

  Future<void> _guardar() async {
    setState(() => _guardando = true);
    final formulario = FormularioProducto(
      cantidad: _cantidad.text,
      unidad: _unidad,
    );
    final casos = ref.read(casosListasProvider);
    final resultado = _editando
        ? await casos.editarProducto(_item!.id, formulario)
        : await casos.agregarProducto(widget.listaId, _elegido!.id, formulario);
    if (!mounted) return;
    setState(() => _guardando = false);
    switch (resultado) {
      case Exito():
        Navigator.of(context).pop();
      case Fallo(:final mensaje):
        mostrarAviso(context, mensaje);
    }
  }

  Future<void> _quitar() async {
    final ok = await confirmar(
      context,
      titulo: 'Quitar de la lista',
      mensaje:
          'Se quita «${_item!.nombre}» de esta lista. '
          'Sigue en tu catálogo.',
      aceptar: 'Quitar',
      peligro: true,
    );
    if (!ok || !mounted) return;
    await ref.read(casosListasProvider).quitarProducto(_item.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    const etiqueta = TextStyle(fontSize: 14, fontWeight: FontWeight.w600);
    final buscando = !_editando && _elegido == null;

    var indice = 0;
    Widget seccion(Widget hijo) => EntradaAnimada(
      retraso: EntradaAnimada.escalonado(indice++),
      child: Padding(padding: const EdgeInsets.only(bottom: 22), child: hijo),
    );

    final nombre = _item?.nombre ?? _elegido?.nombre ?? '';
    final categoria = _item?.categoria ?? _elegido?.categoria;

    return FondoApp(
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              EntradaAnimada(
                tipo: TipoEntrada.bajar,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(4, 4, 20, 0),
                  child: Row(
                    children: [
                      const CloseButton(),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            _editando ? 'Editar producto' : 'Agregar producto',
                            style: const TextStyle(
                              fontFamily: Fuentes.titulos,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (buscando)
                Expanded(
                  child: _Buscador(
                    control: _busqueda,
                    sugerencias: _sugerencias,
                    onElegir: _elegir,
                    onCrear: _crearEnCatalogo,
                  ),
                )
              else ...[
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                    children: [
                      seccion(
                        Tarjeta(
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      nombre,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    if (categoria != null)
                                      Text(
                                        categoria.etiqueta,
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: esquema.onSurfaceVariant,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              if (!_editando)
                                TextButton(
                                  onPressed: () =>
                                      setState(() => _elegido = null),
                                  child: const Text('Cambiar'),
                                ),
                            ],
                          ),
                        ),
                      ),
                      seccion(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Expanded(
                                  child: Text('Cantidad', style: etiqueta),
                                ),
                                _Contador(
                                  control: _cantidad,
                                  unidad: _unidad,
                                  onPaso: _paso,
                                  onEscribir: () =>
                                      setState(() => _avisoCantidad = null),
                                ),
                              ],
                            ),
                            if (_avisoCantidad != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  _avisoCantidad!,
                                  style: TextStyle(
                                    color: esquema.error,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      seccion(
                        _Opciones<Unidad>(
                          titulo: 'Unidad',
                          opciones: Unidad.values,
                          elegida: _unidad,
                          etiqueta: (u) => u.etiqueta,
                          onElegir: (u) => setState(() => _aplicarUnidad(u)),
                        ),
                      ),
                      if (_editando)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            'El nombre y la categoría se cambian en el '
                            'Catálogo.',
                            style: TextStyle(
                              fontSize: 13,
                              color: esquema.onSurfaceVariant,
                            ),
                          ),
                        ),
                      if (_editando)
                        Center(
                          child: TextButton.icon(
                            style: TextButton.styleFrom(
                              foregroundColor: esquema.error,
                            ),
                            onPressed: _quitar,
                            icon: const Icon(Icons.remove_circle_outline),
                            label: const Text('Quitar de la lista'),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: BotonPrincipal(
                    etiqueta: _editando
                        ? 'Guardar cambios'
                        : 'Agregar a la lista',
                    anchoCompleto: true,
                    onPressed: _guardando ? null : _guardar,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// RN-27 y RN-29: buscador del catálogo con las compras frecuentes. Si no
/// encuentra el producto, ofrece crearlo en el catálogo.
class _Buscador extends ConsumerStatefulWidget {
  const _Buscador({
    required this.control,
    required this.sugerencias,
    required this.onElegir,
    required this.onCrear,
  });

  final TextEditingController control;
  final Future<List<Producto>> sugerencias;
  final ValueChanged<Producto> onElegir;
  final VoidCallback onCrear;

  @override
  ConsumerState<_Buscador> createState() => _BuscadorState();
}

class _BuscadorState extends ConsumerState<_Buscador> {
  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final catalogo = ref.watch(productosCatalogoProvider).value;
    final texto = widget.control.text;
    final encontrados = catalogo == null
        ? const <Producto>[]
        : BusquedaCatalogo.filtrar(catalogo, texto);
    final vacio = catalogo != null && catalogo.isEmpty;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        TextField(
          controller: widget.control,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            hintText: 'Buscar en el catálogo',
            prefixIcon: Icon(Icons.search_rounded),
          ),
        ),
        if (texto.trim().isEmpty)
          _Sugerencias(futuro: widget.sugerencias, onElegir: widget.onElegir),
        const SizedBox(height: 16),
        if (catalogo != null && (vacio || encontrados.isEmpty))
          EstadoVacio(
            icono: Icons.inventory_2_outlined,
            titulo: CasosListas.avisoNoEnCatalogo,
            mensaje: vacio
                ? 'Tu catálogo está vacío. Crea tus productos en el '
                      'catálogo y ponles precio en cada tienda.'
                : 'Créalo en el catálogo para agregarlo a la lista.',
            accion: FilledButton.icon(
              onPressed: widget.onCrear,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Crear en el catálogo'),
            ),
          )
        else
          for (final producto in encontrados)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Tarjeta(
                onTap: () => widget.onElegir(producto),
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
                    Icon(Icons.add_circle_outline, color: esquema.primary),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}

/// RN-27: "Compras frecuentes". No ocupa espacio si no hay.
class _Sugerencias extends StatelessWidget {
  const _Sugerencias({required this.futuro, required this.onElegir});

  final Future<List<Producto>> futuro;
  final ValueChanged<Producto> onElegir;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Producto>>(
      future: futuro,
      builder: (context, foto) {
        final productos = foto.data ?? const [];
        if (productos.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 8),
              child: Text(
                'Compras frecuentes',
                style: TextStyle(
                  fontSize: 13,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final p in productos)
                  ActionChip(
                    label: Text(p.nombre),
                    onPressed: () => onElegir(p),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// Cantidad con botones − y + y un campo para escribir decimales (RN-21).
class _Contador extends StatelessWidget {
  const _Contador({
    required this.control,
    required this.unidad,
    required this.onPaso,
    required this.onEscribir,
  });

  final TextEditingController control;
  final Unidad unidad;
  final void Function({required bool sube}) onPaso;
  final VoidCallback onEscribir;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final decimales = ValoresConfigurables.unidadesPesoVolumen.contains(unidad);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton.filledTonal(
          tooltip: 'Menos',
          onPressed: () => onPaso(sube: false),
          icon: const Icon(Icons.remove_rounded),
        ),
        SizedBox(
          width: 84,
          child: TextField(
            controller: control,
            textAlign: TextAlign.center,
            keyboardType: TextInputType.numberWithOptions(decimal: decimales),
            onChanged: (_) => onEscribir(),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 12,
              ),
              semanticCounterText: '',
              hintText: '0',
              labelStyle: TextStyle(color: esquema.onSurfaceVariant),
            ),
          ),
        ),
        IconButton.filled(
          tooltip: 'Más',
          onPressed: () => onPaso(sube: true),
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    );
  }
}

/// Un grupo de opciones como chips (unidad, categoría).
class _Opciones<T> extends StatelessWidget {
  const _Opciones({
    required this.titulo,
    required this.opciones,
    required this.elegida,
    required this.etiqueta,
    required this.onElegir,
  });

  final String titulo;
  final List<T> opciones;
  final T elegida;
  final String Function(T) etiqueta;
  final ValueChanged<T> onElegir;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final opcion in opciones)
              ChoiceChip(
                label: Text(etiqueta(opcion)),
                selected: opcion == elegida,
                onSelected: (_) => onElegir(opcion),
              ),
          ],
        ),
      ],
    );
  }
}
