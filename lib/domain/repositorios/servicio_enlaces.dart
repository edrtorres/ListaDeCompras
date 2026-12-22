/// RN-58: abre la política de privacidad en el navegador y el correo de
/// contacto en la app de correo del teléfono.
abstract interface class ServicioEnlaces {
  /// Abre [direccion] (https:// o mailto:) con la app que Android elija.
  /// Devuelve false si no hay ninguna app que pueda abrirla.
  Future<bool> abrir(String direccion);
}
