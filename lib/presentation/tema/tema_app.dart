import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'colores.dart';
import 'fuentes.dart';

/// Temas de la app.
///
/// - [claro]: todas las pantallas después del splash (menta, tarjetas blancas,
///   verde intenso y lima). Es el `theme` del `MaterialApp`.
/// - [splash]: solo envuelve al splash 3D oscuro.
///
/// Los colores que no caben en [ColorScheme] (fondo, anillos, sombras y
/// degradados) viven en [ColoresApp]. Los widgets no escriben colores a mano.
abstract final class TemaApp {
  static ThemeData get claro {
    final esquema =
        ColorScheme.fromSeed(
          seedColor: Colores.verdeIntenso,
          brightness: Brightness.light,
        ).copyWith(
          primary: Colores.verdeIntenso,
          onPrimary: Colores.blanco,
          secondary: Colores.limaVivo,
          onSecondary: Colores.sobreLimaVivo,
          tertiary: Colores.alertaClara,
          surface: Colores.mentaAbajo,
          onSurface: Colores.textoOscuro,
          onSurfaceVariant: Colores.textoGrisVerde,
          surfaceContainerLowest: Colores.blanco,
          outlineVariant: Colores.borde,
          inverseSurface: Colores.textoOscuro,
          onInverseSurface: Colores.blanco,
        );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: esquema,
      fontFamily: Fuentes.texto,
      // El fondo lo pinta FondoApp.
      scaffoldBackgroundColor: Colors.transparent,
    );

