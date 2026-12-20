import '../valores/moneda.dart';

/// Ajustes del usuario guardados en el teléfono.
abstract interface class RepositorioAjustes {
  /// RN-50: moneda de la app (`MONEDA_DEFECTO` si no se ha elegido).
  Stream<Moneda> observarMoneda();
}
