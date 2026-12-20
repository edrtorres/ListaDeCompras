import '../comun/resultado.dart';
import '../constantes/valores_configurables.dart';
import '../entidades/item_lista.dart';
import '../entidades/producto.dart';
import '../entidades/tienda.dart';
import '../repositorios/repositorio_catalogo.dart';
import '../valores/cantidad.dart';
import '../valores/categoria.dart';
import '../valores/dinero.dart';
import '../valores/nombre.dart';
import '../valores/unidad.dart';
import '../reglas/estado_pro.dart';

/// Casos de uso del catálogo, tiendas y precios (RN-30 a RN-37).
final class CasosCatalogo {
  CasosCatalogo(this._repo, {DateTime Function()? reloj})
    : _ahora = reloj ?? DateTime.now;

  final RepositorioCatalogo _repo;
  final DateTime Function() _ahora;

  static const avisoLimiteTiendas =
      'La versión gratis compara hasta '
      '${ValoresConfigurables.maxTiendasGratis} tiendas. '
      'Pásate a Pro para agregar más';

  Stream<List<Producto>> observarProductos() => _repo.observarProductos();
  Stream<List<Tienda>> observarTiendas() => _repo.observarTiendas();
  Future<Producto?> producto(int id) => _repo.producto(id);

  Future<Resultado<int>> crearProducto({
    required String nombre,
    required Categoria categoria,
    required Unidad unidad,
  }) async {
    final valido = Nombre.validarProducto(nombre);
    if (valido is Fallo<String>) return Fallo(valido.mensaje);
    final limpio = (valido as Exito<String>).valor;
    final normalizado = Nombre.normalizar(limpio);
    final existente = await _repo.productoPorNombreNormalizado(normalizado);
    if (existente != null) {
      return Fallo('Ya existe el producto ${existente.nombre}');
    }
    final id = await _repo.crearProducto(
      nombre: limpio,
      nombreNormalizado: normalizado,
      categoria: categoria,
      unidadDefecto: unidad,
      creadoEn: _ahora(),
    );
    return Exito(id);
  }

  /// RN-38: edita nombre (RN-20), categoría (RN-23) y unidad por defecto
  /// (RN-22). El nombre y la categoría cambian también en las listas activas.
  Future<Resultado<void>> editarProducto({
    required int id,
    required String nombre,
    required Categoria categoria,
    required Unidad unidad,
  }) async {
    final valido = Nombre.validarProducto(nombre);
    if (valido is Fallo<String>) return Fallo(valido.mensaje);
    final limpio = (valido as Exito<String>).valor;
    final normalizado = Nombre.normalizar(limpio);
    final existente = await _repo.productoPorNombreNormalizado(normalizado);
    if (existente != null && existente.id != id) {
      return Fallo('Ya existe el producto ${existente.nombre}');
    }
    if (await _repo.producto(id) == null) {
      return const Fallo('Este producto ya no está en el catálogo');
    }
    await _repo.actualizarProducto(
      id: id,
      nombre: limpio,
      nombreNormalizado: normalizado,
      categoria: categoria,
      unidadDefecto: unidad,
    );
    return const Exito(null);
  }

  Future<Resultado<void>> cambiarUnidadDefecto(
    int productoId,
    Unidad unidad,
  ) async {
    await _repo.actualizarUnidadProducto(productoId, unidad);
    return const Exito(null);
  }

  /// RN-30: valida y crea una tienda; aplica el límite gratis.
  Future<Resultado<int>> crearTienda(
    String nombre, {
    required bool esPro,
  }) async {
    final valido = Nombre.validarTienda(nombre);
    if (valido is Fallo<String>) return Fallo(valido.mensaje);
    final limpio = (valido as Exito<String>).valor;
    final normalizado = Nombre.normalizar(limpio);
    final existente = await _repo.tiendaPorNombreNormalizado(normalizado);
    if (existente != null) {
      return Fallo('Ya existe una tienda con ese nombre');
    }
    if (!esPro) {
      final activas = await _repo.contarTiendasActivas();
      if (!EstadoPro.puedeCrearTienda(activas: activas, esPro: esPro)) {
        return const Fallo(avisoLimiteTiendas);
      }
    }
    final id = await _repo.crearTienda(limpio, normalizado, _ahora());
    return Exito(id);
  }

  /// RN-30: cambia el nombre de una tienda, con la misma validación que al
  /// crearla.
  Future<Resultado<void>> renombrarTienda(int id, String nombre) async {
    final valido = Nombre.validarTienda(nombre);
    if (valido is Fallo<String>) return Fallo(valido.mensaje);
    final limpio = (valido as Exito<String>).valor;
    final normalizado = Nombre.normalizar(limpio);
    final existente = await _repo.tiendaPorNombreNormalizado(normalizado);
    if (existente != null && existente.id != id) {
      return const Fallo('Ya existe una tienda con ese nombre');
    }
    await _repo.renombrarTienda(id, limpio, normalizado);
    return const Exito(null);
  }

