/// Monedas ISO 4217 de 2 decimales que acepta la app (RN-04, RN-50).
///
/// La moneda solo define el símbolo: no hay tasas ni conversiones (RN-52).
enum Moneda {
  hnl('HNL', 'L'),
  usd('USD', r'US$'),
  gtq('GTQ', 'Q'),
  nio('NIO', r'C$'),
  crc('CRC', '₡');

  const Moneda(this.codigo, this.simbolo);

  final String codigo;

  /// SIMBOLO_POR_MONEDA (RN-53).
  final String simbolo;

  static Moneda? desdeCodigo(String codigo) {
    for (final moneda in values) {
      if (moneda.codigo == codigo) return moneda;
    }
    return null;
  }
}
