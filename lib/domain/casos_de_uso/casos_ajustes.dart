import '../comun/resultado.dart';
import '../constantes/valores_configurables.dart';
import '../repositorios/repositorio_ajustes.dart';
import '../valores/dinero.dart';
import '../valores/moneda.dart';

/// Casos de uso de Ajustes (RN-50 a RN-53).
final class CasosAjustes {
  CasosAjustes(this._repo);

  final RepositorioAjustes _repo;

  Stream<Moneda> observarMoneda() => _repo.observarMoneda();
  Stream<int> observarDiasPrecioViejo() => _repo.observarDiasPrecioViejo();
  Stream<int> observarAhorroMinimoRepartir() =>
      _repo.observarAhorroMinimoRepartir();
  Stream<int> observarMaxTiendasRepartir() =>
      _repo.observarMaxTiendasRepartir();

  /// RN-50 y RN-52: valida el símbolo escrito. Cambiarlo solo cambia el
  /// símbolo; ningún monto se convierte.
  Future<Resultado<void>> cambiarMoneda(String simbolo) async {
    final valida = Moneda.desdeTexto(simbolo);
    if (valida is Fallo<Moneda>) return Fallo(valida.mensaje);
    await _repo.guardarMoneda((valida as Exito<Moneda>).valor);
    return const Exito(null);
  }

  Future<Resultado<void>> cambiarDiasPrecioViejo(String texto) {
    final dias = int.tryParse(texto.trim());
    if (dias == null || dias < 1) {
      return Future.value(
        const Fallo('Escribe una cantidad de días mayor que cero'),
      );
    }
    return _repo
        .guardarDiasPrecioViejo(dias)
        .then((_) => const Exito<void>(null));
  }

  Future<Resultado<void>> cambiarAhorroMinimo(String texto) {
    final valido = Dinero.desdeTexto(texto);
    if (valido is Fallo<Dinero>) {
      return Future.value(Fallo(valido.mensaje));
    }
    final ahorro = (valido as Exito<Dinero>).valor;
    return _repo
        .guardarAhorroMinimoRepartir(ahorro.centavos)
        .then((_) => const Exito<void>(null));
  }

  Future<Resultado<void>> cambiarMaxTiendas(String texto) {
    final tiendas = int.tryParse(texto.trim());
    if (tiendas == null ||
        tiendas < ValoresConfigurables.minTiendasRepartir ||
        tiendas > ValoresConfigurables.maxTiendasRepartirPermitido) {
      return Future.value(
        Fallo(
          'Elige entre ${ValoresConfigurables.minTiendasRepartir} y '
          '${ValoresConfigurables.maxTiendasRepartirPermitido} tiendas',
        ),
      );
    }
    return _repo
        .guardarMaxTiendasRepartir(tiendas)
        .then((_) => const Exito<void>(null));
  }
}
