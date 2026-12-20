import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../presentation/splash/pantalla_splash.dart';
import '../presentation/tema/tema_app.dart';

class AppListaDeCompras extends StatelessWidget {
  const AppListaDeCompras({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lista de compras',
      debugShowCheckedModeBanner: false,
      // Tema claro para toda la app; el splash usa su propio tema oscuro.
      theme: TemaApp.claro,
      themeMode: ThemeMode.light,
      locale: const Locale('es', 'HN'),
      supportedLocales: const [Locale('es', 'HN'), Locale('es')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const PantallaSplash(),
    );
  }
}
