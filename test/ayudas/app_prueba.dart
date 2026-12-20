import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:listadecompras/app/app.dart';
import 'package:listadecompras/app/dependencias.dart';
import 'package:listadecompras/data/base_datos/base_datos.dart';
import 'package:listadecompras/domain/entidades/lista_compartida.dart';
import 'package:listadecompras/domain/repositorios/repositorio_archivos.dart';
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
];

/// La app completa, desde el splash.
Widget appDePrueba(BaseDatos bd) => ProviderScope(
  overrides: overridesDePrueba(bd),
  child: const AppListaDeCompras(),
);

/// Una pantalla suelta con el tema claro.
Widget pantallaDePrueba(BaseDatos bd, Widget pantalla) => ProviderScope(
  overrides: overridesDePrueba(bd),
  child: MaterialApp(theme: TemaApp.claro, home: pantalla),
);

/// Cierra la base y desmonta todo, para que no queden streams abiertos.
Future<void> cerrar(WidgetTester tester, BaseDatos bd) async {
  await tester.pumpWidget(const SizedBox());
  await bd.close();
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
