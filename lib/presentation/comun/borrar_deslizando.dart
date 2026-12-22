import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/constantes/valores_configurables.dart';
import '../textos/textos_app.dart';

/// RN-15 y RN-37: borrados que esperan `SEGUNDOS_DESHACER` segundos antes de
/// hacerse. Mientras tanto la fila se esconde; "Deshacer" los cancela. Si la
/// app se cierra antes, no se borra nada.
final borradosPendientesProvider =
    NotifierProvider<BorradosPendientes, Set<String>>(BorradosPendientes.new);

class BorradosPendientes extends Notifier<Set<String>> {
  final _relojes = <String, Timer>{};

  @override
  Set<String> build() {
    ref.onDispose(() {
      for (final reloj in _relojes.values) {
        reloj.cancel();
      }
      _relojes.clear();
    });
    return const {};
  }

  /// Esconde [clave] y llama a [borrar] cuando pasa el tiempo de deshacer.
  void programar(String clave, Future<void> Function() borrar) {
    _relojes.remove(clave)?.cancel();
    state = {...state, clave};
    _relojes[clave] = Timer(
      const Duration(seconds: ValoresConfigurables.segundosDeshacer),
      () async {
        _relojes.remove(clave);
        await borrar();
        if (ref.mounted) state = {...state}..remove(clave);
      },
    );
  }

  /// Cancela el borrado de [clave] y la vuelve a mostrar.
  void deshacer(String clave) {
    _relojes.remove(clave)?.cancel();
    state = {...state}..remove(clave);
  }
}

/// Deslizar hacia la izquierda para borrar (o quitar), con el fondo rojo y su
/// ícono. TalkBack lo ofrece como acción con [etiqueta]. Si [puedeBorrar]
/// devuelve false, la fila vuelve a su lugar.
class DeslizarParaBorrar extends StatelessWidget {
  const DeslizarParaBorrar({
    required super.key,
    required this.etiqueta,
    required this.onBorrar,
    required this.child,
    this.puedeBorrar,
    this.radio = 14,
  });

  final String etiqueta;
  final VoidCallback onBorrar;
  final Future<bool> Function()? puedeBorrar;
  final Widget child;
  final double radio;

  Future<void> _borrarConAccion() async {
    if (puedeBorrar == null || await puedeBorrar!()) onBorrar();
  }

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return Semantics(
      customSemanticsActions: {
        CustomSemanticsAction(label: etiqueta): _borrarConAccion,
      },
      child: Dismissible(
        key: key!,
        direction: DismissDirection.endToStart,
        confirmDismiss: puedeBorrar == null ? null : (_) => puedeBorrar!(),
        onDismissed: (_) => onBorrar(),
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 22),
          decoration: BoxDecoration(
            color: esquema.error,
            borderRadius: BorderRadius.circular(radio),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.delete_outline_rounded, color: esquema.onError),
              const SizedBox(width: 8),
              Text(
                etiqueta,
                style: TextStyle(
                  color: esquema.onError,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        child: child,
      ),
    );
  }
}

/// Aviso de una línea con el botón "Deshacer" (solo ícono ↶) durante
/// `SEGUNDOS_DESHACER` segundos (RN-15, RN-37, RN-87).
void mostrarDeshacer(
  BuildContext context, {
  required String texto,
  required VoidCallback onDeshacer,
}) {
  final mensajero = ScaffoldMessenger.of(context);
  mensajero
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Expanded(child: Text(texto)),
            IconButton(
              tooltip: context.t.deshacer,
              color: Theme.of(context).colorScheme.inversePrimary,
              icon: const Icon(Icons.undo_rounded),
              onPressed: () {
                mensajero.hideCurrentSnackBar();
                onDeshacer();
              },
            ),
          ],
        ),
        duration: const Duration(
          seconds: ValoresConfigurables.segundosDeshacer,
        ),
      ),
    );
}