    return base.copyWith(
      extensions: const [ColoresApp.claro],
      textTheme: _conTitulos(base.textTheme)
          .apply(bodyColor: esquema.onSurface, displayColor: esquema.onSurface)
          .copyWith(
            headlineMedium: base.textTheme.headlineMedium?.copyWith(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              color: esquema.onSurface,
            ),
          ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: esquema.inverseSurface,
        contentTextStyle: TextStyle(
          fontFamily: Fuentes.texto,
          color: esquema.onInverseSurface,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.transparent,
        elevation: 0,
        indicatorColor: esquema.primary.withValues(alpha: .12),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (estados) => TextStyle(
            fontFamily: Fuentes.texto,
            fontSize: 12,
            fontWeight: estados.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w400,
            color: estados.contains(WidgetState.selected)
                ? esquema.primary
                : esquema.onSurfaceVariant,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (estados) => IconThemeData(
            color: estados.contains(WidgetState.selected)
                ? esquema.primary
                : esquema.onSurfaceVariant,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: esquema.surfaceContainerLowest,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        hintStyle: TextStyle(color: esquema.onSurfaceVariant),
        helperStyle: TextStyle(color: esquema.onSurfaceVariant),
        helperMaxLines: 2,
        errorMaxLines: 2,
        border: _borde(esquema.outlineVariant),
        enabledBorder: _borde(esquema.outlineVariant),
        focusedBorder: _borde(esquema.primary, ancho: 2),
        errorBorder: _borde(esquema.error),
        focusedErrorBorder: _borde(esquema.error, ancho: 2),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: esquema.surfaceContainerLowest,
        selectedColor: esquema.primary,
        disabledColor: esquema.surfaceContainerLowest,
        side: WidgetStateBorderSide.resolveWith(
          (estados) => BorderSide(
            color: estados.contains(WidgetState.selected)
                ? esquema.primary
                : esquema.outlineVariant,
          ),
        ),
        shape: const StadiumBorder(),
        showCheckmark: false,
        // El chip resuelve el color por estado: debe ser un WidgetStateColor.
        labelStyle: TextStyle(
          fontFamily: Fuentes.texto,
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: WidgetStateColor.resolveWith(
            (estados) => estados.contains(WidgetState.selected)
                ? esquema.onPrimary
                : esquema.onSurface,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: esquema.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        titleTextStyle: TextStyle(
          fontFamily: Fuentes.titulos,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: esquema.onSurface,
        ),
        contentTextStyle: TextStyle(
          fontFamily: Fuentes.texto,
          fontSize: 15,
          height: 1.4,
          color: esquema.onSurfaceVariant,
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: esquema.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: TextStyle(
          fontFamily: Fuentes.texto,
          fontSize: 15,
          color: esquema.onSurface,
        ),
      ),
      pageTransitionsTheme: _transiciones,
    );
  }

  static OutlineInputBorder _borde(Color color, {double ancho = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: ancho),
      );

  /// Tema del splash 3D oscuro (el splash pinta sus propios colores).
  static ThemeData get splash {
    final esquema = ColorScheme.fromSeed(
      seedColor: Colores.verdeMarca,
      brightness: Brightness.dark,
    ).copyWith(primary: Colores.lima, onPrimary: Colores.sobreLima);
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: esquema,
      fontFamily: Fuentes.texto,
      scaffoldBackgroundColor: Colores.fondoSplashBorde,
    );
    return base.copyWith(
      textTheme: _conTitulos(base.textTheme).apply(
        bodyColor: Colores.textoSplash,
        displayColor: Colores.textoSplash,
      ),
      pageTransitionsTheme: _transiciones,
    );
  }

  /// Space Grotesk en títulos y números grandes (display, headline y
  /// titleLarge), como en el diseño; Inter en el resto.
  static TextTheme _conTitulos(TextTheme t) {
    TextStyle? titulo(TextStyle? e) => e?.copyWith(fontFamily: Fuentes.titulos);
    return t.copyWith(
      displayLarge: titulo(t.displayLarge),
      displayMedium: titulo(t.displayMedium),
      displaySmall: titulo(t.displaySmall),
      headlineLarge: titulo(t.headlineLarge),
      headlineMedium: titulo(t.headlineMedium),
      headlineSmall: titulo(t.headlineSmall),
      titleLarge: titulo(t.titleLarge),
    );
  }

  static const _transiciones = PageTransitionsTheme(
    builders: {TargetPlatform.android: FadeForwardsPageTransitionsBuilder()},
  );
}

/// Colores del tema que no son parte de [ColorScheme].
@immutable
class ColoresApp extends ThemeExtension<ColoresApp> {
  const ColoresApp({
    required this.fondo,
    required this.anillo,
    required this.sombraTarjeta,
    required this.botonPrincipal,
    required this.sombraBotonPrincipal,
    required this.progreso,
    required this.pistaProgreso,
    required this.barraInferior,
    required this.estiloBarrasSistema,
  });

  /// Fondo de todas las pantallas.
  final Gradient fondo;

  /// Anillos decorativos del fondo.
  final Color anillo;

  /// Sombra suave de las tarjetas.
  final List<BoxShadow> sombraTarjeta;

  /// Relleno de los botones principales (verde intenso).
  final Gradient botonPrincipal;
  final List<BoxShadow> sombraBotonPrincipal;

  /// Barras de progreso y presupuesto (lima) y el fondo de la barra.
  final Gradient progreso;
  final Color pistaProgreso;

  /// Fondo de la barra de navegación inferior.
  final Color barraInferior;

  /// Íconos de la barra de estado y de navegación de Android.
  final SystemUiOverlayStyle estiloBarrasSistema;

  static const claro = ColoresApp(
    fondo: RadialGradient(
      center: Alignment(0, -1),
      radius: 1.3,
      colors: [Colores.mentaArriba, Colores.mentaMedio, Colores.mentaAbajo],
      stops: [0, .48, 1],
    ),
    anillo: Colores.anillo,
    sombraTarjeta: [
      BoxShadow(
        color: Color(0x141F5C3A), // Colores.sombra al 8 %
        blurRadius: 24,
        offset: Offset(0, 8),
      ),
    ],
    botonPrincipal: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Colores.verdeIntensoClaro, Colores.verdeIntenso],
    ),
    sombraBotonPrincipal: [
      BoxShadow(
        color: Color(0x591E8048), // Colores.verdeIntenso al 35 %
        blurRadius: 22,
        offset: Offset(0, 8),
      ),
    ],
    progreso: LinearGradient(
      colors: [Colores.limaVivoOscuro, Colores.limaVivo],
    ),
    pistaProgreso: Color(0x1F1E8048), // Colores.verdeIntenso al 12 %
    barraInferior: Color(0xEBFFFFFF), // blanco al 92 %
    estiloBarrasSistema: SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  @override
  ColoresApp copyWith({
    Gradient? fondo,
    Color? anillo,
    List<BoxShadow>? sombraTarjeta,
    Gradient? botonPrincipal,
    List<BoxShadow>? sombraBotonPrincipal,
    Gradient? progreso,
    Color? pistaProgreso,
    Color? barraInferior,
    SystemUiOverlayStyle? estiloBarrasSistema,
  }) => ColoresApp(
    fondo: fondo ?? this.fondo,
    anillo: anillo ?? this.anillo,
    sombraTarjeta: sombraTarjeta ?? this.sombraTarjeta,
    botonPrincipal: botonPrincipal ?? this.botonPrincipal,
    sombraBotonPrincipal: sombraBotonPrincipal ?? this.sombraBotonPrincipal,
    progreso: progreso ?? this.progreso,
    pistaProgreso: pistaProgreso ?? this.pistaProgreso,
    barraInferior: barraInferior ?? this.barraInferior,
    estiloBarrasSistema: estiloBarrasSistema ?? this.estiloBarrasSistema,
  );

  @override
  ColoresApp lerp(ColoresApp? other, double t) {
    if (other == null) return this;
    return ColoresApp(
      fondo: Gradient.lerp(fondo, other.fondo, t)!,
      anillo: Color.lerp(anillo, other.anillo, t)!,
      sombraTarjeta: BoxShadow.lerpList(sombraTarjeta, other.sombraTarjeta, t)!,
      botonPrincipal: Gradient.lerp(botonPrincipal, other.botonPrincipal, t)!,
      sombraBotonPrincipal: BoxShadow.lerpList(
        sombraBotonPrincipal,
        other.sombraBotonPrincipal,
        t,
      )!,
      progreso: Gradient.lerp(progreso, other.progreso, t)!,
      pistaProgreso: Color.lerp(pistaProgreso, other.pistaProgreso, t)!,
      barraInferior: Color.lerp(barraInferior, other.barraInferior, t)!,
      estiloBarrasSistema: t < .5
          ? estiloBarrasSistema
          : other.estiloBarrasSistema,
    );
  }
}

/// Acceso corto: `context.coloresApp.fondo`.
extension ColoresAppContexto on BuildContext {
  ColoresApp get coloresApp => Theme.of(this).extension<ColoresApp>()!;
}
