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
import '../reglas/unidades_lista.dart';
import '../repositorios/repositorio_listas.dart';
import '../valores/cantidad.dart';
import '../valores/categoria.dart';
import '../valores/dinero.dart';
import '../valores/nombre.dart';
import '../valores/unidad.dart';
import '../textos/textos.dart';

/// Lo que el usuario escribió al agregar o editar un producto de una lista.
/// El producto se elige del catálogo (RN-29); la cantidad llega como texto y
/// el dominio la valida (RN-03, RN-21).
final class FormularioProducto {
  const FormularioProducto({required this.cantidad, required this.unidad});

  final String cantidad;
  final Unidad unidad;
}

/// Resultado de importar un archivo (RN-65).
final class ResultadoImportar {
  const ResultadoImportar({
    required this.listaId,
    required this.productosNuevos,
  });

  final int listaId;

  /// Productos del archivo que no estaban en el catálogo y se crearon.
  final int productosNuevos;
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

  static String get avisoLimiteListas => Textos.actual.limiteListas;

  /// RN-12 al importar un archivo como lista nueva (texto de la regla).
  static String get avisoLimiteImportar => Textos.actual.limiteImportar;

  /// RN-76.
  static String get avisoRepetirPro => Textos.actual.repetirPro;

  /// RN-75 al importar: los productos nuevos no caben en el catálogo.
  static String get avisoLimiteProductosImportar =>
      Textos.actual.limiteProductosImportar;

  /// RN-15 y RN-72: no cabe la lista nueva con los pendientes.
  static String get avisoLimitePasarPendientes =>
      Textos.actual.limitePendientes;

  /// RN-10 y RN-12. Devuelve el id de la lista nueva.
  Future<Resultado<int>> crearLista(String nombre, {required bool esPro}) {
    final valido = Nombre.validarLista(nombre);
    if (valido is Fallo<String>) return Future.value(Fallo(valido.mensaje));
    final limpio = (valido as Exito<String>).valor;
    return _atomico(() async {
      final activas = await _repo.contarListasActivas();
      if (!puedeCrearLista(activas, esPro: esPro)) {
        throw _Cancelar(avisoLimiteListas);
      }
      return _repo.crearLista(limpio, _ahora());
    });
  }

  /// RN-10 y RN-12: lista nueva con el nombre por defecto ("Compra del 20
  /// dic"). Devuelve su id.
  Future<Resultado<int>> crearListaNueva({required bool esPro}) =>
      crearLista(Nombre.porDefectoLista(_ahora()), esPro: esPro);

