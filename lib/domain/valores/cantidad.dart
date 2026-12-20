import '../comun/resultado.dart';
import '../comun/texto_decimal.dart';
import '../constantes/valores_configurables.dart';
import 'unidad.dart';

/// Una cantidad guardada como entero en milésimas: 1.5 lb = 1500 (RN-21).
final class Cantidad implements Comparable<Cantidad> {
  const Cantidad(this.milesimas);

  final int milesimas;

  /// Lee lo que el usuario escribió para una [unidad] y aplica RN-21:
  /// decimales solo en peso o volumen, enteros en unidad y paquete, y rango
  /// de [ValoresConfigurables.cantidadMin] a [ValoresConfigurables.maxCantidadMilesimas].
  static Resultado<Cantidad> desdeTexto(String texto, Unidad unidad) {
    final admiteDecimales = ValoresConfigurables.unidadesPesoVolumen.contains(
      unidad,
    );
    final milesimas = textoAEnteroEscalado(
      texto,
      maxDecimales: ValoresConfigurables.maxDecimalesCantidad,
    );
    if (milesimas == null) {
      return Fallo(
        admiteDecimales
            ? 'Escribe una cantidad válida, con hasta '
                  '${ValoresConfigurables.maxDecimalesCantidad} decimales'
            : 'Escribe una cantidad válida',
      );
    }
    if (!admiteDecimales &&
        milesimas % ValoresConfigurables.escalaCantidad != 0) {
      return Fallo('En ${unidad.etiqueta} la cantidad debe ser entera');
    }
    if (milesimas < ValoresConfigurables.cantidadMin ||
        milesimas > ValoresConfigurables.maxCantidadMilesimas) {
      return Fallo(
        'La cantidad debe estar entre '
        '${const Cantidad(ValoresConfigurables.cantidadMin).formatear()} y '
        '${const Cantidad(ValoresConfigurables.maxCantidadMilesimas).formatear()}',
      );
    }
    return Exito(Cantidad(milesimas));
  }

  /// 1 de cualquier unidad: la cantidad por defecto al agregar.
  static const uno = Cantidad(ValoresConfigurables.escalaCantidad);

  /// RN-21: ¿esta cantidad es válida en [unidad]? En unidad y paquete debe
  /// ser entera. Devuelve el aviso a mostrar, o null si es válida.
  String? avisoPara(Unidad unidad) {
    final entera = milesimas % ValoresConfigurables.escalaCantidad == 0;
    if (!entera && ValoresConfigurables.unidadesEnteras.contains(unidad)) {
      return 'Escribe la cantidad en ${unidad.etiqueta}';
    }
    return null;
  }

  /// RN-24: suma de dos cantidades, sin pasar de `MAX_CANTIDAD_MILESIMAS`.
  Resultado<Cantidad> sumar(Cantidad otra) {
    final total = milesimas + otra.milesimas;
    if (total > ValoresConfigurables.maxCantidadMilesimas) {
      return const Fallo('Con esta cantidad el producto pasaría de 999');
    }
    return Exito(Cantidad(total));
  }

  /// Un paso de los botones − y + (1 unidad). El − no baja de 1 (si ya es
  /// menor, no cambia) y el + no pasa del máximo; con decimales, el paso va
  /// al entero siguiente.
  Cantidad paso({required bool sube}) {
    const escala = ValoresConfigurables.escalaCantidad;
    if (!sube && milesimas <= escala) return this;
    final enteros = milesimas ~/ escala;
    final exacta = milesimas % escala == 0;
    final nueva = sube
        ? (enteros + 1) * escala
        : (exacta ? enteros - 1 : enteros) * escala;
    return Cantidad(
      nueva.clamp(escala, ValoresConfigurables.maxCantidadMilesimas),
    );
  }

  /// Texto corto para mostrar, sin ceros de más: 1500 → "1.5", 2000 → "2".
  String formatear() {
    final texto = (milesimas ~/ ValoresConfigurables.escalaCantidad).toString();
    final resto = milesimas % ValoresConfigurables.escalaCantidad;
    if (resto == 0) return texto;
    final decimales = resto
        .toString()
        .padLeft(ValoresConfigurables.maxDecimalesCantidad, '0')
        .replaceFirst(RegExp(r'0+$'), '');
    return '$texto.$decimales';
  }

  /// Cantidad con su unidad, en singular solo si es exactamente 1:
  /// "1 galón", "2 galones", "1.5 lb", "3 unidades".
  String conUnidad(Unidad unidad) {
    final singular = milesimas == ValoresConfigurables.escalaCantidad;
    return '${formatear()} ${singular ? unidad.etiqueta : unidad.plural}';
  }

  @override
  int compareTo(Cantidad otra) => milesimas.compareTo(otra.milesimas);

  @override
  bool operator ==(Object other) =>
      other is Cantidad && other.milesimas == milesimas;

  @override
  int get hashCode => milesimas.hashCode;

  @override
  String toString() => 'Cantidad($milesimas)';
}
