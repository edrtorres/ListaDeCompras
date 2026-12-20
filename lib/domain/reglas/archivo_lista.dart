import 'dart:convert';

import '../comun/resultado.dart';
import '../constantes/valores_configurables.dart';
import '../entidades/item_lista.dart';
import '../entidades/lista.dart';
import '../entidades/lista_compartida.dart';
import '../valores/cantidad.dart';
import '../valores/categoria.dart';
import '../valores/nombre.dart';
import '../valores/unidad.dart';

/// Qué se puede compartir de una lista (RN-13 y RN-63).
sealed class RevisionCompartir {
  const RevisionCompartir();
}

/// La lista completa cabe en el archivo.
final class CompartirTodo extends RevisionCompartir {
  const CompartirTodo();
}

/// La lista pasa de `MAX_PRODUCTOS_ARCHIVO`, pero sus pendientes caben:
/// se avisa y se ofrece compartir solo los pendientes (RN-63).
final class CompartirSoloPendientes extends RevisionCompartir {
  const CompartirSoloPendientes(this.aviso, this.pendientes);

  final String aviso;
  final int pendientes;
}

/// No se puede compartir: vacía, o ni los pendientes caben (RN-13, RN-63).
final class NoSePuedeCompartir extends RevisionCompartir {
  const NoSePuedeCompartir(this.mensaje);

  final String mensaje;
}

/// Archivo JSON para compartir listas (RN-60 a RN-64).
///
/// Formato (versión `VERSION_ARCHIVO`):
/// `{"v":1,"nombre":"Súper","productos":[{"nombre":"Leche","cantidad":2000,
/// "unidad":"litro","categoria":"lacteosYHuevos"}]}`. La cantidad va en
/// milésimas (RN-21).
abstract final class ArchivoLista {
  static const mensajeInvalido = 'Este archivo no es una lista válida';
  static const mensajeVacia = 'Una lista vacía no se puede compartir';

  /// RN-61: texto que acompaña al archivo.
  static const textoAcompana = 'Abre este archivo con la app Lista de compras';

  /// RN-63: aviso para una lista con más productos de los que caben.
  static String avisoDemasiados(int productos) =>
      'Esta lista tiene $productos productos; se pueden compartir hasta '
      '${ValoresConfigurables.maxProductosArchivo}';

  /// RN-13 y RN-63: decide si se comparte todo, solo los pendientes o nada.
  /// Nunca recorta la lista sin avisar.
  static RevisionCompartir revisar(ListaConItems lista) {
    final total = lista.items.length;
    if (total == 0) return const NoSePuedeCompartir(mensajeVacia);
    if (total <= ValoresConfigurables.maxProductosArchivo) {
      return const CompartirTodo();
    }
    final pendientes = lista.items.where((i) => !i.marcado).length;
    if (pendientes > 0 &&
        pendientes <= ValoresConfigurables.maxProductosArchivo) {
      return CompartirSoloPendientes(avisoDemasiados(total), pendientes);
    }
    return NoSePuedeCompartir(avisoDemasiados(total));
  }