  /// RN-16: "Repetir" una compra terminada. Crea una lista activa con los
  /// mismos productos, cantidades y unidades, sin tachar y con el nombre por
  /// defecto. Nombre y categoría son los actuales del catálogo; los
  /// productos que ya no están en él se omiten. Respeta RN-12.
  Future<Resultado<int>> repetirCompra(int listaId, {required bool esPro}) {
    return _atomico(() async {
      final lista = await _repo.lista(listaId);
      if (lista == null || !lista.archivada) {
        throw _Cancelar(Textos.actual.compraNoTerminada);
      }
      if (!EstadoPro.repetirDisponible(esPro: esPro)) {
        throw _Cancelar(avisoRepetirPro);
      }
      final activas = await _repo.contarListasActivas();
      if (!puedeCrearLista(activas, esPro: esPro)) {
        throw _Cancelar(avisoLimiteListas);
      }
      final ahora = _ahora();
      final nueva = await _repo.crearLista(
        Nombre.porDefectoLista(ahora),
        ahora,
      );
      final items = OrdenLista.paraRepetir(await _repo.itemsDeLista(listaId));
      var orden = 1;
      for (final item in items) {
        final productoId = item.productoId;
        if (productoId == null) continue;
        final producto = await _repo.producto(productoId);
        if (producto == null) continue;
        await _repo.insertarItem(
          NuevoItem(
            listaId: nueva,
            productoId: productoId,
            nombre: producto.nombre,
            cantidad: item.cantidad,
            unidad: item.unidad,
            categoria: producto.categoria,
            orden: orden++,
            agregadoEn: ahora,
          ),
        );
      }
      return nueva;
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
  /// el nombre por defecto de hoy (RN-10), con su cantidad, unidad, categoría
  /// y orden; como toda lista activa, usa los precios de hoy (RN-25).
  /// Devuelve el id de la lista nueva, o null si no se creó.
  Future<Resultado<int?>> terminarCompra(
    int listaId, {
    required bool pasarPendientes,
    required bool esPro,
  }) {
    return _atomico(() async {
      final lista = await _repo.lista(listaId);
      if (lista == null || lista.archivada) {
        throw _Cancelar(_listaInactiva);
      }
      final todos = await _repo.itemsDeLista(listaId);
      final pendientes = todos.where((i) => !i.marcado).toList();

      // La lista que se archiva deja de contar (RN-15), pero tras bajar de
      // Pro puede seguir habiendo más listas que el límite (RN-72): entonces
      // no se crea la lista nueva y se avisa antes de archivar nada.
      if (pasarPendientes && pendientes.isNotEmpty) {
        final activasDespues = await _repo.contarListasActivas() - 1;
        if (!puedeCrearLista(activasDespues, esPro: esPro)) {
          throw _Cancelar(avisoLimitePasarPendientes);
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

      final nueva = await _repo.crearLista(
        Nombre.porDefectoLista(ahora),
        ahora,
      );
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

  /// RN-65: aviso después de importar si se crearon productos.
  static String avisoProductosNuevos(int n) => Textos.actual.productosNuevos(n);

  /// RN-22: mensaje si se pide una unidad que no se puede convertir desde
  /// la presentación del producto.
  static String avisoUnidadIncompatible(Producto producto) =>
      Textos.actual.seVendePor(producto.nombre, producto.unidadDefecto);

  /// RN-29: mensaje cuando el producto buscado no está en el catálogo.
  static String get avisoNoEnCatalogo => Textos.actual.noEnCatalogo;

  /// RN-22 y RN-29: unidad por defecto al agregar [producto] a una lista: la
  /// última usada con ese producto si es compatible con su presentación; si
  /// no, la de la presentación (RN-34).
  Future<Unidad> unidadPorDefecto(Producto producto) async =>
      UnidadesLista.porDefecto(
        preferida: await _repo.ultimaUnidadUsada(producto.id),
        delProducto: producto.unidadDefecto,
      );

  /// RN-22: unidades que se ofrecen para [item] en la lista: las de la
  /// misma dimensión que la presentación del producto.
  static List<Unidad> unidadesPara(ItemLista item) =>
      UnidadesLista.compatibles(item.unidadProducto);

  /// RN-29: tocar un producto en el buscador lo agrega con cantidad 1 en su
  /// unidad por defecto. Si ya está con esa unidad, suma 1 (RN-24).
  Future<Resultado<void>> agregarRapido(int listaId, int productoId) async {
    final producto = await _repo.producto(productoId);
    if (producto == null) return Fallo(avisoNoEnCatalogo);
    final unidad = await unidadPorDefecto(producto);
    return agregarProducto(
      listaId,
      productoId,
      FormularioProducto(cantidad: Cantidad.uno.formatear(), unidad: unidad),
    );
  }

  /// RN-29: botones − y + de un producto ya agregado. Bajar de la cantidad
  /// mínima del paso lo quita de la lista.
  Future<Resultado<void>> ajustarCantidad(int itemId, {required bool sube}) {
    return _atomico(() async {
      final item = await _repo.item(itemId);
      if (item == null) throw _Cancelar(Textos.actual.productoYaNoEstaEnLista);
      final lista = await _repo.lista(item.listaId);
      if (lista == null || lista.archivada) {
        throw _Cancelar(_listaInactiva);
      }
      final nueva = item.cantidad.paso(sube: sube);
      if (!sube && nueva == item.cantidad) {
        await _repo.borrarItem(itemId);
        return;
      }
      await _repo.actualizarItem(itemId, CambiosItem(cantidad: nueva));
    });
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

  /// Agrega a una lista un producto del catálogo (RN-21 a RN-25, RN-28,
  /// RN-29). En una lista no se crean productos.
  ///
  /// - Nombre y categoría son los del catálogo (RN-20, RN-23).
  /// - Si ya está en la lista con la misma unidad, suma la cantidad y la fila
  ///   conserva su orden; con otra unidad, va en fila aparte (RN-24).
  /// - El costo estimado se deriva de precios actuales de tiendas (RN-25).
  Future<Resultado<void>> agregarProducto(
    int listaId,
    int productoId,
    FormularioProducto formulario,
  ) async {
    final validado = _validar(formulario);
    if (validado is Fallo<Cantidad>) return Fallo(validado.mensaje);
    final cantidad = (validado as Exito<Cantidad>).valor;

    return _atomico(() async {
      final lista = await _repo.lista(listaId);
      if (lista == null || lista.archivada) {
        throw _Cancelar(_listaInactiva);
      }
      final producto = await _repo.producto(productoId);
      if (producto == null) throw _Cancelar(avisoNoEnCatalogo);
      final ahora = _ahora();
      // RN-22: solo unidades compatibles con la presentación del producto.
      if (formulario.unidad.dimension != producto.unidadDefecto.dimension) {
        throw _Cancelar(avisoUnidadIncompatible(producto));
      }

      final items = await _repo.itemsDeLista(listaId);
      final existente = items
          .where(
            (i) => i.productoId == productoId && i.unidad == formulario.unidad,
          )
          .firstOrNull;

      if (existente != null) {
        await _repo.actualizarItem(
          existente.id,
          CambiosItem(cantidad: _sumar(existente.cantidad, cantidad)),
        );
        return;
      }

      await _repo.insertarItem(
        NuevoItem(
          listaId: listaId,
          productoId: productoId,
          nombre: producto.nombre,
          cantidad: cantidad,
          unidad: formulario.unidad,
          categoria: producto.categoria,
          orden: OrdenLista.siguiente(items),
          agregadoEn: ahora,
        ),
      );
    });
  }

  /// Cambia la cantidad o la unidad de un producto de la lista. La categoría
  /// se cambia en el catálogo (RN-23, RN-38).
  ///
  /// Si queda con la misma unidad que otra fila del mismo producto, las dos
  /// se juntan en esa fila (RN-24), que queda tachada solo si las dos lo
  /// estaban. Los costos se derivan de precios de tienda.
  Future<Resultado<void>> editarProducto(
    int itemId,
    FormularioProducto formulario,
  ) async {
    final validado = _validar(formulario);
    if (validado is Fallo<Cantidad>) return Fallo(validado.mensaje);
    final cantidad = (validado as Exito<Cantidad>).valor;

    return _atomico(() async {
      final item = await _repo.item(itemId);
      if (item == null) throw _Cancelar(Textos.actual.productoYaNoEstaEnLista);
      final lista = await _repo.lista(item.listaId);
      if (lista == null || lista.archivada) {
        throw _Cancelar(_listaInactiva);
      }
      final productoId = item.productoId;
      final producto = productoId == null
          ? null
          : await _repo.producto(productoId);
      // RN-22: solo unidades compatibles con la presentación del producto.
      if (producto != null &&
          formulario.unidad.dimension != producto.unidadDefecto.dimension) {
        throw _Cancelar(avisoUnidadIncompatible(producto));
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
        // RN-24: tachada solo si las dos ya estaban tachadas.
        await _repo.actualizarItem(
          otra.id,
          CambiosItem(
            cantidad: _sumar(otra.cantidad, cantidad),
            marcado: otra.marcado && item.marcado,
          ),
        );
        await _repo.borrarItem(item.id);
        return;
      }

      await _repo.actualizarItem(
        item.id,
        CambiosItem(cantidad: cantidad, unidad: formulario.unidad),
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

  Future<void> quitarProducto(int itemId) => _repo.borrarItem(itemId);

  /// RN-87: "Deshacer" después de quitar un producto deslizándolo. Lo vuelve
  /// a poner con su cantidad, unidad, orden y marcado.
  Future<void> restaurarProducto(ItemLista item) {
    return _repo.transaccion(() async {
      final lista = await _repo.lista(item.listaId);
      final productoId = item.productoId;
      if (lista == null || lista.archivada || productoId == null) return;
      final id = await _repo.insertarItem(
        NuevoItem(
          listaId: item.listaId,
          productoId: productoId,
          nombre: item.nombre,
          cantidad: item.cantidad,
          unidad: item.unidad,
          categoria: item.categoria,
          orden: item.orden,
          agregadoEn: item.agregadoEn,
        ),
      );
      if (item.marcado) {
        await _repo.actualizarItem(id, const CambiosItem(marcado: true));
      }
    });
  }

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
  /// Los productos que no están en el catálogo se crean en él (RN-65).
  Future<Resultado<ResultadoImportar>> importarLista(
    ListaCompartida recibida, {
    int? combinarListaId,
    required bool esPro,
  }) {
    return _atomico(() async {
      final ahora = _ahora();
      if (!esPro) await _revisarCatalogoGratis(recibida);
      final int destino;
      if (combinarListaId != null) {
        final lista = await _repo.lista(combinarListaId);
        if (lista == null || lista.archivada) {
          throw _Cancelar(_listaInactiva);
        }
        destino = lista.id;
      } else {
        final activas = await _repo.contarListasActivas();
        if (!puedeCrearLista(activas, esPro: esPro)) {
          throw _Cancelar(avisoLimiteImportar);
        }
        destino = await _repo.crearLista(
          await _nombreParaImportar(recibida.nombre),
          ahora,
        );
      }
      final nuevos = await _agregarProductosImportados(
        destino,
        recibida,
        ahora,
      );
      return ResultadoImportar(listaId: destino, productosNuevos: nuevos);
    });
  }

  /// RN-65, RN-66 y RN-28: agrega los productos en el orden del archivo;
  /// el mismo producto con la misma unidad suma cantidades (RN-24), también
  /// si se repite dentro del mismo archivo. Devuelve cuántos productos se
  /// crearon en el catálogo (RN-65).
  Future<int> _agregarProductosImportados(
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
    var nuevos = 0;

    for (final producto in recibida.productos) {
      final (
        :productoId,
        :nombre,
        :categoria,
        :unidadProducto,
        :creado,
      ) = await _productoDelCatalogo(
        producto.nombre,
        categoria: producto.categoria,
        unidad: producto.unidad,
        ahora: ahora,
      );
      if (creado) nuevos++;
      // RN-22 y RN-66: la unidad del archivo se ajusta a la presentación del
      // producto del catálogo local si no se puede convertir.
      final (:cantidad, :unidad) = UnidadesLista.ajustar(
        Cantidad(producto.cantidadMilesimas),
        producto.unidad,
        unidadProducto,
      );
      final clave = (productoId, unidad);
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
          unidad: unidad,
          categoria: categoria,
          orden: orden++,
          agregadoEn: ahora,
        ),
      );
      filas[clave] = (id, cantidad);
    }
    return nuevos;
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

  /// RN-20, RN-23 y RN-65: el producto del catálogo con ese nombre
  /// normalizado (con su nombre y categoría guardados), o uno nuevo con la
  /// categoría y unidad del archivo. Solo se usa al importar.
  Future<
    ({
      int productoId,
      String nombre,
      Categoria categoria,
      Unidad unidadProducto,
      bool creado,
    })
  >
  _productoDelCatalogo(
    String nombre, {
    required Categoria categoria,
    required Unidad unidad,
    required DateTime ahora,
  }) async {
    final normalizado = Nombre.normalizar(nombre);
    final existente = await _repo.productoPorNombreNormalizado(normalizado);
    if (existente != null) {
      return (
        productoId: existente.id,
        nombre: existente.nombre,
        categoria: existente.categoria,
        unidadProducto: existente.unidadDefecto,
        creado: false,
      );
    }
    final id = await _repo.crearProducto(
      nombre: nombre,
      nombreNormalizado: normalizado,
      categoria: categoria,
      unidadDefecto: unidad,
      creadoEn: ahora,
    );
    return (
      productoId: id,
      nombre: nombre,
      categoria: categoria,
      unidadProducto: unidad,
      creado: true,
    );
  }

  /// RN-75: en gratis, los productos que la lista crearía en el catálogo
  /// deben caber en `MAX_PRODUCTOS_GRATIS`; si no, no se importa nada.
  Future<void> _revisarCatalogoGratis(ListaCompartida recibida) async {
    final nuevos = <String>{};
    for (final producto in recibida.productos) {
      final normalizado = Nombre.normalizar(producto.nombre);
      if (await _repo.productoPorNombreNormalizado(normalizado) == null) {
        nuevos.add(normalizado);
      }
    }
    if (nuevos.isEmpty) return;
    final total = await _repo.contarProductos() + nuevos.length - 1;
    if (!EstadoPro.puedeCrearProducto(total: total, esPro: false)) {
      throw _Cancelar(avisoLimiteProductosImportar);
    }
  }

  // ─────────────────────────────── Apoyo ───────────────────────────────

  static String get _listaInactiva => Textos.actual.listaInactiva;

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

  /// RN-21 y RN-22.
  static Resultado<Cantidad> _validar(FormularioProducto f) =>
      Cantidad.desdeTexto(f.cantidad, f.unidad);
}

/// Cancela la transacción de un caso de uso y la deshace completa; su
/// mensaje se devuelve como [Fallo].
final class _Cancelar implements Exception {
  const _Cancelar(this.mensaje);

  final String mensaje;
}
