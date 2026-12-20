import 'dart:async';

import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../domain/constantes/valores_configurables.dart';
import '../../domain/entidades/lista_compartida.dart';
import '../../domain/repositorios/repositorio_archivos.dart';

/// [RepositorioArchivos] con el canal de `MainActivity.kt` y share_plus.
final class RepositorioArchivosAndroid implements RepositorioArchivos {
  RepositorioArchivosAndroid() {
    _canal.setMethodCallHandler((llamada) async {
      if (llamada.method == 'archivoDisponible') _disponibles.add(null);
    });
  }

  static const _canal = MethodChannel('hn.quasar504.listadecompras/archivos');
  static const _argumentos = {'limite': ValoresConfigurables.maxTamanoArchivo};

  final _disponibles = StreamController<void>.broadcast();

  @override
  Stream<void> get archivosDisponibles => _disponibles.stream;

  @override
  Future<List<int>?> leerPendiente() =>
      _canal.invokeMethod<Uint8List>('leerPendiente', _argumentos);

  @override
  Future<List<int>?> elegirArchivo() =>
      _canal.invokeMethod<Uint8List>('elegirArchivo', _argumentos);

  @override
  Future<void> compartir(ArchivoGenerado archivo) => SharePlus.instance.share(
    ShareParams(
      text: archivo.texto,
      files: [
        XFile.fromData(
          Uint8List.fromList(archivo.bytes),
          mimeType: 'application/json',
        ),
      ],
      fileNameOverrides: [archivo.nombreArchivo],
    ),
  );

  void dispose() {
    _canal.setMethodCallHandler(null);
    _disponibles.close();
  }
}
