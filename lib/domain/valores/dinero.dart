import '../comun/resultado.dart';
import '../comun/texto_decimal.dart';
import '../constantes/valores_configurables.dart';
import 'moneda.dart';

/// Un monto de dinero guardado como entero en centavos (RN-04).
///
/// No guarda moneda propia: todos los montos están en la moneda de la app (RN-51).
final class Dinero implements Comparable<Dinero> {
  const Dinero(this.centavos);

  static const Dinero cero = Dinero(0);

  final int centavos;

  /// Lee lo que el usuario escribió en un campo de monto: hasta
  /// [ValoresConfigurables.decimalesMonto] decimales y dentro de RN-32.
  static Resultado<Dinero> desdeTexto(String texto) {
    final centavos = textoAEnteroEscalado(
      texto,
      maxDecimales: ValoresConfigurables.decimalesMonto,
    );
    if (centavos == null) {
      return Fallo(
        'Escribe un monto válido, con hasta '
        '${ValoresConfigurables.decimalesMonto} decimales',
      );
    }
    if (centavos < ValoresConfigurables.montoMin ||
        centavos > ValoresConfigurables.maxMontoCentavos) {
      String texto(int c) => enteroEscaladoATexto(
        c,
        decimales: ValoresConfigurables.decimalesMonto,
      );
      return Fallo(
        'El monto debe estar entre '
        '${texto(ValoresConfigurables.montoMin)} y '
        '${texto(ValoresConfigurables.maxMontoCentavos)}',
      );
    }
    return Exito(Dinero(centavos));
  }

  Dinero operator +(Dinero otro) => Dinero(centavos + otro.centavos);
  Dinero operator -(Dinero otro) => Dinero(centavos - otro.centavos);

  bool get esNegativo => centavos < 0;

  /// Formato de RN-53: símbolo, espacio, coma de miles y 2 decimales con punto.
  /// Un monto negativo se escribe sin signo: quien lo muestra pone las palabras
  /// que dicen el sentido ("Te pasaste por L 150.00").
  String formatear(Moneda moneda) {
    final numero = enteroEscaladoATexto(
      centavos.abs(),
      decimales: ValoresConfigurables.decimalesMonto,
    );
    return '${moneda.simbolo} $numero';
  }

  /// Texto para el campo de edición, sin símbolo ni comas ("110" → "110.00").
  String aTextoDeCampo() => enteroEscaladoATexto(
    centavos,
    decimales: ValoresConfigurables.decimalesMonto,
  ).replaceAll(',', '');

  @override
  int compareTo(Dinero otro) => centavos.compareTo(otro.centavos);

  @override
  bool operator ==(Object other) =>
      other is Dinero && other.centavos == centavos;

  @override
  int get hashCode => centavos.hashCode;

  @override
  String toString() => 'Dinero($centavos)';
}
