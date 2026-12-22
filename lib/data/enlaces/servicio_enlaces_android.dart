import 'package:flutter/services.dart';

import '../../domain/repositorios/servicio_enlaces.dart';

/// RN-58: pide a `MainActivity` que abra la dirección con un Intent VIEW.
class ServicioEnlacesAndroid implements ServicioEnlaces {
  static const _canal = MethodChannel('hn.quasar504.listadecompras/enlaces');

  @override
  Future<bool> abrir(String direccion) async {
    try {
      return await _canal.invokeMethod<bool>('abrir', {
            'direccion': direccion,
          }) ??
          false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}
