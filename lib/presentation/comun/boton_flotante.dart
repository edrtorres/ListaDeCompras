import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'pro.dart';

/// Botón flotante de Material 3 de tamaño normal (56 dp), lima y **solo con
/// ícono**, como el "+" (Edwin: nada de botones flotantes con texto).
/// [etiqueta] es su nombre para TalkBack y el texto al mantenerlo
/// presionado. Al presionarlo se hunde un poco y vibra suave. Con
/// [contador] lleva una insignia con el número (por ejemplo, productos
/// agregados) y con [pro], la insignia "PRO" (RN-70).
class BotonFlotante extends StatefulWidget {
  const BotonFlotante({
    super.key,
    required this.etiqueta,
    required this.icono,
    required this.onPressed,
    this.contador,
    this.pro = false,
  });

  final String etiqueta;
  final IconData icono;
  final VoidCallback onPressed;
  final int? contador;

  /// Muestra la insignia "PRO" (función de la versión Pro, RN-70).
  final bool pro;

  @override
  State<BotonFlotante> createState() => _BotonFlotanteState();
}

class _BotonFlotanteState extends State<BotonFlotante> {
  bool _presionado = false;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final sinMovimiento = MediaQuery.disableAnimationsOf(context);
    final contador = widget.contador;
    Widget boton = FloatingActionButton(
      heroTag: null,
      tooltip: widget.etiqueta,
      onPressed: () {
        HapticFeedback.lightImpact();
        widget.onPressed();
      },
      // Lima, como el "+".
      backgroundColor: esquema.secondary,
      foregroundColor: esquema.onSecondary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Icon(widget.icono, size: 28),
    );
    if (contador != null) {
      boton = Badge(
        label: Text('$contador'),
        backgroundColor: esquema.primary,
        textColor: esquema.onPrimary,
        textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        largeSize: 22,
        offset: const Offset(-2, -4),
        child: boton,
      );
    } else if (widget.pro) {
      boton = Badge(
        label: const EtiquetaPro(invertida: true),
        backgroundColor: Colors.transparent,
        padding: EdgeInsets.zero,
        largeSize: 22,
        offset: const Offset(-20, -6),
        child: boton,
      );
    }
    return Listener(
      onPointerDown: (_) => setState(() => _presionado = true),
      onPointerUp: (_) => setState(() => _presionado = false),
      onPointerCancel: (_) => setState(() => _presionado = false),
      child: AnimatedScale(
        scale: _presionado && !sinMovimiento ? .94 : 1,
        duration: const Duration(milliseconds: 120),
        child: boton,
      ),
    );
  }
}
