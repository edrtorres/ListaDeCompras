/// Convierte texto decimal ("98.5", "1,250") a un entero escalado sin pasar
/// nunca por double (RN-04, RN-21).
///
/// Devuelve null si el texto no es un número válido o tiene más decimales
/// que [maxDecimales].
int? textoAEnteroEscalado(String texto, {required int maxDecimales}) {
  final limpio = texto.trim().replaceAll(',', '');
  final coincidencia = RegExp(r'^(\d+)(?:\.(\d*))?$').firstMatch(limpio);
  if (coincidencia == null) return null;

  final entero = coincidencia.group(1)!;
  final decimales = coincidencia.group(2) ?? '';
  if (decimales.length > maxDecimales) return null;

  // Evita desbordes con textos absurdamente largos.
  if (entero.length > 12) return null;

  final relleno = decimales.padRight(maxDecimales, '0');
  return int.parse('$entero$relleno');
}

/// Escribe un entero escalado como texto con coma de miles y [decimales]
/// decimales fijos: 125000 con 2 decimales → "1,250.00".
String enteroEscaladoATexto(int valor, {required int decimales}) {
  final escala = _potencia10(decimales);
  final absoluto = valor.abs();
  final parteEntera = (absoluto ~/ escala).toString();
  final parteDecimal = (absoluto % escala).toString().padLeft(decimales, '0');

  final conMiles = parteEntera.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  final signo = valor < 0 ? '-' : '';
  return decimales == 0 ? '$signo$conMiles' : '$signo$conMiles.$parteDecimal';
}

int _potencia10(int exponente) {
  var resultado = 1;
  for (var i = 0; i < exponente; i++) {
    resultado *= 10;
  }
  return resultado;
}
