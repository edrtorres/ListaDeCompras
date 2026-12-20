import '../comun/resultado.dart';
import '../constantes/valores_configurables.dart';
import '../entidades/item_lista.dart';
import '../entidades/producto.dart';
import '../reglas/calculo_precios.dart';
import '../reglas/orden_lista.dart';
import '../reglas/sugerencias.dart';
import '../repositorios/repositorio_listas.dart';
import '../valores/cantidad.dart';
import '../valores/categoria.dart';
import '../valores/dinero.dart';
import '../valores/nombre.dart';
import '../valores/origen_precio.dart';
import '../valores/unidad.dart';

/// Lo que el usuario escribió en la pantalla de agregar o editar un producto.
/// Llega como texto: el dominio lo valida (RN-03).
final class FormularioProducto {
  const FormularioProducto({
    required this.nombre,
    required this.cantidad,
    required this.unidad,
    required this.categoria,
    required this.precio,
    this.precioEditado = true,
  });

  final String nombre;
  final String cantidad;
  final Unidad unidad;
  final Categoria categoria;

  /// Precio estimado de 1 unidad; vacío = sin precio (o del catálogo).
  final String precio;

  /// Al editar: false si el usuario no tocó el campo de precio.
  final bool precioEditado;
}

/// Unidad y categoría sugeridas para un producto (RN-22, RN-23).
final class ValoresPorDefecto {
  const ValoresPorDefecto(this.unidad, this.categoria);

  final Unidad unidad;
  final Categoria categoria;
}

/// Casos de uso de listas y sus productos (RN-10 a RN-28).
final class CasosListas {
  CasosListas(this._repo, {DateTime Function()? reloj})
    : _ahora = reloj ?? DateTime.now;

  final RepositorioListas _repo;
  final DateTime Function() _ahora;

  // ───────────────────────────── Listas ─────────────────────────────

  /// RN-12: ¿se puede tener una lista activa más?
  static bool puedeCrearLista(int activas, {required bool esPro}) =>
      esPro || activas < ValoresConfigurables.maxListasGratis;

  static const avisoLimiteListas =
      'La versión gratis permite ${ValoresConfigurables.maxListasGratis} '
      'listas activas. Termina o elimina una para crear otra';

  /// RN-10 y RN-12. Devuelve el id de la lista nueva.
  Future<Resultado<int>> crearLista(String nombre, {required bool esPro}) {
    final valido = Nombre.validarLista(nombre);
    if (valido is Fallo<String>) return Future.value(Fallo(valido.mensaje));
    final limpio = (valido as Exito<String>).valor;
    return _atomico(() async {
      final activas = await _repo.contarListasActivas();
      if (!puedeCrearLista(activas, esPro: esPro)) {
        throw const _Cancelar(avisoLimiteListas);
      }
      return _repo.crearLista(limpio, _ahora());
    });
  }

  /// RN-10. Los nombres repetidos se permiten (RN-11).
  Future<Resultado<void>> renombrarLista(int id, String nombre) async {
    final valido = Nombre.validarLista(nombre);
    if (valido is Fallo<String>) return Fallo(valido.mensaje);
    await _repo.renombrarLista(id, (valido as Exito<String>).valor);
    return const Exito(null);
  }

  /// RN-15: "Terminar compra". Archiva la lista (no la borra). Con
  /// [pasarPendientes], los productos sin marcar pasan a una lista nueva con
  /// el mismo nombre, con su cantidad, unidad, categoría, precio y orden.
  /// Devuelve el id de la lista nueva, o null si no se creó.
  Future<Resultado<int?>> terminarCompra(
    int listaId, {
    required bool pasarPendientes,
    required bool esPro,
  }) {
    return _atomico(() async {
      final lista = await _repo.lista(listaId);
      if (lista == null || lista.archivada) {
        throw const _Cancelar(_listaInactiva);
      }
      final pendientes = (await _repo.itemsDeLista(listaId))
          .where((i) => !i.marcado)
          .toList();
      final ahora = _ahora();
      await _repo.archivarLista(listaId, ahora);

      if (!pasarPendientes || pendientes.isEmpty) return null;

      // La lista archivada ya no cuenta (RN-15), pero tras bajar de Pro
      // puede seguir habiendo más listas que el límite (RN-72).
      final activas = await _repo.contarListasActivas();
      if (!puedeCrearLista(activas, esPro: esPro)) {
        throw const _Cancelar(avisoLimiteListas);
      }
      final nueva = await _repo.crearLista(lista.nombre, ahora);
      for (final item in pendientes) {
        final productoId = item.productoId;
        if (productoId == null) continue;
        await _repo.insertarItem(
          NuevoItem(
            listaId: nueva,
            productoId: productoId,
            nombre: item.nombre,
            cantidad: item.cantidad,
            unidad: item.unidad,
            categoria: item.categoria,
            orden: item.orden,
            agregadoEn: ahora,
            precioEstimado: item.precioEstimado,
            origenPrecio: item.origenPrecio,
          ),
        );
      }
      return nueva;
    });
  }

  /// RN-15: borrar pide confirmación (en la pantalla) y no se deshace.
  Future<void> borrarLista(int id) => _repo.borrarLista(id);

