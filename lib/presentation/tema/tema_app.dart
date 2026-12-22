import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'colores.dart';
import 'fuentes.dart';

/// Temas de la app.
///
/// - [claro]: todas las pantallas después del splash (salvia, tarjetas de
///   cristal menta, verde intenso y lima). Es el `theme` del `MaterialApp`.
/// - [oscuro]: las mismas pantallas en modo oscuro (RN-57): verde bosque,
///   tarjetas de cristal verde oscuro, verde claro y lima. Es el `darkTheme`.
/// - [splash]: solo envuelve al splash 3D oscuro.
///
/// Los colores que no caben en [ColorScheme] (fondo, anillos, sombras y
/// degradados) viven en [ColoresApp]. Los widgets no escriben colores a mano.
abstract final class TemaApp {
  static ThemeData get claro => _construir(_Paleta.claro);

  /// RN-57: modo oscuro.
  static ThemeData get oscuro => _construir(_Paleta.oscuro);

  static ThemeData _construir(_Paleta p) {
    final esquema =
        ColorScheme.fromSeed(
          seedColor: p.primario,
          brightness: p.brillo,
        ).copyWith(
          primary: p.primario,
          onPrimary: p.sobrePrimario,
          secondary: Colores.limaVivo,
          onSecondary: Colores.sobreLimaVivo,
          tertiary: p.alerta,
          surface: p.superficie,
          onSurface: p.texto,
          onSurfaceVariant: p.textoSuave,
          // Campos y chips: más claros que la hoja, nunca blancos.
          surfaceContainerLowest: p.campo,
          // Cajas dentro de las hojas.
          surfaceContainerLow: p.caja,
          outlineVariant: p.borde,
          inverseSurface: p.texto,
          onInverseSurface: p.superficie,
        );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: esquema,
      fontFamily: Fuentes.texto,
      // El fondo lo pinta FondoApp.
      scaffoldBackgroundColor: Colors.transparent,
    );