  /// RN-30: borrar una tienda elimina sus precios vigentes e historial.
  Future<void> borrarTienda(int id) => _repo.borrarTienda(id);

  /// RN-32 y RN-34: valida presentación y monto antes de reemplazar el precio.
  Future<Resultado<void>> guardarPrecio({
    required int productoId,
    required int tiendaId,
    required String monto,
    required String cantidad,
    required Unidad unidad,
  }) async {
    final montoLeido = Dinero.desdeTexto(monto);
    if (montoLeido is Fallo<Dinero>) return Fallo(montoLeido.mensaje);
    final cantidadLeida = Cantidad.desdeTexto(cantidad, unidad);
    if (cantidadLeida is Fallo<Cantidad>) {
      return Fallo(cantidadLeida.mensaje);
    }
    await _repo.guardarPrecio(
      productoId: productoId,
      tiendaId: tiendaId,
      montoCentavos: (montoLeido as Exito<Dinero>).valor.centavos,
      cantidadMilesimas: (cantidadLeida as Exito<Cantidad>).valor.milesimas,
      unidad: unidad,
      fecha: _ahora(),
    );
    return const Exito(null);
  }

  /// RN-88: guarda los precios pagados como precio vigente de [tiendaId]
  /// (RN-31). La presentación es la cantidad y unidad de la lista, porque el
  /// precio pagado es lo que costó esa cantidad. Todo o nada.
  Future<Resultado<int>> guardarPreciosPagados(
    List<ItemLista> items,
    int tiendaId,
  ) async {
    final pagados = [
      for (final item in items)
        if (item.productoId != null && item.precioPagado != null) item,
    ];
    if (pagados.isEmpty) return const Exito(0);
    final fecha = _ahora();
    await _repo.transaccion(() async {
      for (final item in pagados) {
        await _repo.guardarPrecio(
          productoId: item.productoId!,
          tiendaId: tiendaId,
          montoCentavos: item.precioPagado!.centavos,
          cantidadMilesimas: item.cantidad.milesimas,
          unidad: item.unidad,
          fecha: fecha,
        );
      }
    });
    return Exito(pagados.length);
  }

  Future<List<PrecioCatalogo>> preciosDe(int productoId) =>
      _repo.preciosDe(productoId);

  /// RN-37: nombres de las listas activas que impiden borrar el producto.
  Future<List<String>> listasQueImpidenBorrar(int productoId) =>
      _repo.listasActivasConProducto(productoId);

  /// RN-37: mensaje cuando el producto está en listas activas.
  static String avisoProductoEnListas(List<String> listas) =>
      'No se puede borrar: está en ${listas.length == 1 ? 'la lista' : 'las listas'} '
      '${listas.join(', ')}';

  /// RN-37: no permite borrar un producto usado en listas activas.
  Future<Resultado<void>> borrarProducto(int productoId) async {
    final listas = await _repo.listasActivasConProducto(productoId);
    if (listas.isNotEmpty) return Fallo(avisoProductoEnListas(listas));
    await _repo.borrarProducto(productoId);
    return const Exito(null);
  }

  // ───────────────────── Tiendas activas (RN-72) ─────────────────────

  /// RN-72: aplica el estado Pro a las tiendas. En Pro todas vuelven a estar
  /// activas, tal como estaban. En gratis, si hay más de
  /// `MAX_TIENDAS_GRATIS` activas, quedan las de más precios (empate:
  /// alfabético). No se borra nada.
  Future<void> ajustarTiendasAlEstadoPro({required bool esPro}) async {
    final tiendas = await _repo.observarTiendas().first;
    await _repo.transaccion(() async {
      if (esPro) {
        for (final t in tiendas.where((t) => !t.activa)) {
          await _repo.ponerTiendaActiva(t.id, true);
        }
        return;
      }
      final activas = tiendas.where((t) => t.activa).toList();
      if (activas.length <= ValoresConfigurables.maxTiendasGratis) return;
      final precios = await _repo.contarPreciosPorTienda();
      final quedan = EstadoPro.tiendasQueQuedanActivas([
        for (final t in activas) (tienda: t, precios: precios[t.id] ?? 0),
      ]);
      for (final t in activas.where((t) => !quedan.contains(t.id))) {
        await _repo.ponerTiendaActiva(t.id, false);
      }
    });
  }

  /// RN-72: el usuario elige qué tiendas quedan activas en la versión
  /// gratis. Activar una más allá del límite se rechaza con aviso.
  Future<Resultado<void>> cambiarTiendaActiva(
    int tiendaId, {
    required bool activa,
    required bool esPro,
  }) async {
    if (activa && !esPro) {
      final activas = await _repo.contarTiendasActivas();
      if (!EstadoPro.puedeCrearTienda(activas: activas, esPro: esPro)) {
        return const Fallo(avisoElegirTiendas);
      }
    }
    await _repo.ponerTiendaActiva(tiendaId, activa);
    return const Exito(null);
  }

  static const avisoElegirTiendas =
      'La versión gratis compara hasta ${ValoresConfigurables.maxTiendasGratis} '
      'tiendas. Desactiva otra primero';
}
