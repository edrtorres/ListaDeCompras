/// Valores configurables de la app (RN-05).
///
/// Cada constante corresponde a una fila de la tabla «Valores configurables»
/// de las reglas de negocio. Una constante que no esté en esa tabla no debe
/// existir en el código. Las derivadas se calculan a partir de las primarias.
library;

import 'dart:math' as math;

import '../valores/categoria.dart';
import '../valores/unidad.dart';

abstract final class ValoresConfigurables {
  // ---- Dinero (RN-04, RN-53) ----
  static const int escalaMonto = 100;
  static final int decimalesMonto = _log10(escalaMonto);

  // ---- Nombres (RN-10, RN-20, RN-30) ----
  static const int largoMinNombre = 1;
  static const int largoNombreLista = 40;
  static const int largoNombreProducto = 50;
  static const int largoNombreTienda = 40;

  // ---- Listas (RN-12, RN-72) ----
  static const int maxListasGratis = 2;

  // ---- Catálogo en gratis (RN-75, RN-72) ----
  static const int maxProductosGratis = 50;

  // ---- Cantidades (RN-21, RN-34) ----
  static const int escalaCantidad = 1000;
  static final int maxDecimalesCantidad = _log10(escalaCantidad);
  static const int cantidadMin = 1;
  static const int maxCantidadMilesimas = 999000;
  static const Set<Unidad> unidadesPesoVolumen = {
    Unidad.lb,
    Unidad.kg,
    Unidad.litro,
    Unidad.galon,
  };
  static const Set<Unidad> unidadesEnteras = {Unidad.unidad, Unidad.paquete};
  static final Set<Unidad> unidadesValidas = {
    ...unidadesPesoVolumen,
    ...unidadesEnteras,
  };

  // ---- Categorías (RN-23, RN-28): el orden de la lista es el orden fijo ----
  static const List<Categoria> categoriasValidas = Categoria.values;

  // ---- Sugerencias (RN-27) ----
  static const int diasFrecuentes = 60;
  static const int maxSugerencias = 8;

  // ---- Precios (RN-32, RN-33, RN-34, RN-80) ----
  static const int montoMin = 1;
  static const int maxMontoCentavos = 99999999;

  /// Ajuste del usuario.
  static const int diasPrecioViejo = 30;

  /// Exactos y escritos como texto para usarlos con aritmética decimal (RN-55).
  static const String kgPorLb = '0.45359237';
  static const String litrosPorGalon = '3.785411784';

  // ---- Comparador (RN-43, RN-44, RN-73) ----
  /// Ajuste del usuario.
  static const int ahorroMinimoRepartir = 4000;
  static const int minTiendasRepartir = 1;

  /// Ajuste del usuario, entre [minTiendasRepartir] y [maxTiendasRepartirPermitido].
  static const int maxTiendasRepartir = 3;
  static const int maxTiendasRepartirPermitido = 4;
  static const int maxTiendasEvaluadas = 30;

  // ---- Moneda (RN-50, RN-53) ----
  /// Ajuste del usuario: el símbolo se escribe en Ajustes.
  static const String simboloDefecto = 'L';
  static const int largoMaxSimbolo = 4;

  // ---- Compartir por archivo (RN-61 a RN-64) ----
  static const int versionArchivo = 1;
  static const int maxProductosArchivo = 150;

  /// 100 KB, en bytes.
  static const int maxTamanoArchivo = 102400;

  // ---- Versión gratis (RN-71, RN-72) ----
  static const int maxTiendasGratis = 2;

  // ---- Presupuesto y modo compra (RN-86, RN-87) ----
  static const int porcentajeAvisoPresupuesto = 10;
  static const double tamanoMinCasilla = 48;
  static const int segundosDeshacer = 5;

  // ---- Resumen de compras (RN-90 a RN-96) ----
  static const int mesesPanel = 6;
  static const int maxCambiosPrecio = 3;
  static const int maxMasComprados = 5;

  static int _log10(int potenciaDeDiez) =>
      (math.log(potenciaDeDiez) / math.ln10).round();
}
