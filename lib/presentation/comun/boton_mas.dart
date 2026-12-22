import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// "+" de tamaño normal de Material 3 (56 dp), solo con ícono. [tooltip]
/// es su nombre para TalkBack y al mantenerlo presionado.
class BotonMas extends StatelessWidget {
  const BotonMas({
    super.key,
    required this.tooltip,
    required this.onPressed,
    this.abierto = false,
  });

  final String tooltip;
  final VoidCallback onPressed;

  /// Con el menú abierto el "+" gira y se vuelve "×".
  final bool abierto;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    // Acción principal en lima.
    return FloatingActionButton(
      heroTag: null,
      tooltip: tooltip,
      backgroundColor: esquema.secondary,
      foregroundColor: esquema.onSecondary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      onPressed: () {
        HapticFeedback.lightImpact();
        onPressed();
      },
      child: AnimatedRotation(
        turns: abierto ? .125 : 0,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 220),
        child: const Icon(Icons.add_rounded, size: 28),
      ),
    );
  }
}
