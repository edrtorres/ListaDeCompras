import '../comun/resultado.dart';
import '../constantes/valores_configurables.dart';
import '../entidades/producto.dart';
import '../entidades/tienda.dart';
import '../repositorios/repositorio_catalogo.dart';
import '../valores/cantidad.dart';
import '../valores/categoria.dart';
import '../valores/dinero.dart';
import '../valores/nombre.dart';
import '../valores/unidad.dart';
import '../reglas/calculo_precios.dart';
import '../textos/textos.dart';
import '../reglas/estado_pro.dart';

/// Casos de uso del catálogo, tiendas y precios (RN-30 a RN-37).
final class CasosCatalogo {
  CasosCatalogo(this._repo, {DateTime Function()? reloj})
    : _ahora = reloj ?? DateTime.now;

  final RepositorioCatalogo _repo;
  final DateTime Function() _ahora;

  static String get avisoLimiteTiendas => Textos.actual.limiteTiendas;

  /// RN-75.
  static String get avisoLimiteProductos => Textos.actual.limiteProductos;

  /// RN-71: ¿se puede tener una tienda activa más?
  Future<bool> puedeCrearTienda({required bool esPro}) async =>
      esPro ||
      EstadoPro.puedeCrearTienda(
        activas: await _repo.contarTiendasActivas(),
        esPro: esPro,
      );

  /// RN-75: ¿se puede crear un producto más en el catálogo?
  Future<bool> puedeCrearProducto({required bool esPro}) async =>
      esPro ||
      EstadoPro.puedeCrearProducto(
        total: await _repo.contarProductos(),
        esPro: esPro,
      );

  Stream<List<Producto>> observarProductos() => _repo.observarProductos();
  Stream<List<Tienda>> observarTiendas() => _repo.observarTiendas();
  Future<Producto?> producto(int id) => _repo.producto(id);

  Future<Resultado<int>> crearProducto({
    required String nombre,
    required Categoria categoria,
    required Unidad unidad,
    required bool esPro,
    String presentacion = '1',
  }) async {
    final cantidad = Cantidad.desdeTexto(presentacion, unidad);
    if (cantidad is Fallo<Cantidad>) return Fallo(cantidad.mensaje);
    final valido = Nombre.validarProducto(nombre);
    if (valido is Fallo<String>) return Fallo(valido.mensaje);
    final limpio = (valido as Exito<String>).valor;
    final normalizado = Nombre.normalizar(limpio);
    final existente = await _repo.productoPorNombreNormalizado(normalizado);
    if (existente != null) {
      return Fallo(Textos.actual.productoYaExiste(existente.nombre));
    }
    if (!await puedeCrearProducto(esPro: esPro)) {
      return Fallo(avisoLimiteProductos);
    }
    final id = await _repo.crearProducto(
      nombre: limpio,
      nombreNormalizado: normalizado,
      categoria: categoria,
      unidadDefecto: unidad,
      presentacionMilesimas: (cantidad as Exito<Cantidad>).valor.milesimas,
      creadoEn: _ahora(),
    );
    return Exito(id);
  }

  /// RN-38: cuántos precios vigentes de [productoId] se perderían (pasan al
  /// historial) si su presentación cambia a [unidad]: los de otra
  /// dimensión, que no se pueden convertir (RN-35).
  Future<int> preciosQueSePierden(int productoId, Unidad unidad) async =>
      (await _repo.preciosVigentesTodos(productoId))
          .where((p) => p.unidad.dimension != unidad.dimension)
          .length;

  /// RN-38: edita nombre (RN-20), categoría (RN-23) y presentación (RN-34).
  /// El nombre y la categoría cambian también en las listas activas. Si
  /// cambia la presentación, los precios de la misma dimensión se
  /// recalculan y los de otra pasan al historial ([preciosQueSePierden]).
  Future<Resultado<void>> editarProducto({
    required int id,
    required String nombre,
    required Categoria categoria,
    required Unidad unidad,
    String presentacion = '1',
  }) async {
    final cantidadLeida = Cantidad.desdeTexto(presentacion, unidad);
    if (cantidadLeida is Fallo<Cantidad>) return Fallo(cantidadLeida.mensaje);
    final cantidad = (cantidadLeida as Exito<Cantidad>).valor;
    final valido = Nombre.validarProducto(nombre);
    if (valido is Fallo<String>) return Fallo(valido.mensaje);
    final limpio = (valido as Exito<String>).valor;
    final normalizado = Nombre.normalizar(limpio);
    final existente = await _repo.productoPorNombreNormalizado(normalizado);
    if (existente != null && existente.id != id) {
      return Fallo(Textos.actual.productoYaExiste(existente.nombre));
    }
    final actual = await _repo.producto(id);
    if (actual == null) {
      return Fallo(Textos.actual.productoYaNoEsta);
    }
    final cambia =
        actual.unidadDefecto != unidad ||
        actual.presentacionMilesimas != cantidad.milesimas;
    await _repo.transaccion(() async {
      await _repo.actualizarProducto(
        id: id,
        nombre: limpio,
        nombreNormalizado: normalizado,
        categoria: categoria,
        unidadDefecto: unidad,
        presentacionMilesimas: cantidad.milesimas,
        preciosConvertidos: cambia
            ? CalculoPrecios.convertirAPresentacion(
                await _repo.preciosVigentesTodos(id),
                unidad,
                cantidad,
              )
            : null,
      );
    });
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
      return Fallo(Textos.actual.tiendaYaExiste);
    }
    if (!esPro) {
      final activas = await _repo.contarTiendasActivas();
      if (!EstadoPro.puedeCrearTienda(activas: activas, esPro: esPro)) {
        return Fallo(avisoLimiteTiendas);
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
      return Fallo(Textos.actual.tiendaYaExiste);
    }
    await _repo.renombrarTienda(id, limpio, normalizado);
    return const Exito(null);
  }

  /// RN-30: borrar una tienda elimina sus precios vigentes e historial.
  Future<void> borrarTienda(int id) => _repo.borrarTienda(id);

  /// RN-32 y RN-34: el precio es solo el monto; vale por la presentación
  /// del producto, que se guarda con él.
  Future<Resultado<void>> guardarPrecio({
    required int productoId,
    required int tiendaId,
    required String monto,
  }) async {
    final montoLeido = Dinero.desdeTexto(monto);
    if (montoLeido is Fallo<Dinero>) return Fallo(montoLeido.mensaje);
    final producto = await _repo.producto(productoId);
    if (producto == null) {
      return Fallo(Textos.actual.productoYaNoEsta);
    }
    await _repo.guardarPrecio(
      productoId: productoId,
      tiendaId: tiendaId,
      montoCentavos: (montoLeido as Exito<Dinero>).valor.centavos,
      cantidadMilesimas: producto.presentacionMilesimas,
      unidad: producto.unidadDefecto,
      fecha: _ahora(),
    );
    return const Exito(null);
  }

  Future<List<PrecioCatalogo>> preciosDe(int productoId) =>
      _repo.preciosDe(productoId);

  /// RN-37: nombres de las listas activas que impiden borrar el producto.
  Future<List<String>> listasQueImpidenBorrar(int productoId) =>
      _repo.listasActivasConProducto(productoId);

  /// RN-37: mensaje cuando el producto está en listas activas.
  static String avisoProductoEnListas(List<String> listas) =>
      Textos.actual.productoEnListas(listas);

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
        return Fallo(avisoElegirTiendas);
      }
    }
    await _repo.ponerTiendaActiva(tiendaId, activa);
    return const Exito(null);
  }

  static String get avisoElegirTiendas => Textos.actual.elegirTiendas;
}
