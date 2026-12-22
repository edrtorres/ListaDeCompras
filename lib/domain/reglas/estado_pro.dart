import '../constantes/valores_configurables.dart';
import '../entidades/tienda.dart';
import '../textos/textos.dart';

/// Fuente única de límites según el estado Pro (RN-70).
abstract final class EstadoPro {
  static bool puedeCrearLista({required int activas, required bool esPro}) =>
      esPro || activas < ValoresConfigurables.maxListasGratis;

  static bool puedeCrearTienda({required int activas, required bool esPro}) =>
      esPro || activas < ValoresConfigurables.maxTiendasGratis;

  /// RN-75: productos en el catálogo.
  static bool puedeCrearProducto({required int total, required bool esPro}) =>
      esPro || total < ValoresConfigurables.maxProductosGratis;

  /// RN-73: el detalle del reparto (y sus ajustes) solo se usa en Pro.
  static bool repartoDisponible({required bool esPro}) => esPro;

  /// RN-76: repetir una compra terminada.
  static bool repetirDisponible({required bool esPro}) => esPro;

  /// RN-77: enviar una lista como archivo. Importar sí se puede en gratis.
  static bool compartirDisponible({required bool esPro}) => esPro;

  /// RN-93 a RN-97: las métricas de Pro de la pestaña Resumen.
  static bool panelCompletoDisponible({required bool esPro}) => esPro;

  /// Texto de lo que incluye la versión gratis (tabla Gratis y Pro).
  static String get resumenGratis => Textos.actual.resumenGratis;

  // Títulos de la hoja "Pasarme a Pro" (RN-70), uno por función.
  static String get tituloListas => Textos.actual.tituloListas;
  static String get tituloProductos => Textos.actual.tituloProductos;
  static String get tituloTiendas => Textos.actual.tituloTiendas;
  static String get tituloRepetir => Textos.actual.repetirPro;
  static String get tituloCompartir => Textos.actual.tituloCompartir;
  static String get tituloReparto => Textos.actual.tituloRepartir;
  static String get tituloPanel => Textos.actual.tituloPanelPro;

  /// Texto de lo que suma Pro (tabla Gratis y Pro).
  static String get resumenPro => Textos.actual.resumenPro;

  /// RN-72: al bajar a gratis con más de `MAX_TIENDAS_GRATIS` tiendas
  /// activas, quedan activas las que tienen más precios (empate:
  /// alfabético). Devuelve los ids de las que quedan activas.
  static Set<int> tiendasQueQuedanActivas(
    List<({Tienda tienda, int precios})> activas,
  ) {
    final ordenadas = [...activas]
      ..sort((a, b) {
        final precios = b.precios.compareTo(a.precios);
        if (precios != 0) return precios;
        return a.tienda.nombre.compareTo(b.tienda.nombre);
      });
    return {
      for (final t in ordenadas.take(ValoresConfigurables.maxTiendasGratis))
        t.tienda.id,
    };
  }
}
