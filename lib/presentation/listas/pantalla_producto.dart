import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/dependencias.dart';
import '../../domain/casos_de_uso/casos_listas.dart';
import '../../domain/comun/resultado.dart';
import '../../domain/constantes/valores_configurables.dart';
import '../../domain/entidades/item_lista.dart';
import '../../domain/entidades/producto.dart';
import '../../domain/valores/cantidad.dart';
import '../../domain/valores/categoria.dart';
import '../../domain/valores/dinero.dart';
import '../../domain/valores/unidad.dart';
import '../comun/boton_principal.dart';
import '../comun/dialogos.dart';
import '../comun/entrada_animada.dart';
import '../comun/fondo_app.dart';
import '../tema/fuentes.dart';

/// Agregar un producto a una lista o, con [item], editarlo (RN-20 a RN-27).
///
/// La pantalla solo junta lo que el usuario escribe; validar y guardar lo
/// hace el dominio (RN-03).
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

  late final _nombre = TextEditingController(text: _item?.nombre ?? '');
  late final _cantidad = TextEditingController(
    text: (_item?.cantidad ?? Cantidad.uno).formatear(),
  );
  late final _precioInicial = _item?.precioEstimado?.aTextoDeCampo() ?? '';
  late final _precio = TextEditingController(text: _precioInicial);
  final _focoPrecio = FocusNode();

  late Unidad _unidad = _item?.unidad ?? Unidad.unidad;
  late Categoria _categoria = _item?.categoria ?? Categoria.otros;

  /// Si el usuario ya eligió unidad o categoría, no se cambian solas.
  bool _unidadElegida = false;
  bool _categoriaElegida = false;
  String? _avisoCantidad;
  bool _guardando = false;

  Timer? _espera;
  late final Future<List<Producto>> _sugerencias = _editando
      ? Future.value(const [])
      : ref.read(casosListasProvider).sugerencias(widget.listaId);

  @override
  void initState() {
    super.initState();
    _focoPrecio.addListener(() {
      if (!_focoPrecio.hasFocus) _formatearPrecio();
    });
  }

  @override
  void dispose() {
    _espera?.cancel();
    _nombre.dispose();
    _cantidad.dispose();
    _precio.dispose();
    _focoPrecio.dispose();
    super.dispose();
  }

  /// RN-22 y RN-23: al escribir un nombre que ya está en el catálogo,
  /// propone su última unidad y su categoría.
  void _alCambiarNombre(String texto) {
    _espera?.cancel();
    _espera = Timer(const Duration(milliseconds: 300), () async {
      final defecto = await ref
          .read(casosListasProvider)
          .valoresPorDefecto(texto);
      if (!mounted || defecto == null) return;
      setState(() {
        if (!_unidadElegida) _aplicarUnidad(defecto.unidad);
        if (!_categoriaElegida) _categoria = defecto.categoria;
      });
    });
  }

  void _elegirSugerencia(Producto producto) {
    _nombre.text = producto.nombre;
    _alCambiarNombre(producto.nombre);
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

  /// RN-53: al salir del campo, el monto se muestra con 2 decimales.
  void _formatearPrecio() {
    if (Dinero.desdeTexto(_precio.text) case Exito(:final valor)) {
      final texto = valor.aTextoDeCampo();
      if (texto != _precio.text) _precio.text = texto;
    }
  }

  Future<void> _guardar() async {
    setState(() => _guardando = true);
    final formulario = FormularioProducto(
      nombre: _nombre.text,
      cantidad: _cantidad.text,
      unidad: _unidad,
      categoria: _categoria,
      precio: _precio.text,
      // Al editar, el precio solo cambia (y pasa a manual) si se tocó.
      precioEditado: !_editando || _precio.text.trim() != _precioInicial,
    );
    final casos = ref.read(casosListasProvider);
    final resultado = _editando
        ? await casos.editarProducto(_item!.id, formulario)
        : await casos.agregarProducto(widget.listaId, formulario);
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
    final moneda = ref.watch(monedaActualProvider);
    const etiqueta = TextStyle(fontSize: 14, fontWeight: FontWeight.w600);

    var indice = 0;
    Widget seccion(Widget hijo) => EntradaAnimada(
      retraso: EntradaAnimada.escalonado(indice++),
      child: Padding(padding: const EdgeInsets.only(bottom: 22), child: hijo),
    );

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
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  children: [
                    seccion(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Producto', style: etiqueta),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _nombre,
                            readOnly: _editando,
                            autofocus: !_editando,
                            maxLength: ValoresConfigurables.largoNombreProducto,
                            textCapitalization: TextCapitalization.sentences,
                            onChanged: _alCambiarNombre,
                            decoration: InputDecoration(
                              hintText: 'Ej.: Leche',
                              counterText: '',
                              helperText: _editando
                                  ? 'Para otro producto, quítalo y agrega uno nuevo'
                                  : null,
                            ),
                          ),
                          _Sugerencias(
                            futuro: _sugerencias,
                            onElegir: _elegirSugerencia,
                          ),
                        ],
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
                        onElegir: (u) => setState(() {
                          _unidadElegida = true;
                          _aplicarUnidad(u);
                        }),
                      ),
                    ),
                    seccion(
                      _Opciones<Categoria>(
                        titulo: 'Categoría',
                        opciones: ValoresConfigurables.categoriasValidas,
                        elegida: _categoria,
                        etiqueta: (c) => c.etiqueta,
                        onElegir: (c) => setState(() {
                          _categoriaElegida = true;
                          _categoria = c;
                        }),
                      ),
                    ),
                    seccion(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Precio de 1 ${_unidad.etiqueta} (opcional)',
                            style: etiqueta,
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _precio,
                            focusNode: _focoPrecio,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: InputDecoration(
                              // Siempre visible, también con el campo vacío.
                              prefixIcon: Padding(
                                padding: const EdgeInsets.only(
                                  left: 16,
                                  right: 8,
                                ),
                                child: Text(
                                  moneda.simbolo,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: esquema.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              prefixIconConstraints: const BoxConstraints(),
                              hintText: '0.00',
                              helperText: _editando
                                  ? null
                                  : 'Si lo dejas vacío, se toma del catálogo '
                                        'cuando tengas precios anotados',
                            ),
                          ),
                        ],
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
          ),
        ),
      ),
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
