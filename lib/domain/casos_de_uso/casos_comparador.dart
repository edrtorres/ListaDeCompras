import '../entidades/comparacion.dart';
import '../entidades/item_lista.dart';
import '../entidades/producto.dart';
import '../entidades/tienda.dart';
import '../repositorios/repositorio_ajustes.dart';
import '../repositorios/repositorio_catalogo.dart';
import '../reglas/comparador.dart';

/// RN-40 a RN-47: obtiene datos locales y ejecuta el comparador del dominio.
final class CasosComparador {
  CasosComparador(this._repo, this._ajustes, {DateTime Function()? reloj})
    : _ahora = reloj ?? DateTime.now;

  final RepositorioCatalogo _repo;
  final RepositorioAjustes _ajustes;
  final DateTime Function() _ahora;

  Future<ComparacionLista> comparar(List<ItemLista> productos) async {
    final tiendasStream = await _tiendasActivas();
    final dias = await _ajustes.observarDiasPrecioViejo().first;
    final ahorro = await _ajustes.observarAhorroMinimoRepartir().first;
    final maxTiendas = await _ajustes.observarMaxTiendasRepartir().first;
    final preciosPorProducto = <int, List<PrecioCatalogo>>{};
    for (final item in productos) {
      final productoId = item.productoId;
      if (productoId == null) continue;
      preciosPorProducto[productoId] = await _repo.preciosDe(productoId);
    }
    return Comparador.comparar(
      productos: productos,
      datos: DatosComparacion(
        tiendas: tiendasStream,
        preciosPorProducto: preciosPorProducto,
        diasPrecioViejo: dias,
        ahorroMinimoRepartir: ahorro,
        maxTiendasRepartir: maxTiendas,
      ),
      ahora: _ahora(),
    );
  }

  Future<List<Tienda>> _tiendasActivas() async {
    final stream = _repo.observarTiendas();
    final tiendas = await stream.first;
    return tiendas.where((tienda) => tienda.activa).toList();
  }
}
