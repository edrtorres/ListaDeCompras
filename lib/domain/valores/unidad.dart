import '../constantes/valores_configurables.dart';
import '../textos/textos.dart';

/// Dimensión física de una unidad: solo se convierte dentro de la misma
/// (RN-34, RN-35). Paquete es una dimensión propia: un paquete no vale lo
/// mismo que una unidad.
enum Dimension { peso, volumen, conteo, paquete }

/// Unidades válidas de una cantidad (RN-22).
enum Unidad {
  unidad(Dimension.conteo),
  lb(Dimension.peso),
  kg(Dimension.peso),
  litro(Dimension.volumen),
  galon(Dimension.volumen),
  paquete(Dimension.paquete);

  const Unidad(this.dimension);

  final Dimension dimension;

  /// Texto que ve el usuario, en el idioma de la app (RN-56).
  String get etiqueta => Textos.actual.unidad(this);
  String get plural => Textos.actual.unidadPlural(this);

  /// RN-21: solo las unidades de peso y volumen admiten decimales.
  bool get admiteDecimales =>
      ValoresConfigurables.unidadesPesoVolumen.contains(this);
}
