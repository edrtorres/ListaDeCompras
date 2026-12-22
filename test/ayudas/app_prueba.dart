import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:listadecompras/app/app.dart';
import 'package:listadecompras/app/dependencias.dart';
import 'package:listadecompras/data/base_datos/base_datos.dart';
import 'package:listadecompras/domain/entidades/lista_compartida.dart';
import 'package:listadecompras/domain/repositorios/repositorio_archivos.dart';
import 'package:listadecompras/domain/repositorios/servicio_enlaces.dart';
import 'package:listadecompras/domain/textos/textos.dart';
import 'package:listadecompras/domain/valores/idioma.dart';
import 'package:listadecompras/presentation/comun/boton_icono.dart';
import 'package:listadecompras/presentation/guia/capa_guia.dart';
import 'package:listadecompras/presentation/tema/tema_app.dart';

/// Base de datos en memoria para pruebas de pantallas.
BaseDatos baseEnMemoria() => BaseDatos(
  DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
);

List<Override> overridesDePrueba(BaseDatos bd) => [
  baseDatosProvider.overrideWithValue(bd),
  inicializacionProvider.overrideWith((ref) async {}),
  versionAppProvider.overrideWith((ref) async => '1.0.0'),
  facturacionActivaProvider.overrideWithValue(false),
  repositorioArchivosProvider.overrideWithValue(ArchivosDePrueba()),
  servicioEnlacesProvider.overrideWithValue(EnlacesDePrueba()),
  // RN-56: las pruebas corren con el teléfono en español.
  idiomaTelefonoProvider.overrideWithValue(Idioma.espanol),
];

/// RN-56: una pantalla suelta en español, como la app con el teléfono en
/// español.
MaterialApp _appEnEspanol({required Widget home, TransitionBuilder? builder}) {
  Textos.actual = const Textos(Idioma.espanol);
  return MaterialApp(
    theme: TemaApp.claro,
    locale: const Locale('es', 'HN'),
    supportedLocales: const [Locale('es', 'HN'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    builder: builder,
    home: home,
  );
}

/// La app completa, desde el splash.
Widget appDePrueba(BaseDatos bd) => ProviderScope(
  overrides: overridesDePrueba(bd),
  child: const AppListaDeCompras(),
);

/// Una pantalla suelta con el tema claro.
Widget pantallaDePrueba(BaseDatos bd, Widget pantalla) => ProviderScope(
  overrides: overridesDePrueba(bd),
  child: _appEnEspanol(home: pantalla),
);

/// Una pantalla suelta con la guía guiada encima (RN-17).
Widget pantallaConGuia(BaseDatos bd, Widget pantalla) => ProviderScope(
  overrides: overridesDePrueba(bd),
  child: _appEnEspanol(
    builder: (context, hijo) => CapaGuia(child: hijo!),
    home: pantalla,
  ),
);

/// Deja correr tiempo real (la base de datos lo necesita para responder a
/// las lecturas de una sola vez) y luego dibuja.
Future<void> esperarBase(WidgetTester tester, {int veces = 6}) async {
  for (var i = 0; i < veces; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }
}

/// Cierra la base y desmonta todo, para que no queden streams abiertos.
Future<void> cerrar(WidgetTester tester, BaseDatos bd) async {
  await tester.pumpWidget(const SizedBox());
  await bd.close();
}

/// RN-58: sin Android; las direcciones abiertas solo se anotan.
final class EnlacesDePrueba implements ServicioEnlaces {
  static final abiertos = <String>[];

  @override
  Future<bool> abrir(String direccion) async {
    abiertos.add(direccion);
    return true;
  }
}

/// Archivos sin Android: no llega ninguno y compartir solo se anota.
final class ArchivosDePrueba implements RepositorioArchivos {
  final compartidos = <ArchivoGenerado>[];

  @override
  Stream<void> get archivosDisponibles => const Stream.empty();

  @override
  Future<List<int>?> leerPendiente() async => null;

  @override
  Future<List<int>?> elegirArchivo() async => null;

  @override
  Future<void> compartir(ArchivoGenerado archivo) async =>
      compartidos.add(archivo);
}

/// Un botón de la burbuja de la guía (RN-17). No tiene tooltip porque la
/// capa está fuera del Navigator; se busca por su nombre.
Finder botonGuia(String etiqueta) =>
    find.byWidgetPredicate((w) => w is BotonIcono && w.etiqueta == etiqueta);
