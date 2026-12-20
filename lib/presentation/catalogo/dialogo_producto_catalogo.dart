import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/dependencias.dart';
import '../../domain/comun/resultado.dart';
import '../../domain/constantes/valores_configurables.dart';
import '../../domain/entidades/producto.dart';
import '../../domain/valores/categoria.dart';
import '../../domain/valores/unidad.dart';

/// RN-20 y RN-29: abre el formulario "Nuevo producto" del catálogo, con
/// [nombre] ya escrito. Devuelve el id del producto creado, o null si se
/// canceló.
Future<int?> crearProductoEnCatalogo(
  BuildContext context, {
  String nombre = '',
}) => showDialog<int>(
  context: context,
  builder: (_) => DialogoProductoCatalogo(nombreInicial: nombre),
);

/// RN-38: abre el formulario para editar [producto]. Devuelve true si se
/// guardó.
Future<bool> editarProductoDelCatalogo(
  BuildContext context,
  Producto producto,
) async =>
    await showDialog<int>(
      context: context,
      builder: (_) => DialogoProductoCatalogo(producto: producto),
    ) !=
    null;

/// Formulario de producto del catálogo: crear (RN-20) o editar (RN-38).
/// Valida y guarda el dominio; si falla, el mensaje se muestra en el campo y
/// el diálogo sigue abierto.
class DialogoProductoCatalogo extends ConsumerStatefulWidget {
  const DialogoProductoCatalogo({
    super.key,
    this.producto,
    this.nombreInicial = '',
  });

  /// Con producto se edita; sin él se crea uno nuevo.
  final Producto? producto;
  final String nombreInicial;

  @override
  ConsumerState<DialogoProductoCatalogo> createState() =>
      _DialogoProductoCatalogoState();
}

class _DialogoProductoCatalogoState
    extends ConsumerState<DialogoProductoCatalogo> {
  late final _nombre = TextEditingController(
    text: widget.producto?.nombre ?? widget.nombreInicial.trim(),
  );
  late Categoria _categoria = widget.producto?.categoria ?? Categoria.otros;
  late Unidad _unidad = widget.producto?.unidadDefecto ?? Unidad.unidad;
  String? _error;
  bool _guardando = false;

  bool get _editando => widget.producto != null;

  @override
  void dispose() {
    _nombre.dispose();
    super.dispose();
  }

  Future<void> _aceptar() async {
    setState(() {
      _guardando = true;
      _error = null;
    });
    final casos = ref.read(casosCatalogoProvider);
    final Resultado<int> resultado;
    if (_editando) {
      final id = widget.producto!.id;
      resultado = switch (await casos.editarProducto(
        id: id,
        nombre: _nombre.text,
        categoria: _categoria,
        unidad: _unidad,
      )) {
        Exito() => Exito(id),
        Fallo(:final mensaje) => Fallo(mensaje),
      };
    } else {
      resultado = await casos.crearProducto(
        nombre: _nombre.text,
        categoria: _categoria,
        unidad: _unidad,
      );
    }
    if (!mounted) return;
    switch (resultado) {
      case Exito(:final valor):
        Navigator.pop(context, valor);
      case Fallo(:final mensaje):
        setState(() {
          _guardando = false;
          _error = mensaje;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_editando ? 'Editar producto' : 'Nuevo producto'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nombre,
              autofocus: !_editando && _nombre.text.isEmpty,
              maxLength: ValoresConfigurables.largoNombreProducto,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: 'Nombre',
                errorText: _error,
                errorMaxLines: 3,
              ),
            ),
            DropdownButtonFormField<Categoria>(
              initialValue: _categoria,
              decoration: const InputDecoration(labelText: 'Categoría'),
              items: [
                for (final categoria in ValoresConfigurables.categoriasValidas)
                  DropdownMenuItem(
                    value: categoria,
                    child: Text(categoria.etiqueta),
                  ),
              ],
              onChanged: (valor) =>
                  setState(() => _categoria = valor ?? _categoria),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<Unidad>(
              initialValue: _unidad,
              decoration: const InputDecoration(
                labelText: 'Unidad por defecto',
              ),
              items: [
                for (final unidad in Unidad.values)
                  DropdownMenuItem(value: unidad, child: Text(unidad.etiqueta)),
              ],
              onChanged: (valor) => setState(() => _unidad = valor ?? _unidad),
            ),
            if (_editando)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  'El nombre y la categoría también cambian en tus listas '
                  'activas.',
                  style: TextStyle(
                    fontSize: 13,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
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
          onPressed: _guardando ? null : _aceptar,
          child: Text(_editando ? 'Guardar' : 'Crear'),
        ),
      ],
    );
  }
}
