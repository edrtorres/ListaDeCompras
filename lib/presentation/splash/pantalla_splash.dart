import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../app/dependencias.dart';
import '../inicio/pantalla_inicio.dart';
import '../tema/colores.dart';
import '../tema/fuentes.dart';
import '../tema/tema_app.dart';
import 'iconos_splash.dart';
import '../textos/textos_app.dart';

/// Splash 3D oscuro del diseño. Anima la bolsa, los chips y la tarjeta de
/// presupuesto mientras se abre la base de datos, y luego pasa a Mis listas.
/// Tocar la pantalla lo salta en cuanto la app está lista.
class PantallaSplash extends ConsumerStatefulWidget {
  const PantallaSplash({super.key});

  /// Duración de la entrada animada.
  static const duracion = Duration(milliseconds: 2900);

  @override
  ConsumerState<PantallaSplash> createState() => _PantallaSplashState();
}

class _PantallaSplashState extends ConsumerState<PantallaSplash>
    with TickerProviderStateMixin {
  late final AnimationController _entrada = AnimationController(
    vsync: this,
    duration: PantallaSplash.duracion,
  );
  late final AnimationController _flotar = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  );
  bool _navegado = false;

  @override
  void initState() {
    super.initState();
    _entrada.addStatusListener((estado) {
      if (estado == AnimationStatus.completed) _irAInicio();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_entrada.isAnimating || _entrada.isCompleted) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      // Reducir movimiento: todo en su lugar final, sin flotar.
      _entrada.value = 1;
      _irAInicio();
    } else {
      _entrada.forward();
      _flotar.repeat();
    }
  }

  @override
  void dispose() {
    _entrada.dispose();
    _flotar.dispose();
    super.dispose();
  }

  Future<void> _irAInicio() async {
    if (_navegado) return;
    // Espera a la base de datos; si falla, igual entra y el error se ve después.
    await ref.read(inicializacionProvider.future).catchError((_) {});
    if (!mounted || _navegado) return;
    _navegado = true;
    unawaited(
      Navigator.of(context).pushReplacement(
        PageRouteBuilder<void>(
          transitionDuration: const Duration(milliseconds: 500),
          pageBuilder: (_, _, _) => const PantallaInicio(),
          transitionsBuilder: (_, animacion, _, hijo) =>
              FadeTransition(opacity: animacion, child: hijo),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Empieza a abrir la base de datos mientras corre la animación.
    ref.watch(inicializacionProvider);

    // El splash conserva su tema oscuro y los íconos claros de las barras,
    // aunque el resto de la app sea claro.
    return Theme(
      data: TemaApp.splash,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: Colors.transparent,
        ),
        child: Scaffold(
          body: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _irAInicio,
            child: Semantics(
              label: context.t.tocaParaEntrar,
              button: true,
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(0, -.22),
                    radius: .9,
                    colors: [
                      Colores.fondoSplashCentro,
                      Colores.fondoSplashMedio,
                      Colores.fondoSplashBorde,
                    ],
                    stops: [0, .45, 1],
                  ),
                ),
                child: SafeArea(
                  child: Center(
                    child: FittedBox(
                      child: SizedBox(
                        width: 390,
                        height: 800,
                        child: AnimatedBuilder(
                          animation: Listenable.merge([_entrada, _flotar]),
                          builder: (context, _) => _Escena(
                            t: _entrada.value,
                            flotar: _flotar.value,
                            version: ref.watch(versionAppProvider).value,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Dibuja la escena para un instante [t] de la entrada (0 a 1).
class _Escena extends StatelessWidget {
  const _Escena({required this.t, required this.flotar, this.version});

  final double t;
  final double flotar;
  final String? version;

  static const _ms = 2900.0;

  /// Progreso de un tramo que empieza en [inicio] ms y dura [largo] ms.
  double _tramo(double inicio, double largo, [Curve curva = Curves.easeOut]) {
    final local = ((t * _ms - inicio) / largo).clamp(0.0, 1.0);
    return curva.transform(local);
  }

  static const _rebote = Cubic(.2, 1.4, .4, 1);
  static const _pop = Cubic(.2, 1.5, .4, 1);

  @override
  Widget build(BuildContext context) {
    final bolsa = _tramo(0, 700, _rebote);
    final texto = _tramo(900, 600);
    final tarjeta = _tramo(1200, 600);
    final barra = _tramo(1500, 1400, const Cubic(.3, 0, .2, 1));
    final onda = math.sin(flotar * 2 * math.pi);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        const Positioned.fill(
          child: ExcludeSemantics(child: CustomPaint(painter: _Decoracion())),
        ),
        // Bolsa con un leve giro en 3D.
        Positioned(
          left: 95,
          top: 210,
          child: Opacity(
            opacity: _tramo(0, 300),
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0015)
                ..translateByDouble(0, -60 * (1 - bolsa) + onda * 3, 0, 1)
                ..rotateY(onda * 0.18)
                ..rotateX(-0.08 + onda * 0.04)
                ..scaleByDouble(0.8 + 0.2 * bolsa, 0.8 + 0.2 * bolsa, 1, 1),
              child: SvgPicture.asset(
                'assets/imagenes/bolsa_splash.svg',
                width: 200,
                height: 200,
                semanticsLabel: context.t.bolsaDeCompras,
              ),
            ),
          ),
        ),
        for (final (i, chip) in _chips.indexed)
          Positioned(
            left: chip.x,
            top: chip.y,
            child: _Aparece(
              progreso: _tramo(500 + i * 150.0, 500, _pop),
              giro: chip.giro,
              flotar: math.sin((flotar + i * .17) * 2 * math.pi) * -6,
              child: chip.hijo,
            ),
          ),
        Positioned(
          left: 20,
          right: 20,
          top: 494,
          child: _Sube(
            progreso: texto,
            child: Column(
              children: [
                Text(
                  context.t.tituloSplash,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: Fuentes.titulos,
                    fontSize: 44,
                    height: 1.05,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  context.t.lemaSplash,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colores.textoSuave),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          left: 24,
          right: 24,
          top: 658,
          child: _Sube(
            progreso: tarjeta,
            child: _TarjetaPresupuesto(relleno: barra),
          ),
        ),
        if (version != null)
          Positioned(
            left: 0,
            right: 0,
            bottom: 18,
            child: Text(
              context.t.version(version!),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: Color(0xFFBFD6C6)),
            ),
          ),
      ],
    );
  }
}

class _Chip {
  const _Chip(this.x, this.y, this.hijo, [this.giro = 0]);
  final double x;
  final double y;
  final Widget hijo;
  final double giro;
}

final _chips = <_Chip>[
  const _Chip(44, 148, _ChipIcono(IconosSplash.manzana)),
  const _Chip(291, 130, _ChipIcono(IconosSplash.botella)),
  const _Chip(30, 402, _ChipIcono(IconosSplash.pan)),
  const _Chip(301, 393, _ChipIcono(IconosSplash.huevo)),
  const _Chip(236, 218, _Etiqueta.precio(), 9),
  const _Chip(62, 344, _Etiqueta.producto(), -8),
];

/// Entrada con "pop" y flote continuo.
class _Aparece extends StatelessWidget {
  const _Aparece({
    required this.progreso,
    required this.giro,
    required this.flotar,
    required this.child,
  });

  final double progreso;
  final double giro;
  final double flotar;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final escala = 0.4 + 0.6 * progreso;
    return Opacity(
      opacity: progreso.clamp(0.0, 1.0),
      child: Transform.translate(
        offset: Offset(0, progreso >= 1 ? flotar : 0),
        child: Transform.rotate(
          angle: giro * math.pi / 180,
          child: Transform.scale(scale: escala, child: child),
        ),
      ),
    );
  }
}

class _Sube extends StatelessWidget {
  const _Sube({required this.progreso, required this.child});

  final double progreso;
  final Widget child;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: progreso,
    child: Transform.translate(
      offset: Offset(0, 24 * (1 - progreso)),
      child: child,
    ),
  );
}

class _ChipIcono extends StatelessWidget {
  const _ChipIcono(this.svg);

  final String svg;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: .12),
        border: Border.all(color: Colors.white.withValues(alpha: .22)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Container(
        width: 48,
        height: 48,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFFFFF), Color(0xFFE2EEE6)],
          ),
        ),
        child: ExcludeSemantics(
          child: SvgPicture.string(svg, width: 28, height: 28),
        ),
      ),
    );
  }
}

