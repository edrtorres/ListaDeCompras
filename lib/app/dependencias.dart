import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../data/base_datos/base_datos.dart';
import '../data/repositorios/repositorio_ajustes_drift.dart';
import '../data/repositorios/repositorio_listas_drift.dart';
import '../domain/casos_de_uso/casos_listas.dart';
import '../domain/constantes/valores_configurables.dart';
import '../domain/entidades/lista.dart';
import '../domain/repositorios/repositorio_ajustes.dart';
import '../domain/repositorios/repositorio_listas.dart';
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

// ───────────────────────────── Casos de uso ─────────────────────────────

final casosListasProvider = Provider<CasosListas>(
  (ref) => CasosListas(ref.watch(repositorioListasProvider)),
);

// ─────────────────────────────── Estado ───────────────────────────────

/// RN-74: estado Pro. Hasta la Etapa 8 la app es siempre la versión gratis.
final esProProvider = Provider<bool>((ref) => false);

/// RN-50: moneda de la app.
final monedaProvider = StreamProvider<Moneda>(
  (ref) => ref.watch(repositorioAjustesProvider).observarMoneda(),
);

/// Moneda actual, o la de por defecto mientras carga.
final monedaActualProvider = Provider<Moneda>(
  (ref) =>
      ref.watch(monedaProvider).value ?? ValoresConfigurables.monedaDefecto,
);

/// Todas las listas con sus productos (activas y archivadas).
final listasProvider = StreamProvider<List<ListaConItems>>(
  (ref) => ref.watch(repositorioListasProvider).observarListas(),
);

/// Una lista con sus productos.
final listaProvider = StreamProvider.family<ListaConItems?, int>(
  (ref, id) => ref.watch(repositorioListasProvider).observarLista(id),
);
