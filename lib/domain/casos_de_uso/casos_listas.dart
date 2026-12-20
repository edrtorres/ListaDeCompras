import '../comun/resultado.dart';
import '../constantes/valores_configurables.dart';
import '../entidades/item_lista.dart';
import '../entidades/lista.dart';
import '../entidades/lista_compartida.dart';
import '../entidades/producto.dart';
import '../reglas/cuentas_compra.dart';
import '../reglas/estado_pro.dart';
import '../reglas/orden_lista.dart';
import '../reglas/sugerencias.dart';
import '../repositorios/repositorio_listas.dart';
import '../valores/cantidad.dart';
import '../valores/categoria.dart';
import '../valores/dinero.dart';
import '../valores/nombre.dart';
import '../valores/unidad.dart';

/// Lo que el usuario escribió en la pantalla de agregar o editar un producto.
/// Llega como texto: el dominio lo valida (RN-03).
final class FormularioProducto {
  const FormularioProducto({
    required this.nombre,
    required this.cantidad,
    required this.unidad,
    required this.categoria,
  });

  final String nombre;
  final String cantidad;
  final Unidad unidad;
  final Categoria categoria;
}

/// Unidad y categoría sugeridas para un producto (RN-22, RN-23).
final class ValoresPorDefecto {
  const ValoresPorDefecto(this.unidad, this.categoria);

  final Unidad unidad;
  final Categoria categoria;
}

/// Lo que se ofrece al recibir un archivo (RN-12, RN-65).
final class OpcionesImportar {
  const OpcionesImportar({
    required this.paraCombinar,
    required this.ofrecerNueva,
  });

  /// RN-65: listas activas con las que se puede combinar.
  final List<Lista> paraCombinar;

  /// RN-12: si se puede agregar como lista nueva sin pasar el límite.
  final bool ofrecerNueva;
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
      EstadoPro.puedeCrearLista(activas: activas, esPro: esPro);

  static const avisoLimiteListas =
      'La versión gratis permite ${ValoresConfigurables.maxListasGratis} '
      'listas activas. Termina o elimina una para crear otra';

  /// RN-12 al importar un archivo como lista nueva (texto de la regla).
  static const avisoLimiteImportar =
      'Alcanzaste el límite de listas. Combina con una existente o elimina una';

  /// RN-15 y RN-72: no cabe la lista nueva con los pendientes.
  static const avisoLimitePasarPendientes =
      'La versión gratis permite ${ValoresConfigurables.maxListasGratis} '
      'listas activas. Elige "Archivar así" o elimina una lista';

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
  /// el mismo nombre, con su cantidad, unidad, categoría y orden.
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
      final todos = await _repo.itemsDeLista(listaId);
      final pendientes = todos.where((i) => !i.marcado).toList();

      // La lista que se archiva deja de contar (RN-15), pero tras bajar de
      // Pro puede seguir habiendo más listas que el límite (RN-72): entonces
      // no se crea la lista nueva y se avisa antes de archivar nada.
      if (pasarPendientes && pendientes.isNotEmpty) {
        final activasDespues = await _repo.contarListasActivas() - 1;
        if (!puedeCrearLista(activasDespues, esPro: esPro)) {
          throw const _Cancelar(avisoLimitePasarPendientes);
        }
      }
      final ahora = _ahora();
      final cuentas = CuentasCompraReglas.calcular(todos, lista.presupuesto);
      await _repo.guardarResumenCompra(
        nombreLista: lista.nombre,
        gastado: cuentas.enElCarrito,
        presupuesto: lista.presupuesto,
        fecha: ahora,
      );
      await _repo.archivarLista(listaId, ahora);

