import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../domain/entidades/panel.dart';
import '../../domain/textos/textos.dart';
import '../../domain/valores/dinero.dart';
import '../../domain/valores/moneda.dart';
import '../tema/fuentes.dart';
import '../textos/textos_app.dart';

/// Duración de una animación, o cero con "reducir movimiento" (RN-97).
Duration _duracion(BuildContext context, int milisegundos) =>
    MediaQuery.disableAnimationsOf(context)
    ? Duration.zero
    : Duration(milliseconds: milisegundos);

/// RN-91 y RN-97: un monto que cuenta desde 0 hasta [dinero].
class CifraAnimada extends StatelessWidget {
  const CifraAnimada({
    super.key,
    required this.dinero,
    required this.moneda,
    this.estilo,
  });

  final Dinero dinero;
  final Moneda moneda;
  final TextStyle? estilo;

  @override
  Widget build(BuildContext context) => Semantics(
    label: dinero.formatear(moneda),
    child: ExcludeSemantics(
      child: TweenAnimationBuilder<int>(
        tween: IntTween(begin: 0, end: dinero.centavos),
        duration: _duracion(context, 1100),
        curve: Curves.easeOutCubic,
        builder: (_, centavos, _) =>
            Text(Dinero(centavos).formatear(moneda), style: estilo),
      ),
    ),
  );
}

/// RN-92: barras del gasto por mes. Las barras crecen al aparecer; tocar una
/// muestra su monto arriba (por defecto, el mes actual).
class GraficoMeses extends StatefulWidget {
  const GraficoMeses({super.key, required this.meses, required this.moneda});

  final List<GastoMes> meses;
  final Moneda moneda;

  @override
  State<GraficoMeses> createState() => _GraficoMesesState();
}

class _GraficoMesesState extends State<GraficoMeses>
    with SingleTickerProviderStateMixin {
  static const _altoMaximo = 120.0;

  late final AnimationController _crecer = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  late int _elegido = widget.meses.length - 1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _crecer.value = 1;
    } else if (!_crecer.isAnimating && _crecer.value == 0) {
      _crecer.forward();
    }
  }

  @override
  void dispose() {
    _crecer.dispose();
    super.dispose();
  }

  String _mes(GastoMes m) => Textos.actual.mesCorto(m.mes);

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final esquema = tema.colorScheme;
    final meses = widget.meses;
    final maximo = meses.fold(0, (a, m) => math.max(a, m.total.centavos));
    final elegido = meses[_elegido.clamp(0, meses.length - 1)];
    final curva = CurvedAnimation(parent: _crecer, curve: Curves.easeOutCubic);

    return Semantics(
      label: [
        context.t.gastoPorMes,
        for (final m in meses)
          context.t.descripcionMes(_mes(m), m.total.formatear(widget.moneda)),
      ].join('. '),
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // El monto del mes elegido.
            AnimatedSwitcher(
              duration: _duracion(context, 250),
              child: Text(
                '${_mes(elegido)} · ${elegido.total.formatear(widget.moneda)}',
                key: ValueKey(_elegido),
                style: tema.textTheme.titleMedium?.copyWith(
                  fontFamily: Fuentes.titulos,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: _altoMaximo,
              child: AnimatedBuilder(
                animation: curva,
                builder: (context, _) => Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final (i, m) in meses.indexed)
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _elegido = i);
                          },
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: Container(
                              width: 22,
                              height: maximo == 0 || m.total.centavos <= 0
                                  ? 0
                                  : math.max(
                                      3,
                                      _altoMaximo *
                                          m.total.centavos /
                                          maximo *
                                          curva.value,
                                    ),
                              decoration: BoxDecoration(
                                color: i == _elegido
                                    ? esquema.primary
                                    : esquema.primary.withValues(alpha: .45),
                                // Solo el extremo de los datos va redondeado.
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(4),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            // Línea base.
            Divider(height: 1, thickness: 1, color: esquema.outlineVariant),
            const SizedBox(height: 6),
            Row(
              children: [
                for (final (i, m) in meses.indexed)
                  Expanded(
                    child: Text(
                      _mes(m),
                      textAlign: TextAlign.center,
                      style: tema.textTheme.labelSmall?.copyWith(
                        color: i == _elegido
                            ? esquema.onSurface
                            : esquema.onSurfaceVariant,
                        fontWeight: i == _elegido
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// RN-93 y RN-95: una fila con su nombre, su valor y una barra horizontal que
/// crece hasta [fraccion] (0 a 1).
class BarraHorizontal extends StatelessWidget {
  const BarraHorizontal({
    super.key,
    required this.etiqueta,
    required this.valor,
    required this.fraccion,
    this.indice = 0,
    this.icono,
  });

  final String etiqueta;
  final String valor;
  final double fraccion;
  final int indice;
  final Widget? icono;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final esquema = tema.colorScheme;
    return Semantics(
      label: '$etiqueta: $valor',
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (icono != null) ...[icono!, const SizedBox(width: 8)],
                  Expanded(
                    child: Text(
                      etiqueta,
                      style: tema.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    valor,
                    style: tema.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: SizedBox(
                  height: 10,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: ColoredBox(
                          color: esquema.primary.withValues(alpha: .12),
                        ),
                      ),
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: fraccion.clamp(0, 1)),
                        duration: _duracion(context, 800 + 90 * indice),
                        curve: Curves.easeOutCubic,
                        builder: (_, valor, _) => FractionallySizedBox(
                          widthFactor: valor,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: esquema.primary,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const SizedBox.expand(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
