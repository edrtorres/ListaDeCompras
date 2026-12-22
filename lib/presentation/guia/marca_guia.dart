import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/reglas/guia.dart';
import 'control_guia.dart';
import 'hoja_ayuda.dart';
import '../textos/textos_app.dart';

/// RN-17: marca [child] como el control [objetivo] para que la guía lo
/// pueda señalar y sepa cuándo se tocó. No cambia nada más.
class MarcaGuia extends ConsumerStatefulWidget {
  const MarcaGuia({super.key, required this.objetivo, required this.child});

  final ObjetivoGuia objetivo;
  final Widget child;

  @override
  ConsumerState<MarcaGuia> createState() => _MarcaGuiaState();
}

class _MarcaGuiaState extends ConsumerState<MarcaGuia>
    implements MarcaRegistrada {
  late final ControlGuia _control;
  ModalRoute<dynamic>? _ruta;
  Offset? _abajo;

  @override
  ModalRoute<dynamic>? get ruta => _ruta;

  @override
  Rect? get rect {
    if (!mounted) return null;
    if (_ruta != null && !_ruta!.isCurrent) return null;
    final caja = context.findRenderObject();
    if (caja is! RenderBox || !caja.attached || !caja.hasSize) return null;
    return caja.localToGlobal(Offset.zero) & caja.size;
  }

  @override
  void initState() {
    super.initState();
    _control = ref.read(controlGuiaProvider);
    _control.registrar(widget.objetivo, this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _ruta = ModalRoute.of(context);
  }

  @override
  void dispose() {
    _control.quitar(widget.objetivo, this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerDown: (evento) => _abajo = evento.position,
    onPointerCancel: (_) => _abajo = null,
    onPointerUp: (evento) {
      final abajo = _abajo;
      _abajo = null;
      // Un toque, no un arrastre.
      if (abajo != null && (evento.position - abajo).distance < 20) {
        _control.tocado(widget.objetivo);
      }
    },
    child: widget.child,
  );
}

/// El "?" de una pantalla (RN-17): ofrece "¿Qué puedo hacer?" (el objetivo
/// de la app) y "Ayuda guiada" (el recorrido de [recorrido]).
class BotonGuia extends ConsumerWidget {
  const BotonGuia({super.key, required this.recorrido, this.color, this.antes});

  final RecorridoGuia recorrido;
  final Color? color;

  /// Se llama antes de empezar, para dejar a la vista el primer control.
  final VoidCallback? antes;

  @override
  Widget build(BuildContext context, WidgetRef ref) => IconButton(
    tooltip: context.t.verGuia,
    color: color,
    onPressed: () async {
      final guiada = await mostrarAyuda(context);
      if (!guiada || !context.mounted) return;
      antes?.call();
      ref.read(controlGuiaProvider).iniciar(recorrido);
    },
    icon: const Icon(Icons.help_outline_rounded),
  );
}