  // ─────────────────────── Productos de una lista ───────────────────────

  /// RN-22 y RN-23: si el nombre ya está en el catálogo, su última unidad
  /// usada y su categoría. Null si es un producto nuevo.
  Future<ValoresPorDefecto?> valoresPorDefecto(String nombre) async {
    final normalizado = Nombre.normalizar(nombre);
    if (normalizado.isEmpty) return null;
    final producto = await _repo.productoPorNombreNormalizado(normalizado);
    if (producto == null) return null;
    final unidad =
        await _repo.ultimaUnidadUsada(producto.id) ?? producto.unidadDefecto;
    return ValoresPorDefecto(unidad, producto.categoria);
  }

  /// RN-27: "Compras frecuentes" para la lista [listaId].
  Future<List<Producto>> sugerencias(int listaId) async {
    final usos = await _repo.usosDesde(Sugerencias.desde(_ahora()));
    final enLaLista = (await _repo.itemsDeLista(listaId))
        .map((i) => i.productoId)
        .whereType<int>()
        .toSet();
    return Sugerencias.frecuentes(usos, enLaLista: enLaLista);
  }

  /// Agrega un producto a una lista (RN-20 a RN-25, RN-28).
  ///
  /// - Reutiliza el producto del catálogo con el mismo nombre normalizado,
  ///   o lo crea (RN-20).
  /// - Si ya está en la lista con la misma unidad, suma la cantidad y la fila
  ///   conserva su orden; con otra unidad, va en fila aparte (RN-24).
  /// - Sin precio escrito, lo toma del catálogo una sola vez (RN-25).
  Future<Resultado<void>> agregarProducto(
    int listaId,
    FormularioProducto formulario,
  ) async {
    final validado = _validar(formulario);
    if (validado is Fallo<_Validado>) return Fallo(validado.mensaje);
    final datos = (validado as Exito<_Validado>).valor;

    return _atomico(() async {
      final lista = await _repo.lista(listaId);
      if (lista == null || lista.archivada) {
        throw const _Cancelar(_listaInactiva);
      }
      final ahora = _ahora();
      final normalizado = Nombre.normalizar(datos.nombre);
      final productoId =
          (await _repo.productoPorNombreNormalizado(normalizado))?.id ??
          await _repo.crearProducto(
            nombre: datos.nombre,
            nombreNormalizado: normalizado,
            categoria: formulario.categoria,
            unidadDefecto: formulario.unidad,
            creadoEn: ahora,
          );

      final items = await _repo.itemsDeLista(listaId);
      final existente = items
          .where(
            (i) => i.productoId == productoId && i.unidad == formulario.unidad,
          )
          .firstOrNull;

      if (existente != null) {
        await _repo.actualizarItem(
          existente.id,
          CambiosItem(
            cantidad: _sumar(existente.cantidad, datos.cantidad),
            // Un precio escrito ahora reemplaza al anterior; si no se
            // escribió, la fila conserva el suyo.
            cambiarPrecio: datos.precio != null,
            precioEstimado: datos.precio,
            origenPrecio: datos.precio == null ? null : OrigenPrecio.manual,
          ),
        );
        return;
      }

      final (precio, origen) = datos.precio != null
          ? (datos.precio, OrigenPrecio.manual)
          : await _precioDelCatalogo(productoId, formulario.unidad);
      await _repo.insertarItem(
        NuevoItem(
          listaId: listaId,
          productoId: productoId,
          nombre: datos.nombre,
          cantidad: datos.cantidad,
          unidad: formulario.unidad,
          categoria: formulario.categoria,
          orden: OrdenLista.siguiente(items),
          agregadoEn: ahora,
          precioEstimado: precio,
          origenPrecio: origen,
        ),
      );
    });
  }

  /// Cambia cantidad, unidad, categoría o precio de un producto de la lista.
  ///
  /// Si queda con la misma unidad que otra fila del mismo producto, las dos
  /// se juntan en esa fila (RN-24). Si cambia la unidad y el precio venía del
  /// catálogo, se vuelve a calcular para la unidad nueva (RN-25).
  Future<Resultado<void>> editarProducto(
    int itemId,
    FormularioProducto formulario,
  ) async {
    final validado = _validar(formulario);
    if (validado is Fallo<_Validado>) return Fallo(validado.mensaje);
    final datos = (validado as Exito<_Validado>).valor;

    return _atomico(() async {
      final item = await _repo.item(itemId);
      if (item == null) throw const _Cancelar('Este producto ya no está');
      final lista = await _repo.lista(item.listaId);
      if (lista == null || lista.archivada) {
        throw const _Cancelar(_listaInactiva);
      }

      var precio = item.precioEstimado;
      var origen = item.origenPrecio;
      if (formulario.precioEditado) {
        precio = datos.precio;
        origen = precio == null ? null : OrigenPrecio.manual;
      } else if (formulario.unidad != item.unidad &&
          item.origenPrecio == OrigenPrecio.catalogo &&
          item.productoId != null) {
        (precio, origen) = await _precioDelCatalogo(
          item.productoId!,
          formulario.unidad,
        );
      }

      final otra = (await _repo.itemsDeLista(item.listaId))
          .where(
            (i) =>
                i.id != item.id &&
                i.productoId != null &&
                i.productoId == item.productoId &&
                i.unidad == formulario.unidad,
          )
          .firstOrNull;

      if (otra != null) {
        await _repo.actualizarItem(
          otra.id,
          CambiosItem(
            cantidad: _sumar(otra.cantidad, datos.cantidad),
            categoria: formulario.categoria,
            cambiarPrecio: formulario.precioEditado,
            precioEstimado: precio,
            origenPrecio: origen,
          ),
        );
        await _repo.borrarItem(item.id);
        return;
      }

      await _repo.actualizarItem(
        item.id,
        CambiosItem(
          cantidad: datos.cantidad,
          unidad: formulario.unidad,
          categoria: formulario.categoria,
          cambiarPrecio: true,
          precioEstimado: precio,
          origenPrecio: origen,
        ),
      );
    });
  }

