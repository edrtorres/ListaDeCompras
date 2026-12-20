import 'package:flutter/material.dart';

/// Muestra un aviso corto abajo de la pantalla.
void mostrarAviso(BuildContext context, String mensaje) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(mensaje)));
}

/// Pide confirmación. Devuelve true si el usuario aceptó.
/// Con [peligro], el botón de aceptar va en el color de error.
Future<bool> confirmar(
  BuildContext context, {
  required String titulo,
  required String mensaje,
  required String aceptar,
  bool peligro = false,
}) async {
  final esquema = Theme.of(context).colorScheme;
  final respuesta = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(titulo),
      content: Text(mensaje),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        TextButton(
          style: peligro
              ? TextButton.styleFrom(foregroundColor: esquema.error)
              : null,
          onPressed: () => Navigator.pop(context, true),
          child: Text(aceptar),
        ),
      ],
    ),
  );
  return respuesta ?? false;
}

/// Deja elegir una de varias [opciones] (valor, texto). Devuelve null si el
/// usuario cancela.
Future<T?> elegirOpcion<T>(
  BuildContext context, {
  required String titulo,
  required List<(T, String)> opciones,
}) {
  return showDialog<T>(
    context: context,
    builder: (context) => SimpleDialog(
      title: Text(titulo),
      children: [
        for (final (valor, texto) in opciones)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, valor),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            child: Text(texto),
          ),
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.only(right: 16),
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
          ),
        ),
      ],
    ),
  );
}

/// Pide un texto (por ejemplo, el nombre de una lista). [validar] devuelve
/// el mensaje de error del dominio o null si el texto sirve; el diálogo solo
/// se cierra cuando es válido. Devuelve null si el usuario cancela.
///
/// El diálogo es dueño de su controlador: sigue vivo mientras se cierra.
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
}) {
  return showDialog<String>(
    context: context,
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
    return AlertDialog(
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
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        TextButton(onPressed: _aceptar, child: Text(widget.aceptar)),
      ],
    );
  }
}
