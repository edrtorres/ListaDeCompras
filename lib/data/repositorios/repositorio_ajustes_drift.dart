import '../../domain/constantes/valores_configurables.dart';
import '../../domain/repositorios/repositorio_ajustes.dart';
import '../../domain/valores/moneda.dart';
import '../base_datos/base_datos.dart';

/// [RepositorioAjustes] sobre la tabla de ajustes (clave-valor).
final class RepositorioAjustesDrift implements RepositorioAjustes {
  RepositorioAjustesDrift(this._bd);

  final BaseDatos _bd;

  static const claveMoneda = 'moneda';

  @override
  Stream<Moneda> observarMoneda() =>
      (_bd.select(
        _bd.ajustes,
      )..where((a) => a.clave.equals(claveMoneda))).watchSingleOrNull().map(
        (fila) =>
            (fila == null ? null : Moneda.desdeCodigo(fila.valor)) ??
            ValoresConfigurables.monedaDefecto,
      );
}