  /// RN-26: marcar o desmarcar no cambia precio, cantidad ni orden.
  Future<void> marcar(int itemId, {required bool marcado}) =>
      _repo.actualizarItem(itemId, CambiosItem(marcado: marcado));

  Future<void> quitarProducto(int itemId) => _repo.borrarItem(itemId);

  /// RN-28: el usuario arrastró un producto dentro de [grupo].
  Future<void> reordenar(List<ItemLista> grupo, int desde, int hasta) =>
      _repo.cambiarOrdenes(OrdenLista.reordenar(grupo, desde, hasta));

  /// RN-25: "Actualizar precios desde el catálogo". Recalcula solo los
  /// precios con origen `catalogo`; los escritos a mano no se tocan.
  /// Devuelve cuántos cambiaron.
  Future<int> actualizarPreciosDesdeCatalogo(int listaId) {
    return _repo.transaccion(() async {
      var cambiados = 0;
      for (final item in await _repo.itemsDeLista(listaId)) {
        final productoId = item.productoId;
        if (item.origenPrecio != OrigenPrecio.catalogo || productoId == null) {
          continue;
        }
        final (precio, origen) = await _precioDelCatalogo(
          productoId,
          item.unidad,
        );
        if (precio == item.precioEstimado) continue;
        await _repo.actualizarItem(
          item.id,
          CambiosItem(
            cambiarPrecio: true,
            precioEstimado: precio,
            origenPrecio: origen,
          ),
        );
        cambiados++;
      }
      return cambiados;
    });
  }

  // ─────────────────────────────── Apoyo ───────────────────────────────

  static const _listaInactiva = 'Esta lista ya no está activa';

  /// Corre [accion] en una transacción. Un [_Cancelar] la deshace completa
  /// y se devuelve como [Fallo] con su mensaje.
  Future<Resultado<T>> _atomico<T>(Future<T> Function() accion) async {
    try {
      return Exito(await _repo.transaccion(accion));
    } on _Cancelar catch (e) {
      return Fallo(e.mensaje);
    }
  }

  /// RN-24: suma de cantidades; si pasa del máximo, cancela la transacción.
  static Cantidad _sumar(Cantidad a, Cantidad b) => switch (a.sumar(b)) {
    Exito(:final valor) => valor,
    Fallo(:final mensaje) => throw _Cancelar(mensaje),
  };

  /// RN-25: precio de 1 [unidad] desde el catálogo, con origen `catalogo`.
  /// Sin precios de esa dimensión queda sin precio.
  Future<(Dinero?, OrigenPrecio?)> _precioDelCatalogo(
    int productoId,
    Unidad unidad,
  ) async {
    final precio = CalculoPrecios.estimadoDesdeCatalogo(
      await _repo.preciosDe(productoId),
      unidad,
    );
    return precio == null ? (null, null) : (precio, OrigenPrecio.catalogo);
  }

  /// RN-20, RN-21 y RN-32.
  static Resultado<_Validado> _validar(FormularioProducto f) {
    final nombre = Nombre.validarProducto(f.nombre);
    if (nombre is Fallo<String>) return Fallo(nombre.mensaje);
    final cantidad = Cantidad.desdeTexto(f.cantidad, f.unidad);
    if (cantidad is Fallo<Cantidad>) return Fallo(cantidad.mensaje);
    Dinero? precio;
    if (f.precio.trim().isNotEmpty) {
      final leido = Dinero.desdeTexto(f.precio);
      if (leido is Fallo<Dinero>) return Fallo(leido.mensaje);
      precio = (leido as Exito<Dinero>).valor;
    }
    return Exito(
      _Validado(
        (nombre as Exito<String>).valor,
        (cantidad as Exito<Cantidad>).valor,
        precio,
      ),
    );
  }
}

final class _Validado {
  const _Validado(this.nombre, this.cantidad, this.precio);

  final String nombre;
  final Cantidad cantidad;
  final Dinero? precio;
}

/// Deshace la transacción de [CasosListas.terminarCompra] con un mensaje.
final class _Cancelar implements Exception {
  const _Cancelar(this.mensaje);

  final String mensaje;
}