  /// RN-61: `<nombre de la lista>.json`, cambiando por "-" los caracteres
  /// que Android no acepta en un nombre de archivo.
  static String nombreArchivo(String nombreLista) {
    final limpio = nombreLista
        .replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1F]'), '-')
        .trim();
    return '${limpio.isEmpty ? 'Lista' : limpio}.json';
  }

  /// RN-60 a RN-62: arma el archivo. Con [soloPendientes] solo viajan los
  /// productos sin marcar (RN-63). No lleva montos ni moneda.
  static Resultado<ArchivoGenerado> codificar(
    ListaConItems lista, {
    bool soloPendientes = false,
  }) {
    final items = soloPendientes
        ? lista.items.where((i) => !i.marcado).toList()
        : lista.items;
    if (items.isEmpty) return const Fallo(mensajeVacia);
    if (items.length > ValoresConfigurables.maxProductosArchivo) {
      return Fallo(avisoDemasiados(items.length));
    }
    final mapa = <String, Object?>{
      'v': ValoresConfigurables.versionArchivo,
      'nombre': lista.lista.nombre,
      'productos': [for (final item in items) _aMapa(item)],
    };
    final bytes = utf8.encode(const JsonEncoder.withIndent('  ').convert(mapa));
    if (bytes.length > ValoresConfigurables.maxTamanoArchivo) {
      return Fallo(avisoDemasiados(items.length));
    }
    return Exito(
      ArchivoGenerado(
        nombreArchivo: nombreArchivo(lista.lista.nombre),
        bytes: bytes,
        texto: textoAcompana,
      ),
    );
  }

  /// RN-64: lee y valida un archivo recibido. Nunca lanza excepciones.
  /// Los campos desconocidos (como la moneda o el precio de versiones
  /// anteriores) se ignoran.
  static Resultado<ListaCompartida> decodificar(List<int> bytes) {
    if (bytes.isEmpty || bytes.length > ValoresConfigurables.maxTamanoArchivo) {
      return const Fallo(mensajeInvalido);
    }
    try {
      final mapa = jsonDecode(utf8.decode(bytes));
      if (mapa is! Map) return const Fallo(mensajeInvalido);
      if (mapa['v'] != ValoresConfigurables.versionArchivo) {
        return const Fallo(mensajeInvalido);
      }
      final nombre = mapa['nombre'];
      final productos = mapa['productos'];
      if (nombre is! String ||
          productos is! List ||
          productos.isEmpty ||
          productos.length > ValoresConfigurables.maxProductosArchivo) {
        return const Fallo(mensajeInvalido);
      }
      final nombreValido = Nombre.validarLista(nombre);
      if (nombreValido is! Exito<String> || nombreValido.valor != nombre) {
        return const Fallo(mensajeInvalido);
      }
      final leidos = <ProductoCompartido>[];
      for (final producto in productos) {
        final leido = _leerProducto(producto);
        if (leido == null) return const Fallo(mensajeInvalido);
        leidos.add(leido);
      }
      return Exito(ListaCompartida(nombre: nombre, productos: leidos));
    } catch (_) {
      return const Fallo(mensajeInvalido);
    }
  }

  /// RN-64: un producto debe cumplir RN-20, RN-21, RN-22 y RN-23.
  static ProductoCompartido? _leerProducto(Object? producto) {
    if (producto is! Map) return null;
    final nombre = producto['nombre'];
    final cantidad = producto['cantidad'];
    final unidadTexto = producto['unidad'];
    final categoriaTexto = producto['categoria'];
    if (nombre is! String ||
        cantidad is! int ||
        unidadTexto is! String ||
        categoriaTexto is! String) {
      return null;
    }
    final unidad = Unidad.values
        .where((u) => u.name == unidadTexto)
        .firstOrNull;
    final categoria = Categoria.values
        .where((c) => c.name == categoriaTexto)
        .firstOrNull;
    final nombreValido = Nombre.validarProducto(nombre);
    if (unidad == null ||
        categoria == null ||
        nombreValido is! Exito<String> ||
        nombreValido.valor != nombre ||
        cantidad < ValoresConfigurables.cantidadMin) {
      return null;
    }
    final cantidadValida = Cantidad.desdeTexto(
      Cantidad(cantidad).formatear(),
      unidad,
    );
    if (cantidadValida is Fallo<Cantidad>) return null;
    return ProductoCompartido(
      nombre: nombre,
      cantidadMilesimas: cantidad,
      unidad: unidad,
      categoria: categoria,
    );
  }

  static Map<String, Object?> _aMapa(ItemLista item) => {
    'nombre': item.nombre,
    'cantidad': item.cantidad.milesimas,
    'unidad': item.unidad.name,
    'categoria': item.categoria.name,
  };
}