      if (!pasarPendientes || pendientes.isEmpty) return null;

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
  /// - El costo estimado se deriva de precios actuales de tiendas (RN-25).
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
      // RN-20: se reutiliza el producto del catálogo, con su nombre.
      final (:productoId, :nombre) = await _productoDelCatalogo(
        datos.nombre,
        categoria: formulario.categoria,
        unidad: formulario.unidad,
        ahora: ahora,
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
          CambiosItem(cantidad: _sumar(existente.cantidad, datos.cantidad)),
        );
        return;
      }

      await _repo.insertarItem(
        NuevoItem(
          listaId: listaId,
          productoId: productoId,
          nombre: nombre,
          cantidad: datos.cantidad,
          unidad: formulario.unidad,
          categoria: formulario.categoria,
          orden: OrdenLista.siguiente(items),
          agregadoEn: ahora,
        ),
      );
    });
  }

  /// Cambia cantidad, unidad, categoría o precio de un producto de la lista.
  ///
  /// Si queda con la misma unidad que otra fila del mismo producto, las dos
  /// se juntan en esa fila (RN-24). Los costos se derivan de precios de tienda.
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
        ),
      );
    });
  }

  /// RN-26: marcar o desmarcar no cambia precio, cantidad ni orden.
  Future<void> marcar(int itemId, {required bool marcado}) =>
      _repo.actualizarItem(itemId, CambiosItem(marcado: marcado));

  /// RN-80: pone, cambia o elimina el presupuesto de una lista.
  Future<Resultado<void>> actualizarPresupuesto(
    int listaId,
    String texto,
  ) async {
    final validado = CuentasCompraReglas.presupuesto(texto);
    if (validado is Fallo<Dinero?>) return Fallo(validado.mensaje);
    await _repo.actualizarPresupuesto(
      listaId,
      (validado as Exito<Dinero?>).valor,
    );
    return const Exito(null);
  }

  /// RN-82 y RN-83: guarda el precio pagado al marcar. Vacío lo elimina.
  Future<Resultado<void>> marcarConPrecioPagado(
    int itemId,
    bool marcado,
    String precioTexto,
  ) async {
    if (!marcado) {
      await _repo.actualizarItem(itemId, CambiosItem(marcado: false));
      return const Exito(null);
    }
    Dinero? precio;
    if (precioTexto.trim().isNotEmpty) {
      final validado = Dinero.desdeTexto(precioTexto);
      if (validado is Fallo<Dinero>) return Fallo(validado.mensaje);
      precio = (validado as Exito<Dinero>).valor;
    }
    return _atomico(() async {
      await _repo.actualizarItem(itemId, CambiosItem(marcado: true));
      await _repo.actualizarPrecioPagado(itemId, precio);
    });
  }

  Future<void> quitarProducto(int itemId) => _repo.borrarItem(itemId);

  // ───────────────────────── Archivos recibidos ─────────────────────────

  /// RN-12 y RN-65: qué se le ofrece al usuario al recibir un archivo.
  Future<OpcionesImportar> opcionesImportar({required bool esPro}) async {
    final activas = await _repo.listasActivas();
    return OpcionesImportar(
      paraCombinar: activas,
      ofrecerNueva: puedeCrearLista(activas.length, esPro: esPro),
    );
  }

  /// RN-65 a RN-67: importa la lista como lista nueva o combinada con
  /// [combinarListaId]. Todo o nada: si algo falla, no queda nada a medias.
  Future<Resultado<int>> importarLista(
    ListaCompartida recibida, {
    int? combinarListaId,
    required bool esPro,
  }) {
    return _atomico(() async {
      final ahora = _ahora();
      final int destino;
      if (combinarListaId != null) {
        final lista = await _repo.lista(combinarListaId);
        if (lista == null || lista.archivada) {
          throw const _Cancelar(_listaInactiva);
        }
        destino = lista.id;
      } else {
        final activas = await _repo.contarListasActivas();
        if (!puedeCrearLista(activas, esPro: esPro)) {
          throw const _Cancelar(avisoLimiteImportar);
        }
        destino = await _repo.crearLista(
          await _nombreParaImportar(recibida.nombre),
          ahora,
        );
      }
      await _agregarProductosImportados(destino, recibida, ahora);
      return destino;
    });
  }

  /// RN-65, RN-66 y RN-28: agrega los productos en el orden del archivo;
  /// el mismo producto con la misma unidad suma cantidades (RN-24), también
  /// si se repite dentro del mismo archivo.
  Future<void> _agregarProductosImportados(
    int listaId,
    ListaCompartida recibida,
    DateTime ahora,
  ) async {
    final existentes = await _repo.itemsDeLista(listaId);
    final filas = <(int, Unidad), (int, Cantidad)>{
      for (final item in existentes)
        if (item.productoId != null)
          (item.productoId!, item.unidad): (item.id, item.cantidad),
    };
    var orden = OrdenLista.siguiente(existentes);

    for (final producto in recibida.productos) {
      final (:productoId, :nombre) = await _productoDelCatalogo(
        producto.nombre,
        categoria: producto.categoria,
        unidad: producto.unidad,
        ahora: ahora,
      );
      final cantidad = Cantidad(producto.cantidadMilesimas);
      final clave = (productoId, producto.unidad);
      final fila = filas[clave];
      if (fila != null) {
        final suma = _sumar(fila.$2, cantidad);
        await _repo.actualizarItem(fila.$1, CambiosItem(cantidad: suma));
        filas[clave] = (fila.$1, suma);
        continue;
      }
      final id = await _repo.insertarItem(
        NuevoItem(
          listaId: listaId,
          productoId: productoId,
          nombre: nombre,
          cantidad: cantidad,
          unidad: producto.unidad,
          categoria: producto.categoria,
          orden: orden++,
          agregadoEn: ahora,
        ),
      );
      filas[clave] = (id, cantidad);
    }
  }

  /// RN-11: nombre de la lista nueva al importar. Si el nombre ya existe se
  /// agrega "(2)", "(3)"... El nombre se recorta para que el sufijo quepa en
  /// `LARGO_NOMBRE_LISTA` (RN-10).
  Future<String> _nombreParaImportar(String recibido) async {
    final usados = {
      for (final n in await _repo.nombresDeListas()) Nombre.normalizar(n),
    };
    String armar(String cola) {
      final espacio = ValoresConfigurables.largoNombreLista - cola.runes.length;
      final base = String.fromCharCodes(recibido.runes.take(espacio))
          .trimRight();
      return '$base$cola';
    }

    var nombre = armar('');
    for (var n = 2; usados.contains(Nombre.normalizar(nombre)); n++) {
      nombre = armar(' ($n)');
    }
    return nombre;
  }

  /// RN-20: el producto del catálogo con ese nombre normalizado (y su
  /// nombre guardado), o uno nuevo con la categoría y unidad dadas.
  Future<({int productoId, String nombre})> _productoDelCatalogo(
    String nombre, {
    required Categoria categoria,
    required Unidad unidad,
    required DateTime ahora,
  }) async {
    final normalizado = Nombre.normalizar(nombre);
    final existente = await _repo.productoPorNombreNormalizado(normalizado);
    if (existente != null) {
      return (productoId: existente.id, nombre: existente.nombre);
    }
    final id = await _repo.crearProducto(
      nombre: nombre,
      nombreNormalizado: normalizado,
      categoria: categoria,
      unidadDefecto: unidad,
      creadoEn: ahora,
    );
    return (productoId: id, nombre: nombre);
  }

  /// RN-28: el usuario arrastró un producto dentro de [grupo].
  Future<void> reordenar(List<ItemLista> grupo, int desde, int hasta) =>
      _repo.cambiarOrdenes(OrdenLista.reordenar(grupo, desde, hasta));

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

  /// RN-20, RN-21 y RN-32.
  static Resultado<_Validado> _validar(FormularioProducto f) {
    final nombre = Nombre.validarProducto(f.nombre);
    if (nombre is Fallo<String>) return Fallo(nombre.mensaje);
    final cantidad = Cantidad.desdeTexto(f.cantidad, f.unidad);
    if (cantidad is Fallo<Cantidad>) return Fallo(cantidad.mensaje);
    return Exito(
      _Validado(
        (nombre as Exito<String>).valor,
        (cantidad as Exito<Cantidad>).valor,
      ),
    );
  }
}

final class _Validado {
  const _Validado(this.nombre, this.cantidad);

  final String nombre;
  final Cantidad cantidad;
}

/// Cancela la transacción de un caso de uso y la deshace completa; su
/// mensaje se devuelve como [Fallo].
final class _Cancelar implements Exception {
  const _Cancelar(this.mensaje);

  final String mensaje;
}
