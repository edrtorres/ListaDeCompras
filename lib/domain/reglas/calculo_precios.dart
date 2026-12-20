import '../comun/fraccion.dart';
import '../constantes/valores_configurables.dart';
import '../entidades/producto.dart';
import '../valores/cantidad.dart';
import '../valores/dinero.dart';
import '../valores/unidad.dart';

/// Cálculos de precios con aritmética exacta (RN-14, RN-25, RN-34, RN-55).
///
/// Nada se redondea a medio camino: cada resultado se redondea una sola vez,
/// al centavo, con la mitad hacia arriba.
abstract final class CalculoPrecios {
  static final _kgPorLb = Fraccion.desdeDecimal(ValoresConfigurables.kgPorLb);
  static final _litrosPorGalon = Fraccion.desdeDecimal(
    ValoresConfigurables.litrosPorGalon,
  );
  static final _escalaCantidad = Fraccion.entero(
    ValoresConfigurables.escalaCantidad,
  );

  /// RN-34: cuántas unidades base (lb, litro o unidad) hay en 1 [unidad].
  /// De kg a lb se divide entre `KG_POR_LB`; de galón a litro se multiplica
  /// por `LITROS_POR_GALON`.
  static Fraccion unidadesBasePor(Unidad unidad) => switch (unidad) {
    Unidad.lb ||
    Unidad.litro ||
    Unidad.unidad ||
    Unidad.paquete => Fraccion.entero(1),
    Unidad.kg => Fraccion.entero(1) / _kgPorLb,
    Unidad.galon => _litrosPorGalon,
  };

  /// RN-14 y RN-55: costo de un producto de la lista = precio estimado de
  /// 1 unidad × cantidad, redondeado una sola vez.
  static Dinero costo(Dinero precioPorUnidad, Cantidad cantidad) {
    final exacto =
        Fraccion.entero(precioPorUnidad.centavos) *
        Fraccion.entero(cantidad.milesimas) /
        _escalaCantidad;
    return Dinero(exacto.redondearMitadArriba());
  }

  /// RN-34: precio por unidad base, exacto y sin redondear. Solo sirve para
  /// ordenar; nunca se guarda.
  static Fraccion porUnidadBase(PrecioCatalogo precio) {
    final cantidadBase =
        Fraccion.entero(precio.cantidadMilesimas) /
        _escalaCantidad *
        unidadesBasePor(precio.unidad);
    return Fraccion.entero(precio.montoCentavos) / cantidadBase;
  }

  /// RN-25: precio estimado de 1 [unidadLista] tomado del catálogo.
  ///
  /// Usa el precio por unidad base más bajo entre los de la misma dimensión
  /// que [unidadLista] (en empate, el más reciente) y lo lleva a 1 unidad de
  /// la lista en un solo paso (RN-55). Null si no hay precios de esa dimensión.
  static Dinero? estimadoDesdeCatalogo(
    List<PrecioCatalogo> precios,
    Unidad unidadLista,
  ) {
    PrecioCatalogo? mejor;
    Fraccion? mejorPorBase;
    for (final precio in precios) {
      if (precio.unidad.dimension != unidadLista.dimension) continue;
      final porBase = porUnidadBase(precio);
      final gana =
          mejorPorBase == null ||
          porBase < mejorPorBase ||
          (porBase == mejorPorBase && precio.fecha.isAfter(mejor!.fecha));
      if (gana) {
        mejor = precio;
        mejorPorBase = porBase;
      }
    }
    if (mejorPorBase == null) return null;
    final centavos = (mejorPorBase * unidadesBasePor(unidadLista))
        .redondearMitadArriba();
    return centavos < ValoresConfigurables.montoMin ? null : Dinero(centavos);
  }
}
