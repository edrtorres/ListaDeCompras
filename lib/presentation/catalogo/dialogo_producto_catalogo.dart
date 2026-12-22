import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/dependencias.dart';
import '../../domain/comun/resultado.dart';
import '../../domain/constantes/valores_configurables.dart';
import '../../domain/entidades/producto.dart';
import '../../domain/valores/categoria.dart';
import '../../domain/reglas/estado_pro.dart';
import '../../domain/reglas/guia.dart';
import '../../domain/valores/cantidad.dart';
import '../../domain/valores/unidad.dart';
import '../comun/boton_icono.dart';
import '../comun/dialogos.dart';
import '../comun/pro.dart';
import '../guia/control_guia.dart';
import '../textos/textos_app.dart';

/// RN-20 y RN-29: abre el formulario "Nuevo producto" del catálogo, con
/// [nombre] ya escrito. Devuelve el id del producto creado, o null si se
/// canceló.
///
/// RN-75: en la versión gratis, con el catálogo lleno muestra la hoja de Pro
/// en lugar del formulario.
Future<int?> crearProductoEnCatalogo(
  BuildContext context, {
  String nombre = '',
}) async {
  final contenedor = ProviderScope.containerOf(context, listen: false);
  final puede = await contenedor
      .read(casosCatalogoProvider)
      .puedeCrearProducto(esPro: contenedor.read(esProProvider));
  if (!context.mounted) return null;
  if (!puede) {
    await mostrarHojaPro(context, titulo: EstadoPro.tituloProductos);
    return null;
  }
  final id = await mostrarHoja<int>(
    context,
    builder: (_) => DialogoProductoCatalogo(nombreInicial: nombre),
  );
  if (id != null) {
    contenedor.read(controlGuiaProvider).avisar(EventoGuia.productoCreado);
  }
  return id;
}

/// RN-38: abre el formulario para editar [producto]. Devuelve true si se
/// guardó.
Future<bool> editarProductoDelCatalogo(
  BuildContext context,
  Producto producto,
) async =>
    await mostrarHoja<int>(
      context,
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
  // RN-34: la presentación es parte del producto (por defecto 1).
  late final _presentacion = TextEditingController(
    text: (widget.producto?.presentacion ?? Cantidad.uno).formatear(),
  );
  String? _error;
  String? _errorPresentacion;
  bool _guardando = false;

  bool get _editando => widget.producto != null;

  @override
  void dispose() {
    _nombre.dispose();
    _presentacion.dispose();
    super.dispose();
  }

  Future<void> _aceptar() async {
    // RN-21 y RN-34: la cantidad de la presentación se revisa en su campo.
    final cantidad = Cantidad.desdeTexto(_presentacion.text, _unidad);
    if (cantidad is Fallo<Cantidad>) {
      setState(() => _errorPresentacion = cantidad.mensaje);
      return;
    }
    setState(() {
      _guardando = true;
      _error = null;
      _errorPresentacion = null;
    });
    final casos = ref.read(casosCatalogoProvider);
    final Resultado<int> resultado;
    if (_editando) {
      final id = widget.producto!.id;
      // RN-38: avisar si hay precios que no se pueden convertir.
      if (_unidad.dimension != widget.producto!.unidadDefecto.dimension) {
        final perdidos = await casos.preciosQueSePierden(id, _unidad);
        if (!mounted) return;
        if (perdidos > 0) {
          final seguir = await confirmar(
            context,
            titulo: context.t.cambiarPresentacion,
            mensaje: context.t.preciosAlHistorial(perdidos),
            aceptar: context.t.cambiar,
          );
          if (!mounted) return;
          if (!seguir) {
            setState(() => _guardando = false);
            return;
          }
        }
      }
      resultado = switch (await casos.editarProducto(
        id: id,
        nombre: _nombre.text,
        categoria: _categoria,
        unidad: _unidad,
        presentacion: _presentacion.text,
      )) {
        Exito() => Exito(id),
        Fallo(:final mensaje) => Fallo(mensaje),
      };
    } else {
      resultado = await casos.crearProducto(
        nombre: _nombre.text,
        categoria: _categoria,
        unidad: _unidad,
        presentacion: _presentacion.text,
        esPro: ref.read(esProProvider),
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
    return HojaFormulario(
      objetivoGuia: _editando ? null : ObjetivoGuia.hojaProducto,
      title: Text(
        _editando ? context.t.editarProducto : context.t.nuevoProducto,
      ),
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
                labelText: context.t.nombre,
                errorText: _error,
                errorMaxLines: 3,
              ),
            ),
            DropdownButtonFormField<Categoria>(
              initialValue: _categoria,
              decoration: InputDecoration(labelText: context.t.categoria),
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
            // RN-34: presentación = cantidad + unidad. Los precios de las
            // tiendas son por esta presentación.
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 120,
                  child: TextField(
                    controller: _presentacion,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: context.t.presentacion,
                      errorText: _errorPresentacion,
                      errorMaxLines: 3,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<Unidad>(
                    initialValue: _unidad,
                    decoration: InputDecoration(labelText: context.t.unidad),
                    items: [
                      for (final unidad in Unidad.values)
                        DropdownMenuItem(
                          value: unidad,
                          child: Text(unidad.etiqueta),
                        ),
                    ],
                    onChanged: (valor) =>
                        setState(() => _unidad = valor ?? _unidad),
                  ),
                ),
              ],
            ),
            if (_editando)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  context.t.nombreYCategoriaEnListas,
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
        BotonIcono.cancelar(context),
        BotonIcono(
          icono: Icons.check_rounded,
          etiqueta: _editando ? context.t.guardar : context.t.crear,
          onPressed: _guardando ? null : _aceptar,
        ),
      ],
    );
  }
}
