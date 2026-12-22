import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  _registrarLicenciasFuentes();
  // Pantalla completa (Edwin, 2026-12-21): se esconden la barra de estado y
  // los botones de Android. Aparecen un momento al deslizar desde el borde y
  // se vuelven a esconder solos.
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const ProviderScope(child: AppListaDeCompras()));
}

/// Las fuentes Inter y Space Grotesk usan la licencia SIL Open Font License,
/// que pide distribuir su texto junto con la fuente. Quedan en la lista de
/// licencias de la app (la que muestra `showLicensePage`).
void _registrarLicenciasFuentes() {
  LicenseRegistry.addLicense(() async* {
    for (final (familia, archivo) in const [
      ('Inter', 'assets/fuentes/OFL-Inter.txt'),
      ('Space Grotesk', 'assets/fuentes/OFL-SpaceGrotesk.txt'),
    ]) {
      yield LicenseEntryWithLineBreaks([
        familia,
      ], await rootBundle.loadString(archivo));
    }
  });
}
