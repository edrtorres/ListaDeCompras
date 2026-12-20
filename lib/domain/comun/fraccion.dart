/// Número racional exacto (numerador / denominador con [BigInt]).
///
/// Sirve para los cálculos de RN-55: nunca usa double, no pierde precisión
/// ni al dividir entre `KG_POR_LB`, y se redondea una sola vez al final.
final class Fraccion implements Comparable<Fraccion> {
  factory Fraccion(BigInt numerador, [BigInt? denominador]) {
    var d = denominador ?? BigInt.one;
    if (d == BigInt.zero) {
      throw ArgumentError('El denominador no puede ser cero');
    }
    var n = numerador;
    if (d.isNegative) {
      n = -n;
      d = -d;
    }
    final mcd = n.gcd(d);
    return mcd > BigInt.one ? Fraccion._(n ~/ mcd, d ~/ mcd) : Fraccion._(n, d);
  }

  const Fraccion._(this.numerador, this.denominador);

  factory Fraccion.entero(int valor) => Fraccion(BigInt.from(valor));

  /// [valor] ÷ [divisor], ambos enteros.
  factory Fraccion.cociente(int valor, int divisor) =>
      Fraccion(BigInt.from(valor), BigInt.from(divisor));

  /// Lee un decimal escrito como texto ("0.45359237") sin pasar por double.
  factory Fraccion.desdeDecimal(String texto) {
    final partes = texto.trim().split('.');
    if (partes.length > 2 || !RegExp(r'^\d+$').hasMatch(partes.first)) {
      throw FormatException('Decimal inválido', texto);
    }
    final decimales = partes.length == 2 ? partes[1] : '';
    if (decimales.isNotEmpty && !RegExp(r'^\d+$').hasMatch(decimales)) {
      throw FormatException('Decimal inválido', texto);
    }
    return Fraccion(
      BigInt.parse('${partes.first}$decimales'),
      BigInt.from(10).pow(decimales.length),
    );
  }

  final BigInt numerador;
  final BigInt denominador;

  Fraccion operator *(Fraccion otra) =>
      Fraccion(numerador * otra.numerador, denominador * otra.denominador);

  Fraccion operator /(Fraccion otra) =>
      Fraccion(numerador * otra.denominador, denominador * otra.numerador);

  Fraccion operator +(Fraccion otra) => Fraccion(
    numerador * otra.denominador + otra.numerador * denominador,
    denominador * otra.denominador,
  );

  /// Redondea al entero más cercano; la mitad, hacia arriba (RN-55).
  int redondearMitadArriba() {
    final dos = BigInt.two;
    // floor((2n + d) / 2d) funciona también para negativos.
    final suma = numerador * dos + denominador;
    final divisor = denominador * dos;
    var cociente = suma ~/ divisor;
    if (suma.isNegative && suma % divisor != BigInt.zero) {
      cociente -= BigInt.one;
    }
    return cociente.toInt();
  }

  @override
  int compareTo(Fraccion otra) =>
      (numerador * otra.denominador).compareTo(otra.numerador * denominador);

  bool operator <(Fraccion otra) => compareTo(otra) < 0;

  @override
  bool operator ==(Object other) =>
      other is Fraccion &&
      other.numerador == numerador &&
      other.denominador == denominador;

  @override
  int get hashCode => Object.hash(numerador, denominador);

  @override
  String toString() => '$numerador/$denominador';
}
