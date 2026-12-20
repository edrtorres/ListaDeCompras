import '../constantes/valores_configurables.dart';
import '../entidades/producto.dart';

abstract final class Sugerencias {
  /// RN-27: "Compras frecuentes". Los `MAX_SUGERENCIAS` productos más
  /// agregados (en [usos], ya filtrados a los últimos `DIAS_FRECUENTES` días)
  /// que no están en la lista. Empates: el usado más recientemente y luego
  /// el nombre, para que el resultado no cambie de una vez a otra.
  static List<Producto> frecuentes(
    List<UsoProducto> usos, {
    required Set<int> enLaLista,
  }) {
    final candidatos =
        usos.where((u) => !enLaLista.contains(u.producto.id)).toList()
          ..sort((a, b) {
            final veces = b.veces.compareTo(a.veces);
            if (veces != 0) return veces;
            final fecha = b.ultimaVez.compareTo(a.ultimaVez);
            if (fecha != 0) return fecha;
            return a.producto.nombre.compareTo(b.producto.nombre);
          });
    return candidatos
        .take(ValoresConfigurables.maxSugerencias)
        .map((u) => u.producto)
        .toList();
  }

  /// Desde cuándo cuentan los usos de RN-27.
  static DateTime desde(DateTime ahora) =>
      ahora.subtract(const Duration(days: ValoresConfigurables.diasFrecuentes));
}
