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

  /// RN-34 y RN-55: lleva un precio vigente a la cantidad y unidad exactas
  /// de un producto de la lista y redondea una sola vez al final.
  static Dinero? costoCatalogo(
    PrecioCatalogo precio,
    Unidad unidadLista,
    Cantidad cantidadLista,
  ) {
    if (precio.unidad.dimension != unidadLista.dimension) return null;
    final exacto =
        porUnidadBase(precio) *
        unidadesBasePor(unidadLista) *
        Fraccion.entero(cantidadLista.milesimas) /
        _escalaCantidad;
    // Un costo diminuto puede redondear a 0: sigue teniendo precio.
    return Dinero(exacto.redondearMitadArriba());
  }

  /// RN-25: costo de la cantidad de la lista con el precio compatible más bajo.
  ///
  /// El precio ganador se elige por unidad base y solo su costo final se
  /// redondea, evitando redondear primero un precio unitario intermedio.
  static Dinero? costoMasBaratoCatalogo(
    List<PrecioCatalogo> precios,
    Unidad unidadLista,
    Cantidad cantidadLista,
  ) {
    final mejor = masBaratoCompatible(precios, unidadLista);
    return mejor == null
        ? null
        : costoCatalogo(mejor, unidadLista, cantidadLista);
  }

  /// RN-25: el precio compatible con [unidadLista] más bajo por unidad base
  /// (empate: el más reciente), o null si no hay. Su tienda es la que se
  /// muestra junto al costo.
  static PrecioCatalogo? masBaratoCompatible(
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
    return mejor;
  }

  /// RN-34 y RN-38: lleva cada precio de [precios] a la presentación
  /// [cantidad] [unidad]. Devuelve tienda → centavos solo de los que se
  /// pueden convertir (misma dimensión, RN-35); cada monto se redondea una
  /// sola vez (RN-55). Los que faltan pasan al historial.
  static Map<int, int> convertirAPresentacion(
    List<PrecioCatalogo> precios,
    Unidad unidad,
    Cantidad cantidad,
  ) => {
    for (final precio in precios)
      if (precio.tiendaId != null &&
          precio.unidad.dimension == unidad.dimension)
        precio.tiendaId!: costoCatalogo(precio, unidad, cantidad)!.centavos,
  };

  /// RN-33: un precio es viejo si tiene más de [dias] días.
  static bool precioEsViejo(
    DateTime fecha,
    DateTime ahora, {
    int dias = ValoresConfigurables.diasPrecioViejo,
  }) => ahora.difference(fecha).inDays > dias;

  /// RN-36: el "desde" usa solo precios de la misma dimensión que la unidad
  /// por defecto y devuelve el precio de una unidad base. Empate: más reciente.
  static PrecioCatalogo? desdeCatalogo(
    List<PrecioCatalogo> precios,
    Unidad unidadDefecto,
  ) {
    PrecioCatalogo? mejor;
    Fraccion? mejorPorBase;
    for (final precio in precios) {
      if (precio.unidad.dimension != unidadDefecto.dimension) continue;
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
    return mejor;
  }

  /// RN-36 y RN-55: el "desde" expresado en la unidad por defecto del
  /// producto, redondeado una sola vez y solo para mostrarlo.
  static Dinero precioDesde(PrecioCatalogo desde, Unidad unidadDefecto) =>
      Dinero(
        (porUnidadBase(desde) * unidadesBasePor(unidadDefecto))
            .redondearMitadArriba(),
      );

  /// RN-34 a RN-36: orden de los precios de un producto en el catálogo.
  /// Primero los de la misma dimensión que la unidad por defecto, del más
  /// barato por unidad base al más caro (empate: el más reciente); después
  /// los de otra dimensión, que no se comparan con los primeros (RN-35).
  static List<PrecioCatalogo> ordenarParaCatalogo(
    List<PrecioCatalogo> precios,
    Unidad unidadDefecto,
  ) {
    int grupo(PrecioCatalogo p) => p.unidad.dimension == unidadDefecto.dimension
        ? -1
        : p.unidad.dimension.index;
    return [...precios]..sort((a, b) {
      final porGrupo = grupo(a).compareTo(grupo(b));
      if (porGrupo != 0) return porGrupo;
      final porBase = porUnidadBase(a).compareTo(porUnidadBase(b));
      if (porBase != 0) return porBase;
      return b.fecha.compareTo(a.fecha);
    });
  }
}