class _Etiqueta extends StatelessWidget {
  const _Etiqueta.precio() : _esPrecio = true;
  const _Etiqueta.producto() : _esPrecio = false;

  final bool _esPrecio;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: _esPrecio ? Colores.degradadoLima : null,
        color: _esPrecio ? null : Colors.white.withValues(alpha: .9),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: _esPrecio
          // Monto ilustrativo del diseño, ya en el formato de RN-53.
          ? const Text(
              'L 98.00',
              style: TextStyle(
                fontFamily: Fuentes.titulos,
                color: Colores.sobreLima,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_rounded, size: 16, color: Colores.verdeMarca),
                SizedBox(width: 6),
                Text(
                  context.t.leche,
                  style: TextStyle(
                    fontFamily: Fuentes.titulos,
                    color: Color(0xFF1F5C3A),
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
    );
  }
}

class _TarjetaPresupuesto extends StatelessWidget {
  const _TarjetaPresupuesto({required this.relleno});

  final double relleno;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: Colors.white.withValues(alpha: .08),
        border: Border.all(color: Colors.white.withValues(alpha: .18)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 30,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Cifras ilustrativas del diseño, ya en el formato de RN-53.
          Row(
            children: [
              Expanded(
                child: Text(
                  context.t.presupuestoEjemplo,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13, color: Color(0xFFE3F0E7)),
                ),
              ),
              SizedBox(width: 8),
              Flexible(
                child: Text(
                  context.t.teQuedanEjemplo,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colores.lima,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            height: 8,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              color: Colors.white.withValues(alpha: .14),
            ),
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: 0.73 * relleno,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  gradient: Colores.degradadoProgreso,
                  boxShadow: const [
                    BoxShadow(color: Color(0x9996E650), blurRadius: 12),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Órbitas y destellos del fondo.
class _Decoracion extends CustomPainter {
  const _Decoracion();

  @override
  void paint(Canvas canvas, Size size) {
    const centro = Offset(195, 312);
    final linea = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = Colores.orbita.withValues(alpha: .45);
    canvas.drawCircle(centro, 150, linea);
    canvas.drawCircle(centro, 310, linea);
    // Órbita punteada.
    const pasos = 120;
    for (var i = 0; i < pasos; i += 2) {
      final a = i * 2 * math.pi / pasos;
      final b = (i + 0.6) * 2 * math.pi / pasos;
      canvas.drawArc(
        Rect.fromCircle(center: centro, radius: 230),
        a,
        b - a,
        false,
        linea,
      );
    }

    final destello = Paint()..color = Colores.estrella;
    for (final (x, y, r) in [
      (220.0, 200.0, 7.0),
      (82.0, 284.0, 8.0),
      (97.0, 307.0, 5.0),
      (294.0, 362.0, 7.0),
    ]) {
      final ruta = Path()
        ..moveTo(x, y - r)
        ..quadraticBezierTo(x, y, x + r, y)
        ..quadraticBezierTo(x, y, x, y + r)
        ..quadraticBezierTo(x, y, x - r, y)
        ..quadraticBezierTo(x, y, x, y - r);
      canvas.drawPath(ruta, destello);
    }

    final punto = Paint()
      ..color = const Color(0xFF9FD7A8).withValues(alpha: .45);
    for (final (x, y, r) in [
      (123.0, 148.0, 3.0),
      (347.0, 222.0, 3.0),
      (281.0, 432.0, 2.5),
      (155.0, 419.0, 2.5),
      (204.0, 213.0, 2.0),
    ]) {
      canvas.drawCircle(Offset(x, y), r, punto);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
