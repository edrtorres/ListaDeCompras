import '../../domain/comun/resultado.dart';
import '../../domain/constantes/valores_configurables.dart';
import '../../domain/repositorios/repositorio_ajustes.dart';
import '../../domain/valores/apariencia.dart';
import '../../domain/valores/idioma.dart';
import '../../domain/valores/moneda.dart';
import '../base_datos/base_datos.dart';

/// [RepositorioAjustes] sobre la tabla de ajustes (clave-valor).
final class RepositorioAjustesDrift implements RepositorioAjustes {
  RepositorioAjustesDrift(this._bd);

  final BaseDatos _bd;

  static const claveSimbolo = 'simboloMoneda';
  static const claveMonedaAntigua = 'moneda';
  static const claveDiasPrecioViejo = 'diasPrecioViejo';
  static const claveAhorroMinimo = 'ahorroMinimoRepartir';
  static const claveMaxTiendas = 'maxTiendasRepartir';
  static const claveEsPro = 'esPro';
  static const clavePrimerosPasos = 'primerosPasosTerminados';
  static const claveIdioma = 'idioma';
  static const claveApariencia = 'apariencia';

  @override
  Stream<Idioma?> observarIdioma() =>
      (_bd.select(_bd.ajustes)..where((a) => a.clave.equals(claveIdioma)))
          .watchSingleOrNull()
          .map((fila) => Idioma.desdeCodigo(fila?.valor));

  @override
  Future<void> guardarIdioma(Idioma idioma) =>
      _guardar(claveIdioma, idioma.codigo);

  @override
  Stream<Apariencia> observarApariencia() =>
      (_bd.select(_bd.ajustes)..where((a) => a.clave.equals(claveApariencia)))
          .watchSingleOrNull()
          .map((fila) => Apariencia.desdeCodigo(fila?.valor));

  @override
  Future<void> guardarApariencia(Apariencia apariencia) =>
      _guardar(claveApariencia, apariencia.codigo);

  /// RN-50: el símbolo escrito por el usuario. Si todavía no lo cambió desde
  /// que la moneda se elegía de una lista, se usa el símbolo de aquel código.
  @override
  Stream<Moneda> observarMoneda() =>
      (_bd.select(_bd.ajustes)
            ..where((a) => a.clave.isIn([claveSimbolo, claveMonedaAntigua])))
          .watch()
          .map((filas) {
            final valores = {for (final f in filas) f.clave: f.valor};
            final texto =
                valores[claveSimbolo] ??
                _simboloAntiguo[valores[claveMonedaAntigua]];
            if (texto == null) return Moneda.defecto;
            return switch (Moneda.desdeTexto(texto)) {
              Exito(:final valor) => valor,
              Fallo() => Moneda.defecto,
            };
          });

  @override
  Future<void> guardarMoneda(Moneda moneda) =>
      _guardar(claveSimbolo, moneda.simbolo);

  /// Códigos guardados antes de que el símbolo se escribiera (RN-50).
  static const _simboloAntiguo = {
    'HNL': 'L',
    'USD': r'US$',
    'GTQ': 'Q',
    'NIO': r'C$',
    'CRC': '₡',
  };

  @override
  Stream<bool> observarEsPro() =>
      (_bd.select(_bd.ajustes)..where((a) => a.clave.equals(claveEsPro)))
          .watchSingleOrNull()
          .map((fila) => fila?.valor == 'true');

  @override
  Future<void> guardarEsPro(bool esPro) =>
      _guardar(claveEsPro, esPro ? 'true' : 'false');

  @override
  Stream<bool> observarPrimerosPasosTerminados() =>
      (_bd.select(_bd.ajustes)
            ..where((a) => a.clave.equals(clavePrimerosPasos)))
          .watchSingleOrNull()
          .map((fila) => fila?.valor == 'true');

  @override
  Future<void> guardarPrimerosPasosTerminados() =>
      _guardar(clavePrimerosPasos, 'true');

  @override
  Stream<int> observarDiasPrecioViejo() => _observarEntero(
    claveDiasPrecioViejo,
    ValoresConfigurables.diasPrecioViejo,
  );

  @override
  Future<void> guardarDiasPrecioViejo(int dias) =>
      _guardar(claveDiasPrecioViejo, dias.toString());

  @override
  Stream<int> observarAhorroMinimoRepartir() => _observarEntero(
    claveAhorroMinimo,
    ValoresConfigurables.ahorroMinimoRepartir,
  );

  @override
  Future<void> guardarAhorroMinimoRepartir(int centavos) =>
      _guardar(claveAhorroMinimo, centavos.toString());

  @override
  Stream<int> observarMaxTiendasRepartir() =>
      _observarEntero(claveMaxTiendas, ValoresConfigurables.maxTiendasRepartir);

  @override
  Future<void> guardarMaxTiendasRepartir(int tiendas) =>
      _guardar(claveMaxTiendas, tiendas.toString());

  Future<void> _guardar(String clave, String valor) => _bd
      .into(_bd.ajustes)
      .insertOnConflictUpdate(
        AjustesCompanion.insert(clave: clave, valor: valor),
      );

  Stream<int> _observarEntero(String clave, int defecto) =>
      (_bd.select(
        _bd.ajustes,
      )..where((a) => a.clave.equals(clave))).watchSingleOrNull().map(
        (fila) => fila == null ? defecto : int.tryParse(fila.valor) ?? defecto,
      );
}
