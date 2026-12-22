import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show WidgetsBinding;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../data/archivos/repositorio_archivos_android.dart';
import '../data/base_datos/base_datos.dart';
import '../data/enlaces/servicio_enlaces_android.dart';
import '../data/repositorios/repositorio_ajustes_drift.dart';
import '../data/repositorios/repositorio_catalogo_drift.dart';
import '../data/repositorios/repositorio_listas_drift.dart';
import '../data/facturacion/servicio_facturacion.dart';
import '../domain/casos_de_uso/casos_catalogo.dart';
import '../domain/casos_de_uso/casos_comparador.dart';
import '../domain/casos_de_uso/casos_ajustes.dart';
import '../domain/casos_de_uso/casos_listas.dart';
import '../domain/entidades/lista.dart';
import '../domain/entidades/panel.dart';
import '../domain/reglas/panel.dart';
import '../domain/repositorios/repositorio_ajustes.dart';
import '../domain/repositorios/repositorio_archivos.dart';
import '../domain/repositorios/repositorio_catalogo.dart';
import '../domain/repositorios/repositorio_listas.dart';
import '../domain/repositorios/servicio_compra_pro.dart';
import '../domain/repositorios/servicio_enlaces.dart';
import '../domain/entidades/producto.dart';
import '../domain/entidades/tienda.dart';
import '../domain/valores/apariencia.dart';
import '../domain/valores/idioma.dart';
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

/// RN-58: política de privacidad y correo de contacto.
final servicioEnlacesProvider = Provider<ServicioEnlaces>(
  (ref) => ServicioEnlacesAndroid(),
);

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

/// RN-74: la compra Pro. Las pantallas solo ven la interfaz del dominio.
final servicioFacturacionProvider = Provider<ServicioCompraPro>((ref) {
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

/// RN-57: apariencia elegida en Ajustes (automática: la del teléfono).
final aparienciaProvider = StreamProvider<Apariencia>(
  (ref) => ref.watch(repositorioAjustesProvider).observarApariencia(),
);

/// RN-56: idioma elegido en Ajustes (null: el del teléfono).
final idiomaElegidoProvider = StreamProvider<Idioma?>(
  (ref) => ref.watch(repositorioAjustesProvider).observarIdioma(),
);

/// RN-56: idioma del teléfono. Las pruebas lo fijan en español.
final idiomaTelefonoProvider = Provider<Idioma>(
  (ref) => Idioma.delTelefono(
    WidgetsBinding.instance.platformDispatcher.locale.languageCode,
  ),
);

/// RN-56: idioma de la app: el elegido o, si no hay, el del teléfono.
final idiomaProvider = Provider<Idioma>(
  (ref) =>
      ref.watch(idiomaElegidoProvider).value ??
      ref.watch(idiomaTelefonoProvider),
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

/// RN-17: datos de la guía "Primeros pasos".
final cantidadPreciosProvider = StreamProvider<int>(
  (ref) => ref.watch(repositorioCatalogoProvider).observarCantidadPrecios(),
);

final primerosPasosTerminadosProvider = StreamProvider<bool>(
  (ref) =>
      ref.watch(repositorioAjustesProvider).observarPrimerosPasosTerminados(),
);

final diasPrecioViejoProvider = StreamProvider<int>(
  (ref) => ref.watch(repositorioAjustesProvider).observarDiasPrecioViejo(),
);

final ahorroMinimoProvider = StreamProvider<int>(
  (ref) => ref.watch(repositorioAjustesProvider).observarAhorroMinimoRepartir(),
);

/// La hora actual. Las pruebas la fijan.
final relojProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// RN-94 y RN-95: precios vigentes y anteriores para la pestaña Resumen.
final preciosPanelProvider = StreamProvider<PreciosPanel>(
  (ref) => ref.watch(repositorioCatalogoProvider).observarPreciosPanel(),
);

/// RN-90 a RN-96: las métricas de la pestaña Resumen (null mientras cargan).
final panelProvider = Provider<DatosPanel?>((ref) {
  final listas = ref.watch(listasProvider).value;
  if (listas == null) return null;
  return PanelReglas.calcular(
    listas: listas,
    precios: ref.watch(preciosPanelProvider).value ?? PreciosPanel.vacio,
    hoy: ref.watch(relojProvider)(),
  );
});

final maxTiendasRepartirProvider = StreamProvider<int>(
  (ref) => ref.watch(repositorioAjustesProvider).observarMaxTiendasRepartir(),
);
