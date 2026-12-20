import '../valores/dinero.dart';

/// Resultado puro de las cuentas del modo compra (RN-81 a RN-86).
final class CuentasCompra {
  const CuentasCompra({
    required this.enElCarrito,
    required this.faltaComprar,
    required this.teQuedan,
    required this.sinPrecio,
    required this.costoPendiente,
  });

  final Dinero enElCarrito;
  final Dinero faltaComprar;
  final Dinero? teQuedan;
  final int sinPrecio;
  final Map<int, Dinero?> costoPendiente;

  bool get pasados => teQuedan != null && teQuedan!.esNegativo;
}
