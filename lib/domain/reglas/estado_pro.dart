import '../constantes/valores_configurables.dart';
import '../entidades/tienda.dart';

/// Fuente única de límites según el estado Pro (RN-70).
abstract final class EstadoPro {
  static bool puedeCrearLista({required int activas, required bool esPro}) =>
      esPro || activas < ValoresConfigurables.maxListasGratis;

  static bool puedeCrearTienda({required int activas, required bool esPro}) =>
      esPro || activas < ValoresConfigurables.maxTiendasGratis;

  /// RN-73: el detalle del reparto solo se muestra en Pro.
  static bool repartoDisponible({required bool esPro}) => esPro;

  /// Texto de lo que incluye la versión gratis (tabla Gratis y Pro).
  static const resumenGratis =
      '${ValoresConfigurables.maxListasGratis} listas, '
      '${ValoresConfigurables.maxTiendasGratis} tiendas y comparador en un '
      'solo lugar.';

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