    return base.copyWith(
      extensions: [p.extra],
      textTheme: _conTitulos(base.textTheme)
          .apply(bodyColor: esquema.onSurface, displayColor: esquema.onSurface)
          .copyWith(
            headlineMedium: base.textTheme.headlineMedium?.copyWith(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              color: esquema.onSurface,
            ),
          ),
      // Las barras de título van directo sobre el fondo.
      appBarTheme: AppBarTheme(
        systemOverlayStyle: p.extra.estiloBarrasSistema,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: p.extra.textoSobreFondo,
        titleTextStyle: TextStyle(
          fontFamily: Fuentes.titulos,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: p.extra.textoSobreFondo,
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
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: p.verdeTexto),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.hoja,
        modalBackgroundColor: p.hoja,
        surfaceTintColor: Colors.transparent,
        dragHandleColor: p.extra.anillo,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.hoja,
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
        color: p.hoja,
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

/// Los colores que cambian entre el modo claro y el oscuro (RN-57).
final class _Paleta {
  const _Paleta({
    required this.brillo,
    required this.primario,
    required this.sobrePrimario,
    required this.alerta,
    required this.superficie,
    required this.texto,
    required this.textoSuave,
    required this.campo,
    required this.caja,
    required this.borde,
    required this.hoja,
    required this.verdeTexto,
    required this.extra,
  });

  final Brightness brillo;
  final Color primario;
  final Color sobrePrimario;
  final Color alerta;
  final Color superficie;
  final Color texto;
  final Color textoSuave;
  final Color campo;
  final Color caja;
  final Color borde;
  final Color hoja;
  final Color verdeTexto;
  final ColoresApp extra;

  static const claro = _Paleta(
    brillo: Brightness.light,
    primario: Colores.verdeIntenso,
    sobrePrimario: Colores.blanco,
    alerta: Colores.alertaClara,
    superficie: Colores.mentaAbajo,
    texto: Colores.textoOscuro,
    textoSuave: Colores.textoGrisVerde,
    campo: Colores.tarjetaArriba,
    caja: Colores.tarjetaAbajo,
    borde: Colores.borde,
    hoja: Colores.hoja,
    verdeTexto: Colores.verdeTexto,
    extra: ColoresApp.claro,
  );

  static const oscuro = _Paleta(
    brillo: Brightness.dark,
    primario: Colores.verdeClaro,
    sobrePrimario: Colores.sobreVerdeClaro,
    alerta: Colores.alertaOscura,
    superficie: Colores.hojaOscura,
    texto: Colores.textoClaro,
    textoSuave: Colores.textoGrisClaro,
    campo: Colores.campoOscuro,
    caja: Colores.cajaOscura,
    borde: Colores.bordeOscuro,
    hoja: Colores.hojaOscura,
    verdeTexto: Colores.verdeTextoClaro,
    extra: ColoresApp.oscuro,
  );
}

/// Colores del tema que no son parte de [ColorScheme].
@immutable
class ColoresApp extends ThemeExtension<ColoresApp> {
  const ColoresApp({
    required this.fondo,
    required this.anillo,
    required this.sombraTarjeta,
    required this.fondoTarjeta,
    required this.bordeTarjeta,
    required this.botonPrincipal,
    required this.sombraBotonPrincipal,
    required this.progreso,
    required this.pistaProgreso,
    required this.barraInferior,
    required this.bordeBarra,
    required this.textoSobreFondo,
    required this.textoSuaveSobreFondo,
    required this.fondoBase,
    required this.estiloBarrasSistema,
  });

  /// Fondo de todas las pantallas.
  final Gradient fondo;

  /// Anillos decorativos del fondo.
  final Color anillo;

  /// Sombra suave de las tarjetas.
  final List<BoxShadow> sombraTarjeta;

  /// Tarjetas de cristal verde menta con efecto 3D (Edwin, 2026-12-21):
  /// relleno con luz de arriba y un canto biselado (claro arriba, verde
  /// oscuro abajo).
  final Gradient fondoTarjeta;
  final Gradient bordeTarjeta;

  /// Relleno de los botones principales (verde intenso).
  final Gradient botonPrincipal;
  final List<BoxShadow> sombraBotonPrincipal;

  /// Barras de progreso y presupuesto (lima) y el fondo de la barra.
  final Gradient progreso;
  final Color pistaProgreso;

  /// Menú inferior flotante: cristal verde oscuro con un canto claro.
  final Color barraInferior;
  final Color bordeBarra;

  /// Texto e íconos que van directo sobre el fondo salvia (títulos,
  /// flechas, etiquetas de sección). Dentro de tarjetas, hojas y diálogos
  /// se usan los colores normales del esquema.
  final Color textoSobreFondo;
  final Color textoSuaveSobreFondo;

  /// Color sólido de la parte de abajo del fondo: tapa la zona de los
  /// botones de Android y desvanece el contenido antes del menú inferior.
  final Color fondoBase;

  /// Íconos de la barra de estado y de navegación de Android.
  final SystemUiOverlayStyle estiloBarrasSistema;

  static const claro = ColoresApp(
    fondo: RadialGradient(
      center: Alignment(0, -1),
      radius: 1.3,
      colors: [Colores.salviaArriba, Colores.salviaMedio, Colores.salviaAbajo],
      stops: [0, .48, 1],
    ),
    anillo: Colores.anilloSalvia,
    // Efecto 3D: tres capas (contacto, media y ambiente) que hacen que la
    // tarjeta flote sobre el fondo. Al presionarla queda solo la primera.
    sombraTarjeta: [
      BoxShadow(
        color: Color(0x1F1F5C3A), // Colores.sombra al 12 %
        blurRadius: 4,
        offset: Offset(0, 2),
      ),
      BoxShadow(
        color: Color(0x1A1F5C3A), // Colores.sombra al 10 %
        blurRadius: 14,
        offset: Offset(0, 8),
      ),
      BoxShadow(
        color: Color(0x241F5C3A), // Colores.sombra al 14 %
        blurRadius: 34,
        spreadRadius: -8,
        offset: Offset(0, 20),
      ),
    ],
    fondoTarjeta: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xE6F2FAF5), // Colores.tarjetaArriba al 90 %
        Color(0xE6D9EFE1), // Colores.tarjetaAbajo al 90 %
      ],
    ),
    bordeTarjeta: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Color(0xFFFFFFFF), // Colores.blanco: canto iluminado
        Color(0x401F5C3A), // Colores.sombra al 25 %: canto en sombra
      ],
    ),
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
    barraInferior: Color(0xEBFFFFFF), // blanco al 92 % (como antes)
    bordeBarra: Colores.borde,
    textoSobreFondo: Colores.textoOscuro,
    textoSuaveSobreFondo: Colores.textoGrisVerde,
    fondoBase: Colores.salviaAbajo,
    estiloBarrasSistema: estiloBarrasClaro,
  );

  /// RN-57: modo oscuro. Verde bosque, tarjetas de cristal verde oscuro con
  /// el mismo efecto 3D, menú inferior de cristal oscuro y lima igual.
  static const oscuro = ColoresApp(
    fondo: RadialGradient(
      center: Alignment(0, -1),
      radius: 1.3,
      colors: [Colores.bosqueArriba, Colores.bosqueMedio, Colores.bosqueAbajo],
      stops: [0, .48, 1],
    ),
    anillo: Colores.anilloBosque,
    sombraTarjeta: [
      BoxShadow(
        color: Color(0x4D000000), // negro al 30 %
        blurRadius: 4,
        offset: Offset(0, 2),
      ),
      BoxShadow(
        color: Color(0x40000000), // negro al 25 %
        blurRadius: 14,
        offset: Offset(0, 8),
      ),
      BoxShadow(
        color: Color(0x59000000), // negro al 35 %
        blurRadius: 34,
        spreadRadius: -8,
        offset: Offset(0, 20),
      ),
    ],
    fondoTarjeta: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xE621503A), // Colores.tarjetaOscuraArriba al 90 %
        Color(0xE6173D2B), // Colores.tarjetaOscuraAbajo al 90 %
      ],
    ),
    bordeTarjeta: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Color(0x4DB5E8C8), // verde muy claro al 30 %: canto iluminado
        Color(0x66000000), // negro al 40 %: canto en sombra
      ],
    ),
    botonPrincipal: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Colores.verdeClaroArriba, Colores.verdeClaro],
    ),
    sombraBotonPrincipal: [
      BoxShadow(
        color: Color(0x5963CF91), // Colores.verdeClaro al 35 %
        blurRadius: 22,
        offset: Offset(0, 8),
      ),
    ],
    progreso: LinearGradient(
      colors: [Colores.limaVivoOscuro, Colores.limaVivo],
    ),
    pistaProgreso: Color(0x2E63CF91), // Colores.verdeClaro al 18 %
    barraInferior: Color(0xEB12301F), // cristal verde oscuro al 92 %
    bordeBarra: Colores.bordeOscuro,
    textoSobreFondo: Colores.textoClaro,
    textoSuaveSobreFondo: Colores.textoGrisClaro,
    fondoBase: Colores.bosqueAbajo,
    estiloBarrasSistema: estiloBarrasOscuro,
  );

  /// Fondo oscuro: íconos claros en las barras de Android.
  static const estiloBarrasOscuro = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.light,
    systemNavigationBarContrastEnforced: false,
  );

  /// Fondo claro: íconos oscuros en las barras de Android. Sin la capa
  /// oscura que Android pone detrás de los 3 botones.
  static const estiloBarrasClaro = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.dark,
    systemNavigationBarContrastEnforced: false,
  );

  @override
  ColoresApp copyWith({
    Gradient? fondo,
    Color? anillo,
    List<BoxShadow>? sombraTarjeta,
    Gradient? fondoTarjeta,
    Gradient? bordeTarjeta,
    Gradient? botonPrincipal,
    List<BoxShadow>? sombraBotonPrincipal,
    Gradient? progreso,
    Color? pistaProgreso,
    Color? barraInferior,
    Color? bordeBarra,
    Color? textoSobreFondo,
    Color? textoSuaveSobreFondo,
    Color? fondoBase,
    SystemUiOverlayStyle? estiloBarrasSistema,
  }) => ColoresApp(
    fondo: fondo ?? this.fondo,
    anillo: anillo ?? this.anillo,
    sombraTarjeta: sombraTarjeta ?? this.sombraTarjeta,
    fondoTarjeta: fondoTarjeta ?? this.fondoTarjeta,
    bordeTarjeta: bordeTarjeta ?? this.bordeTarjeta,
    botonPrincipal: botonPrincipal ?? this.botonPrincipal,
    sombraBotonPrincipal: sombraBotonPrincipal ?? this.sombraBotonPrincipal,
    progreso: progreso ?? this.progreso,
    pistaProgreso: pistaProgreso ?? this.pistaProgreso,
    barraInferior: barraInferior ?? this.barraInferior,
    bordeBarra: bordeBarra ?? this.bordeBarra,
    textoSobreFondo: textoSobreFondo ?? this.textoSobreFondo,
    textoSuaveSobreFondo: textoSuaveSobreFondo ?? this.textoSuaveSobreFondo,
    fondoBase: fondoBase ?? this.fondoBase,
    estiloBarrasSistema: estiloBarrasSistema ?? this.estiloBarrasSistema,
  );

  @override
  ColoresApp lerp(ColoresApp? other, double t) {
    if (other == null) return this;
    return ColoresApp(
      fondo: Gradient.lerp(fondo, other.fondo, t)!,
      anillo: Color.lerp(anillo, other.anillo, t)!,
      sombraTarjeta: BoxShadow.lerpList(sombraTarjeta, other.sombraTarjeta, t)!,
      fondoTarjeta: Gradient.lerp(fondoTarjeta, other.fondoTarjeta, t)!,
      bordeTarjeta: Gradient.lerp(bordeTarjeta, other.bordeTarjeta, t)!,
      botonPrincipal: Gradient.lerp(botonPrincipal, other.botonPrincipal, t)!,
      sombraBotonPrincipal: BoxShadow.lerpList(
        sombraBotonPrincipal,
        other.sombraBotonPrincipal,
        t,
      )!,
      progreso: Gradient.lerp(progreso, other.progreso, t)!,
      pistaProgreso: Color.lerp(pistaProgreso, other.pistaProgreso, t)!,
      barraInferior: Color.lerp(barraInferior, other.barraInferior, t)!,
      bordeBarra: Color.lerp(bordeBarra, other.bordeBarra, t)!,
      textoSobreFondo: Color.lerp(textoSobreFondo, other.textoSobreFondo, t)!,
      textoSuaveSobreFondo: Color.lerp(
        textoSuaveSobreFondo,
        other.textoSuaveSobreFondo,
        t,
      )!,
      fondoBase: Color.lerp(fondoBase, other.fondoBase, t)!,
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
