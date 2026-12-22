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

  /// Fondo verde salvia perla (Edwin, 2026-12-21: volver a este en lugar
  /// del verde bosque). El tono de arriba es el más oscuro posible para que
  /// el texto gris verdoso mantenga contraste ≥ 4.5:1.
  static const salviaArriba = Color(0xFFE4ECE6);
  static const salviaMedio = Color(0xFFEBF1EC);
  static const salviaAbajo = Color(0xFFF2F6F3);

  /// Anillos del fondo en tono salvia.
  static const anilloSalvia = Color(0xFFB5C8BB);

  /// Tarjetas y barra inferior.
  static const blanco = Color(0xFFFFFFFF);
  static const borde = Color(0xFFDCEBE1);

  /// Tarjetas verde menta (Edwin, 2026-12-21): más claras arriba y más
  /// verdes abajo, como si la luz viniera de arriba (efecto 3D). El texto
  /// gris verdoso mantiene contraste ≥ 4.5:1 sobre el tono más oscuro.
  static const tarjetaArriba = Color(0xFFF2FAF5);
  static const tarjetaAbajo = Color(0xFFD9EFE1);

  /// Hojas inferiores, diálogos y menús: verde menta, nunca blancos (Edwin,
  /// 2026-12-21). El texto gris verdoso mantiene contraste ≥ 4.5:1.
  static const hoja = Color(0xFFE6F3EA);

  /// Texto principal verde muy oscuro y secundario gris verdoso
  /// (contraste ≥ 4.5:1 sobre el fondo menta).
  static const textoOscuro = Color(0xFF0F3B24);
  static const textoGrisVerde = Color(0xFF52705F);

  /// Verde intenso: ícono y botones principales (texto blanco encima).
  static const verdeIntenso = Color(0xFF1E8048);

  /// Texto de los botones de texto ("Cancelar", "Ahora no"): verde un poco
  /// más oscuro para pasar 4.5:1 sobre las hojas y las tarjetas menta.
  static const verdeTexto = Color(0xFF186B3C);
  static const verdeIntensoClaro = Color(0xFF2A9A57);

  /// Verde lima: etiquetas de precio y barras de progreso.
  static const limaVivo = Color(0xFFA6E640);
  static const limaVivoOscuro = Color(0xFF86D12C);
  static const sobreLimaVivo = Color(0xFF123D27);

  /// Avisos (presupuesto cerca del límite).
  static const alertaClara = Color(0xFF9A5B00);

  // ── App oscura (RN-57) ────────────────────────────────────────────────
  /// Fondo verde bosque muy oscuro, nunca negro puro ni gris.
  static const bosqueArriba = Color(0xFF143A27);
  static const bosqueMedio = Color(0xFF0E2C1D);
  static const bosqueAbajo = Color(0xFF0A2116);

  /// Anillos del fondo oscuro y asa de las hojas.
  static const anilloBosque = Color(0xFF2C5C42);

  /// Tarjetas de cristal verde oscuro: más claras arriba (luz de arriba).
  static const tarjetaOscuraArriba = Color(0xFF21503A);
  static const tarjetaOscuraAbajo = Color(0xFF173D2B);

  /// Hojas inferiores, diálogos y menús en modo oscuro.
  static const hojaOscura = Color(0xFF15372A);

  /// Campos y chips (más claro que la hoja) y cajas dentro de las hojas.
  static const campoOscuro = Color(0xFF1E4734);
  static const cajaOscura = Color(0xFF24533D);

  /// Bordes y líneas en modo oscuro.
  static const bordeOscuro = Color(0xFF305E47);

  /// Texto blanco verdoso y gris verde claro (contraste ≥ 4.5:1 sobre las
  /// tarjetas y las hojas oscuras).
  static const textoClaro = Color(0xFFE6F2EA);
  static const textoGrisClaro = Color(0xFFA9C6B3);

  /// Verde de botones e íconos: más claro para leerse sobre el fondo oscuro
  /// (con ícono verde muy oscuro encima).
  static const verdeClaro = Color(0xFF63CF91);
  static const verdeClaroArriba = Color(0xFF7ADBA2);
  static const sobreVerdeClaro = Color(0xFF06301A);

  /// Texto de los botones de texto sobre las hojas oscuras.
  static const verdeTextoClaro = Color(0xFF8EDDB0);

  /// Avisos (presupuesto cerca del límite) en modo oscuro.
  static const alertaOscura = Color(0xFFF2B65A);
}
