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

/// Pide un texto (por ejemplo, el nombre de una lista). [validar] devuelve
/// el mensaje de error del dominio o null si el texto sirve; el diálogo solo
/// se cierra cuando es válido. Devuelve null si el usuario cancela.
Future<String?> pedirTexto(
  BuildContext context, {
  required String titulo,
  required String etiqueta,
  required String aceptar,
  required String? Function(String) validar,
  String inicial = '',
  int? largoMaximo,
}) {
  return showDialog<String>(
    context: context,
    builder: (context) => _DialogoTexto(
      titulo: titulo,
      etiqueta: etiqueta,
      aceptar: aceptar,
      validar: validar,
      inicial: inicial,
      largoMaximo: largoMaximo,
    ),
  );
}

class _DialogoTexto extends StatefulWidget {
  const _DialogoTexto({
    required this.titulo,
    required this.etiqueta,
    required this.aceptar,
    required this.validar,
    required this.inicial,
    required this.largoMaximo,
  });

  final String titulo;
  final String etiqueta;
  final String aceptar;
  final String? Function(String) validar;
  final String inicial;
  final int? largoMaximo;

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
    return AlertDialog(
      title: Text(widget.titulo),
      content: TextField(
        controller: _control,
        autofocus: true,
        maxLength: widget.largoMaximo,
        textCapitalization: TextCapitalization.sentences,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _aceptar(),
        decoration: InputDecoration(
          labelText: widget.etiqueta,
          errorText: _error,
        ),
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
