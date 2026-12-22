import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/reglas/guia.dart';
import '../comun/boton_icono.dart';
import 'control_guia.dart';
import '../textos/textos_app.dart';

/// RN-17 · Guía guiada. Va encima de toda la app (en el `builder` de
/// MaterialApp). Oscurece la pantalla menos el control que hay que tocar,
/// que queda con un anillo lima; solo ese control responde. Una burbuja
/// muestra la línea del paso, "Saltar paso" y "Salir".
///
/// Con una hoja abierta (escribir y guardar) no oscurece nada: la burbuja
/// va arriba y la hoja se usa normal. Si el control no se ve por un
/// momento, la burbuja se muestra sola para no dejar al usuario atascado.
class CapaGuia extends ConsumerStatefulWidget {
  const CapaGuia({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<CapaGuia> createState() => _CapaGuiaState();
}

class _CapaGuiaState extends ConsumerState<CapaGuia> {
  late final ControlGuia _control;
  Rect? _hueco;
  bool _perdido = false;
  Timer? _espera;

  @override
  void initState() {
    super.initState();
    _control = ref.read(controlGuiaProvider);
    _control.capaPresente = true;
    _control.addListener(_cambio);
    // Se mide en cada cuadro que ya ocurre (hojas que suben, listas que
    // se desplazan) sin pedir cuadros de más.
    SchedulerBinding.instance.addPersistentFrameCallback(_cuadro);
  }

  @override
  void dispose() {
    _espera?.cancel();
    _control.removeListener(_cambio);
    _control.capaPresente = false;
    super.dispose();
  }

  void _cambio() {
    if (!mounted) return;
    _espera?.cancel();
    _espera = null;
    setState(() => _perdido = false);
  }

  void _cuadro(Duration _) {
    if (!mounted || !_control.activa) return;
    SchedulerBinding.instance.addPostFrameCallback((_) => _medir());
  }

  void _medir() {
    if (!mounted) return;
    final hueco = _control.activa ? _control.medir() : null;
    if (hueco != null) {
      _espera?.cancel();
      _espera = null;
    } else if (_control.activa && _espera == null && !_perdido) {
      _espera = Timer(const Duration(milliseconds: 1500), () {
        if (mounted) setState(() => _perdido = true);
      });
    }
    if (hueco != _hueco || (hueco != null && _perdido)) {
      setState(() {
        _hueco = hueco;
        if (hueco != null) _perdido = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final paso = _control.paso;
    final hueco = _hueco;
    final capas = <Widget>[];
    if (paso != null) {
      final enHoja = paso.avance == AvanceGuia.guardado;
      if (hueco != null && !enHoja) {
        capas.add(
          Positioned.fill(
            child: _VeloAnimado(
              hueco: hueco,
              pasaToques: paso.avance == AvanceGuia.toque,
            ),
          ),
        );
      }
      if (hueco != null || _perdido) {
        capas.add(_burbuja(context, paso, enHoja ? null : hueco));
      }
    }
    return Stack(fit: StackFit.expand, children: [widget.child, ...capas]);
  }

  /// La burbuja va debajo del control si está en la mitad de arriba, o
  /// encima si está abajo. Sin control (hoja abierta o perdido), arriba.
  Widget _burbuja(BuildContext context, PasoGuia paso, Rect? hueco) {
    final medidas = MediaQuery.of(context);
    final alto = medidas.size.height;
    double? arriba;
    double? abajo;
    if (hueco == null) {
      arriba = medidas.padding.top + 12;
    } else if (hueco.center.dy < alto / 2) {
      arriba = hueco.bottom + 18;
    } else {
      abajo = alto - hueco.top + 18;
    }
    return Positioned(
      left: 16,
      right: 16,
      top: arriba,
      bottom: abajo,
      child: _Burbuja(control: _control, paso: paso),
    );
  }
}

class _Burbuja extends StatelessWidget {
  const _Burbuja({required this.control, required this.paso});

  final ControlGuia control;
  final PasoGuia paso;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final esquema = tema.colorScheme;
    final ultimo = control.indice == control.total - 1;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Material(
          color: tema.bottomSheetTheme.backgroundColor ?? esquema.surface,
          elevation: 8,
          shadowColor: esquema.shadow.withValues(alpha: .4),
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 10, 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          paso.texto,
                          style: TextStyle(
                            fontSize: 16,
                            height: 1.35,
                            fontWeight: FontWeight.w600,
                            color: esquema.onSurface,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Padding(
                      padding: const EdgeInsets.only(top: 2, right: 8),
                      child: Text(
                        '${control.indice + 1}/${control.total}',
                        semanticsLabel: context.t.pasoDe(
                          control.indice + 1,
                          control.total,
                        ),
                        style: TextStyle(
                          fontSize: 13,
                          color: esquema.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                Wrap(
                  alignment: WrapAlignment.end,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    BotonIcono(
                      conTooltip: false,
                      icono: Icons.close_rounded,
                      etiqueta: context.t.salir,
                      estilo: EstiloBoton.secundario,
                      onPressed: control.salir,
                    ),
                    if (paso.saltable && paso.avance != AvanceGuia.siguiente)
                      Padding(
                        padding: const EdgeInsets.only(left: 12),
                        child: BotonIcono(
                          conTooltip: false,
                          icono: Icons.skip_next_rounded,
                          etiqueta: context.t.saltarPaso,
                          estilo: EstiloBoton.secundario,
                          onPressed: control.saltar,
                        ),
                      ),
                    if (paso.avance == AvanceGuia.siguiente)
                      Padding(
                        padding: const EdgeInsets.only(left: 12),
                        child: BotonIcono(
                          conTooltip: false,
                          icono: ultimo
                              ? Icons.check_rounded
                              : Icons.arrow_forward_rounded,
                          etiqueta: ultimo
                              ? context.t.terminar
                              : context.t.siguiente,
                          onPressed: control.siguiente,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// El velo se mueve suave de un control al siguiente (sin animación con
/// "reducir movimiento").
class _VeloAnimado extends StatelessWidget {
  const _VeloAnimado({required this.hueco, required this.pasaToques});

  final Rect hueco;
  final bool pasaToques;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return TweenAnimationBuilder<Rect?>(
      tween: RectTween(end: hueco),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      builder: (context, rect, _) => _Velo(
        // Los toques pasan por donde está el control de verdad.
        hueco: hueco,
        dibujo: rect ?? hueco,
        pasaToques: pasaToques,
        velo: esquema.scrim.withValues(alpha: .6),
        anillo: esquema.secondary,
      ),
    );
  }
}

/// Pinta el velo con el hueco y bloquea los toques fuera de él.
class _Velo extends LeafRenderObjectWidget {
  const _Velo({
    required this.hueco,
    required this.dibujo,
    required this.pasaToques,
    required this.velo,
    required this.anillo,
  });

  final Rect hueco;
  final Rect dibujo;
  final bool pasaToques;
  final Color velo;
  final Color anillo;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderVelo()
    ..hueco = hueco
    ..dibujo = dibujo
    ..pasaToques = pasaToques
    ..velo = velo
    ..anillo = anillo;

  @override
  void updateRenderObject(BuildContext context, _RenderVelo renderObject) {
    renderObject
      ..hueco = hueco
      ..dibujo = dibujo
      ..pasaToques = pasaToques
      ..velo = velo
      ..anillo = anillo;
  }
}

class _RenderVelo extends RenderBox {
  Rect _hueco = Rect.zero;
  Rect _dibujo = Rect.zero;
  bool pasaToques = true;
  Color _velo = const Color(0x00000000);
  Color _anillo = const Color(0x00000000);

  set hueco(Rect valor) => _hueco = valor;

  set dibujo(Rect valor) {
    if (valor == _dibujo) return;
    _dibujo = valor;
    markNeedsPaint();
  }

  set velo(Color valor) {
    if (valor == _velo) return;
    _velo = valor;
    markNeedsPaint();
  }

  set anillo(Color valor) {
    if (valor == _anillo) return;
    _anillo = valor;
    markNeedsPaint();
  }

  static const _margen = 6.0;

  RRect _forma(Rect rect) =>
      RRect.fromRectAndRadius(rect.inflate(_margen), const Radius.circular(18));

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  bool hitTestSelf(Offset position) =>
      !(pasaToques && _hueco.inflate(_margen).contains(position));

  @override
  void paint(PaintingContext context, Offset offset) {
    final canvas = context.canvas;
    final forma = _forma(_dibujo).shift(offset);
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(offset & size)
        ..addRRect(forma),
      Paint()..color = _velo,
    );
    canvas.drawRRect(
      forma,
      Paint()
        ..color = _anillo
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }
}
