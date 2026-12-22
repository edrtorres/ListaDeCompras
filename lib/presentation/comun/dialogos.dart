import 'package:flutter/material.dart';

import '../../domain/reglas/guia.dart';
import '../guia/marca_guia.dart';
import 'boton_icono.dart';

/// Muestra un aviso corto abajo de la pantalla.
void mostrarAviso(BuildContext context, String mensaje) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(mensaje)));
}

/// Abre una hoja inferior (nunca un diálogo) con lo que arma [builder],
/// normalmente una [HojaFormulario]. Con el teclado abierto la hoja sube y
/// la última línea queda encima de la barra de Android.
Future<T?> mostrarHoja<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (context) => SafeArea(top: false, child: builder(context)),
  );
}

/// Contenido de una hoja inferior de formulario: [title] arriba, [content]
/// y los botones [actions] (solo ícono, [BotonIcono]) abajo a la derecha. Se desplaza si el texto crece
/// y deja lugar al teclado.
class HojaFormulario extends StatelessWidget {
  const HojaFormulario({
    super.key,
    required this.title,
    required this.content,
    this.actions = const [],
    this.objetivoGuia,
  });

  final Widget title;
  final Widget content;
  final List<Widget> actions;

  /// La hoja es un paso de la guía (RN-17).
  final ObjetivoGuia? objetivoGuia;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final teclado = MediaQuery.viewInsetsOf(context).bottom;
    final objetivo = objetivoGuia;
    final hoja = Padding(
      padding: EdgeInsets.only(bottom: teclado),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DefaultTextStyle.merge(
              style: tema.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: tema.colorScheme.onSurface,
              ),
              child: Semantics(header: true, child: title),
            ),
            const SizedBox(height: 16),
            DefaultTextStyle.merge(
              style: tema.textTheme.bodyLarge?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
                height: 1.4,
              ),
              child: content,
            ),
            if (actions.isNotEmpty) ...[
              const SizedBox(height: 20),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 16,
                runSpacing: 12,
                children: actions,
              ),
            ],
          ],
        ),
      ),
    );
    return objetivo == null ? hoja : MarcaGuia(objetivo: objetivo, child: hoja);
  }
}

/// Pide confirmación en una hoja inferior. Devuelve true si el usuario
/// aceptó. Con [peligro], el botón de aceptar es un bote de basura en el
/// color de error; si no, un ✓. [aceptar] es su nombre para TalkBack.
Future<bool> confirmar(
  BuildContext context, {
  required String titulo,
  required String mensaje,
  required String aceptar,
  bool peligro = false,
}) async {
  final respuesta = await mostrarHoja<bool>(
    context,
    builder: (context) => HojaFormulario(
      title: Text(titulo),
      content: Text(mensaje),
      actions: [
        BotonIcono.cancelar(context, resultado: false),
        BotonIcono(
          icono: peligro ? Icons.delete_outline_rounded : Icons.check_rounded,
          etiqueta: aceptar,
          estilo: peligro ? EstiloBoton.peligro : EstiloBoton.principal,
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    ),
  );
  return respuesta ?? false;
}

/// Deja elegir una de varias [opciones] (valor, texto) en una hoja
/// inferior. Devuelve null si el usuario cancela.
Future<T?> elegirOpcion<T>(
  BuildContext context, {
  required String titulo,
  required List<(T, String)> opciones,
}) {
  return mostrarHoja<T>(
    context,
    builder: (context) => HojaFormulario(
      title: Text(titulo),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (valor, texto) in opciones)
            ListTile(
              contentPadding: EdgeInsets.zero,
              minTileHeight: 48,
              title: Text(texto),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.pop(context, valor),
            ),
        ],
      ),
      actions: [BotonIcono.cancelar(context)],
    ),
  );
}

/// Pide un texto (por ejemplo, el nombre de una lista). [validar] devuelve
/// el mensaje de error del dominio o null si el texto sirve; la hoja solo
/// se cierra cuando es válido. Devuelve null si el usuario cancela.
///
/// La hoja es dueña de su controlador: sigue vivo mientras se cierra.
Future<String?> pedirTexto(
  BuildContext context, {
  required String titulo,
  required String etiqueta,
  required String aceptar,
  String? Function(String)? validar,
  String inicial = '',
  int? largoMaximo,
  TextInputType? teclado,
  String? mensaje,
  String? pista,
  String? ayuda,
  bool autofocus = true,
  ObjetivoGuia? objetivoGuia,
}) {
  return mostrarHoja<String>(
    context,
    builder: (context) => _DialogoTexto(
      titulo: titulo,
      etiqueta: etiqueta,
      aceptar: aceptar,
      validar: validar ?? (_) => null,
      inicial: inicial,
      largoMaximo: largoMaximo,
      teclado: teclado,
      mensaje: mensaje,
      pista: pista,
      ayuda: ayuda,
      autofocus: autofocus,
      objetivoGuia: objetivoGuia,
    ),
  );
}

/// Teclado numérico con decimales, para montos (RN-53).
const tecladoMonto = TextInputType.numberWithOptions(decimal: true);

class _DialogoTexto extends StatefulWidget {
  const _DialogoTexto({
    required this.titulo,
    required this.etiqueta,
    required this.aceptar,
    required this.validar,
    required this.inicial,
    required this.largoMaximo,
    required this.teclado,
    required this.mensaje,
    required this.pista,
    required this.ayuda,
    required this.autofocus,
    required this.objetivoGuia,
  });

  final String titulo;
  final String etiqueta;
  final String aceptar;
  final String? Function(String) validar;
  final String inicial;
  final int? largoMaximo;
  final TextInputType? teclado;
  final String? mensaje;
  final String? pista;
  final String? ayuda;
  final bool autofocus;
  final ObjetivoGuia? objetivoGuia;

  @override
  State<_DialogoTexto> createState() => _DialogoTextoState();
}

class _DialogoTextoState extends State<_DialogoTexto> {
  late final _control = TextEditingController(text: widget.inicial);
  String? _error;

  @override
  void dispose() {
    _control.dispose();
    super.dispose();
  }

  void _aceptar() {
    final error = widget.validar(_control.text);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.pop(context, _control.text);
  }

  @override
  Widget build(BuildContext context) {
    final mensaje = widget.mensaje;
    return HojaFormulario(
      objetivoGuia: widget.objetivoGuia,
      title: Text(widget.titulo),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (mensaje != null) ...[Text(mensaje), const SizedBox(height: 12)],
          TextField(
            controller: _control,
            autofocus: widget.autofocus,
            maxLength: widget.largoMaximo,
            keyboardType: widget.teclado,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _aceptar(),
            decoration: InputDecoration(
              labelText: widget.etiqueta,
              hintText: widget.pista,
              helperText: widget.ayuda,
              helperMaxLines: 2,
              errorText: _error,
            ),
          ),
        ],
      ),
      actions: [
        BotonIcono.cancelar(context),
        BotonIcono(
          icono: Icons.check_rounded,
          etiqueta: widget.aceptar,
          onPressed: _aceptar,
        ),
      ],
    );
  }
}
