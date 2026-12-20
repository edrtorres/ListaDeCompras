import 'package:flutter/material.dart';

/// Paleta del diseño. Solo la leen el tema (`tema_app.dart`) y el splash.
///
/// Las pantallas de la app NO usan estas constantes: toman los colores de
/// `Theme.of(context).colorScheme` y de `context.coloresApp`.
abstract final class Colores {
  // ── Splash 3D oscuro (no cambia) ──────────────────────────────────────
  static const fondoSplashCentro = Color(0xFF2C7A4D);
  static const fondoSplashMedio = Color(0xFF165534);
  static const fondoSplashBorde = Color(0xFF0B3320);
  static const orbita = Color(0xFF4C9A6A);
  static const estrella = Color(0xFFB9E86A);
  static const textoSplash = Color(0xFFF2F8F3);
  static const textoSuave = Color(0xFFCFE3D5);
  static const lima = Color(0xFFCFE97A);
  static const limaClaro = Color(0xFFD9F27E);
  static const limaOscuro = Color(0xFFA9DB4A);
  static const sobreLima = Color(0xFF123D27);
  static const progresoInicio = Color(0xFF5BD13A);
  static const progresoFin = Color(0xFFB5EC4F);
  static const verdeMarca = Color(0xFF2F7A4F);

  static const degradadoLima = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [limaClaro, limaOscuro],
  );

  static const degradadoProgreso = LinearGradient(
    colors: [progresoInicio, progresoFin],
  );

  // ── App clara (todas las pantallas después del splash) ────────────────
  /// Fondo menta casi blanco: arriba un poco más verde, abajo casi blanco.
  static const mentaArriba = Color(0xFFE3F1E8);
  static const mentaMedio = Color(0xFFEFF7F2);
  static const mentaAbajo = Color(0xFFF7FBF8);

  /// Anillos suaves del fondo.
  static const anillo = Color(0xFF9CC7AE);

  /// Tarjetas y barra inferior.
  static const blanco = Color(0xFFFFFFFF);
  static const borde = Color(0xFFDCEBE1);

  /// Texto principal verde muy oscuro y secundario gris verdoso
  /// (contraste ≥ 4.5:1 sobre el fondo menta).
  static const textoOscuro = Color(0xFF0F3B24);
  static const textoGrisVerde = Color(0xFF52705F);

  /// Verde intenso: ícono y botones principales (texto blanco encima).
  static const verdeIntenso = Color(0xFF1E8048);
  static const verdeIntensoClaro = Color(0xFF2A9A57);

  /// Verde lima: etiquetas de precio y barras de progreso.
  static const limaVivo = Color(0xFFA6E640);
  static const limaVivoOscuro = Color(0xFF86D12C);
  static const sobreLimaVivo = Color(0xFF123D27);

  /// Avisos (presupuesto cerca del límite).
  static const alertaClara = Color(0xFF9A5B00);
}
