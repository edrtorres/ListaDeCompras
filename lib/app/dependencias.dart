import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../data/archivos/repositorio_archivos_android.dart';
import '../data/base_datos/base_datos.dart';
import '../data/repositorios/repositorio_ajustes_drift.dart';
import '../data/repositorios/repositorio_catalogo_drift.dart';
import '../data/repositorios/repositorio_listas_drift.dart';
import '../data/facturacion/servicio_facturacion.dart';
import '../domain/casos_de_uso/casos_catalogo.dart';
import '../domain/casos_de_uso/casos_comparador.dart';
import '../domain/casos_de_uso/casos_ajustes.dart';
import '../domain/casos_de_uso/casos_listas.dart';
import '../domain/entidades/lista.dart';
import '../domain/repositorios/repositorio_ajustes.dart';
import '../domain/repositorios/repositorio_archivos.dart';
import '../domain/repositorios/repositorio_catalogo.dart';
import '../domain/repositorios/repositorio_listas.dart';
import '../domain/entidades/producto.dart';
import '../domain/entidades/tienda.dart';
import '../domain/valores/moneda.dart';

/// Raíz de composición: aquí se arman las dependencias de cada capa.

/// Una sola conexión a la base de datos local para toda la app (RN-01).
final baseDatosProvider = Provider<BaseDatos>((ref) {
  final baseDatos = BaseDatos();
  ref.onDispose(baseDatos.close);
  return baseDatos;
});

/// Trabajo de arranque que el splash espera: abrir la base de datos.
final inicializacionProvider = FutureProvider<void>((ref) async {
  await ref.watch(baseDatosProvider).customSelect('SELECT 1').get();
});

/// Versión que se muestra en el splash, leída del paquete instalado.
final versionAppProvider = FutureProvider<String>((ref) async {
  final info = await PackageInfo.fromPlatform();
  return info.version;
});

// ───────────────────────────── Repositorios ─────────────────────────────

final repositorioListasProvider = Provider<RepositorioListas>(
  (ref) => RepositorioListasDrift(ref.watch(baseDatosProvider)),
);

final repositorioAjustesProvider = Provider<RepositorioAjustes>(
  (ref) => RepositorioAjustesDrift(ref.watch(baseDatosProvider)),
);

/// RN-61 y RN-65: listas compartidas como archivo.
final repositorioArchivosProvider = Provider<RepositorioArchivos>((ref) {
  final repo = RepositorioArchivosAndroid();
  ref.onDispose(repo.dispose);
  return repo;
});

final repositorioCatalogoProvider = Provider<RepositorioCatalogo>(
  (ref) => RepositorioCatalogoDrift(ref.watch(baseDatosProvider)),
);

// ───────────────────────────── Casos de uso ─────────────────────────────

final casosListasProvider = Provider<CasosListas>(
  (ref) => CasosListas(ref.watch(repositorioListasProvider)),
);

final casosCatalogoProvider = Provider<CasosCatalogo>(
  (ref) => CasosCatalogo(ref.watch(repositorioCatalogoProvider)),
);

final casosAjustesProvider = Provider<CasosAjustes>(
  (ref) => CasosAjustes(ref.watch(repositorioAjustesProvider)),
);

final casosComparadorProvider = Provider<CasosComparador>(
  (ref) => CasosComparador(
    ref.watch(repositorioCatalogoProvider),
    ref.watch(repositorioAjustesProvider),
  ),
);

// ─────────────────────────────── Estado ───────────────────────────────

/// RN-74: estado Pro persistido y reemitido desde la base local.
final estadoProProvider = StreamProvider<bool>(
  (ref) => ref.watch(repositorioAjustesProvider).observarEsPro(),
);

final esProProvider = Provider<bool>(
  (ref) => ref.watch(estadoProProvider).value ?? false,
);

final servicioFacturacionProvider = Provider<ServicioFacturacion>((ref) {
  final servicio = ServicioFacturacion(ref.watch(repositorioAjustesProvider));
  ref.onDispose(servicio.dispose);
  return servicio;
});

/// RN-74: si se habla con Google Play. Solo en Android; las pruebas lo
/// apagan porque no hay Play.
final facturacionActivaProvider = Provider<bool>(
  (ref) => defaultTargetPlatform == TargetPlatform.android,
);

/// RN-50: moneda de la app.
final monedaProvider = StreamProvider<Moneda>(
  (ref) => ref.watch(repositorioAjustesProvider).observarMoneda(),
);

/// Moneda actual, o la de por defecto mientras carga.
final monedaActualProvider = Provider<Moneda>(
  (ref) => ref.watch(monedaProvider).value ?? Moneda.defecto,
);

/// Todas las listas con sus productos (activas y archivadas).
final listasProvider = StreamProvider<List<ListaConItems>>(
  (ref) => ref.watch(repositorioListasProvider).observarListas(),
);

/// Una lista con sus productos.
final listaProvider = StreamProvider.family<ListaConItems?, int>(
  (ref, id) => ref.watch(repositorioListasProvider).observarLista(id),
);

/// Catálogo completo y tiendas locales (RN-30 a RN-37).
final productosCatalogoProvider = StreamProvider<List<Producto>>(
  (ref) => ref.watch(repositorioCatalogoProvider).observarProductos(),
);

final tiendasProvider = StreamProvider<List<Tienda>>(
  (ref) => ref.watch(repositorioCatalogoProvider).observarTiendas(),
);

final diasPrecioViejoProvider = StreamProvider<int>(
  (ref) => ref.watch(repositorioAjustesProvider).observarDiasPrecioViejo(),
);

final ahorroMinimoProvider = StreamProvider<int>(
  (ref) => ref.watch(repositorioAjustesProvider).observarAhorroMinimoRepartir(),
);

final maxTiendasRepartirProvider = StreamProvider<int>(
  (ref) => ref.watch(repositorioAjustesProvider).observarMaxTiendasRepartir(),
);
