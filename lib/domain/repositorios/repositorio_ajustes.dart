import '../valores/moneda.dart';

/// Ajustes del usuario guardados en el teléfono.
abstract interface class RepositorioAjustes {
  /// RN-50: moneda de la app (`MONEDA_DEFECTO` si no se ha elegido).
  Stream<Moneda> observarMoneda();

  Future<void> guardarMoneda(Moneda moneda);

  /// RN-74: estado verificado recientemente, guardado sin conexión.
  Stream<bool> observarEsPro();
  Future<void> guardarEsPro(bool esPro);

  Stream<int> observarDiasPrecioViejo();
  Future<void> guardarDiasPrecioViejo(int dias);

  Stream<int> observarAhorroMinimoRepartir();
  Future<void> guardarAhorroMinimoRepartir(int centavos);

  Stream<int> observarMaxTiendasRepartir();
  Future<void> guardarMaxTiendasRepartir(int tiendas);
}
