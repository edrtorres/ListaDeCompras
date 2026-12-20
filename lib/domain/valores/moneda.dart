import '../comun/resultado.dart';
import '../constantes/valores_configurables.dart';

/// Moneda de la app: solo el símbolo que escribe el usuario (RN-50).
///
/// La moneda solo define el símbolo: no hay tasas ni conversiones (RN-52), y
/// todos los montos usan 2 decimales (RN-04).
final class Moneda {
  const Moneda._(this.simbolo);

  /// RN-50: `SIMBOLO_DEFECTO`.
  static const defecto = Moneda._(ValoresConfigurables.simboloDefecto);

  /// RN-50: mensaje cuando el símbolo escrito no es válido.
  static const avisoSimbolo =
      'Escribe un símbolo de 1 a ${ValoresConfigurables.largoMaxSimbolo} '
      'caracteres, sin espacios ni números';

  final String simbolo;

  /// RN-50: de 1 a `LARGO_MAX_SIMBOLO` caracteres, sin espacios ni dígitos.
  /// Los espacios de los extremos se quitan.
  static Resultado<Moneda> desdeTexto(String texto) {
    final limpio = texto.trim();
    final largo = limpio.runes.length;
    if (largo < 1 ||
        largo > ValoresConfigurables.largoMaxSimbolo ||
        RegExp(r'[\s0-9]').hasMatch(limpio)) {
      return const Fallo(avisoSimbolo);
    }
    return Exito(Moneda._(limpio));
  }

  @override
  bool operator ==(Object other) => other is Moneda && other.simbolo == simbolo;

  @override
  int get hashCode => simbolo.hashCode;

  @override
  String toString() => 'Moneda($simbolo)';
}
