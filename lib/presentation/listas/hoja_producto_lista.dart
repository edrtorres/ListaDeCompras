import 'package:flutter/material.dart';

import '../comun/boton_icono.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/dependencias.dart';
import '../../domain/casos_de_uso/casos_listas.dart';
import '../../domain/comun/resultado.dart';
import '../../domain/entidades/item_lista.dart';
import '../../domain/valores/cantidad.dart';
import '../../domain/valores/unidad.dart';
import '../tema/fuentes.dart';
import '../textos/textos_app.dart';

/// RN-87: hoja para cambiar la cantidad (RN-21) y la unidad (RN-22) de un
/// producto de la lista, o quitarlo. Solo ofrece las unidades compatibles
/// con sus precios. Devuelve true si se guardó o se quitó.
Future<bool> editarProductoDeLista(BuildContext context, ItemLista item) async {
  final cambio = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    // La última línea queda encima de la barra de Android.
    builder: (_) => SafeArea(top: false, child: _HojaProducto(item: item)),
  );
  return cambio ?? false;
}

class _HojaProducto extends ConsumerStatefulWidget {
  const _HojaProducto({required this.item});

  final ItemLista item;

  @override
  ConsumerState<_HojaProducto> createState() => _HojaProductoState();
}

class _HojaProductoState extends ConsumerState<_HojaProducto> {
  late final _cantidad = TextEditingController(
    text: widget.item.cantidad.formatear(),
  );
  late Unidad _unidad = widget.item.unidad;
  String? _aviso;
  bool _guardando = false;

  late final List<Unidad> _unidades = {
    ...CasosListas.unidadesPara(widget.item),
    // La unidad actual siempre se muestra, aunque ya no sea compatible
    // (RN-25: el aviso de unidad pide cambiarla).
    widget.item.unidad,
  }.toList()..sort((a, b) => a.index.compareTo(b.index));

  @override
  void dispose() {
    _cantidad.dispose();
    super.dispose();
  }

  /// RN-21: con decimales y una unidad entera, se pide la cantidad de nuevo.
  void _cambiarUnidad(Unidad nueva) {
    setState(() {
      final actual = Cantidad.desdeTexto(_cantidad.text, _unidad);
      _unidad = nueva;
      _aviso = null;
      if (actual case Exito(:final valor)) {
        final aviso = valor.avisoPara(nueva);
        if (aviso != null) {
          _cantidad.clear();
          _aviso = aviso;
        }
      }
    });
  }

  void _paso({required bool sube}) {
    final actual = switch (Cantidad.desdeTexto(_cantidad.text, _unidad)) {
      Exito(:final valor) => valor,
      Fallo() => null,
    };
    setState(() {
      _cantidad.text = (actual?.paso(sube: sube) ?? Cantidad.uno).formatear();
      _aviso = null;
    });
  }

  Future<void> _guardar() async {
    setState(() => _guardando = true);
    final r = await ref
        .read(casosListasProvider)
        .editarProducto(
          widget.item.id,
          FormularioProducto(cantidad: _cantidad.text, unidad: _unidad),
        );
    if (!mounted) return;
    switch (r) {
      case Exito():
        Navigator.pop(context, true);
      case Fallo(:final mensaje):
        setState(() {
          _guardando = false;
          _aviso = mensaje;
        });
    }
  }

  Future<void> _quitar() async {
    await ref.read(casosListasProvider).quitarProducto(widget.item.id);
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final esquema = tema.colorScheme;
    final moneda = ref.watch(monedaActualProvider);
    final item = widget.item;
    final costo = item.costoEstimado;
    final detalle = costo == null
        ? context.t.sinPrecioMayuscula
        : [costo.formatear(moneda), ?item.tiendaEstimado].join(' · ');

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              item.nombre,
              style: const TextStyle(
                fontFamily: Fuentes.titulos,
                fontSize: 26,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(detalle, style: TextStyle(color: esquema.onSurfaceVariant)),
            const SizedBox(height: 20),
            ContadorCantidad(
              control: _cantidad,
              unidad: _unidad,
              onPaso: _paso,
              onEscribir: () => setState(() => _aviso = null),
            ),
            if (_aviso != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _aviso!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: esquema.error, fontSize: 13),
                ),
              ),
            if (_unidades.length > 1) ...[
              const SizedBox(height: 20),
              SegmentedButton<Unidad>(
                showSelectedIcon: false,
                segments: [
                  for (final u in _unidades)
                    ButtonSegment(value: u, label: Text(u.etiqueta)),
                ],
                selected: {_unidad},
                onSelectionChanged: (s) => _cambiarUnidad(s.first),
              ),
            ],
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                BotonIcono(
                  icono: Icons.delete_outline_rounded,
                  etiqueta: context.t.quitar,
                  estilo: EstiloBoton.peligro,
                  onPressed: _guardando ? null : _quitar,
                ),
                const SizedBox(width: 16),
                BotonIcono(
                  icono: Icons.check_rounded,
                  etiqueta: context.t.guardar,
                  onPressed: _guardando ? null : _guardar,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Cantidad con botones − y + grandes y un campo para escribir decimales
/// (RN-21).
class ContadorCantidad extends StatelessWidget {
  const ContadorCantidad({
    super.key,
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
    final decimales = unidad.admiteDecimales;
    final boton = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: esquema.surfaceContainerLow,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            IconButton.filledTonal(
              tooltip: context.t.menos,
              style: IconButton.styleFrom(
                minimumSize: const Size(60, 60),
                shape: boton,
              ),
              onPressed: () => onPaso(sube: false),
              icon: const Icon(Icons.remove_rounded),
            ),
            Expanded(
              child: Column(
                children: [
                  TextField(
                    controller: control,
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.numberWithOptions(
                      decimal: decimales,
                    ),
                    onChanged: (_) => onEscribir(),
                    style: const TextStyle(
                      fontFamily: Fuentes.titulos,
                      fontSize: 34,
                      fontWeight: FontWeight.w700,
                    ),
                    decoration: const InputDecoration(
                      isDense: true,
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                      hintText: '0',
                    ),
                  ),
                  Text(
                    unidad.plural,
                    style: TextStyle(color: esquema.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            IconButton.filled(
              tooltip: context.t.mas,
              style: IconButton.styleFrom(
                minimumSize: const Size(60, 60),
                shape: boton,
              ),
              onPressed: () => onPaso(sube: true),
              icon: const Icon(Icons.add_rounded),
            ),
          ],
        ),
      ),
    );
  }
}
