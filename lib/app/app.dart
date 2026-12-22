import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/textos/textos.dart';
import '../domain/valores/apariencia.dart';
import '../domain/valores/idioma.dart';
import '../presentation/guia/capa_guia.dart';
import '../presentation/splash/pantalla_splash.dart';
import '../presentation/tema/tema_app.dart';
import 'dependencias.dart';

class AppListaDeCompras extends ConsumerWidget {
  const AppListaDeCompras({super.key});

  /// RN-56: el `Locale` de cada idioma. El español usa el de Honduras para
  /// las fechas.
  static Locale localeDe(Idioma idioma) => switch (idioma) {
    Idioma.espanol => const Locale('es', 'HN'),
    Idioma.ingles => const Locale('en'),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final idioma = ref.watch(idiomaProvider);
    final apariencia =
        ref.watch(aparienciaProvider).value ?? Apariencia.automatico;
    // RN-56: los mensajes del dominio salen en el mismo idioma.
    Textos.actual = Textos(idioma);
    return MaterialApp(
      onGenerateTitle: (context) =>
          idioma == Idioma.ingles ? 'Shopping List' : 'Lista de compras',
      debugShowCheckedModeBanner: false,
      // RN-57: claro u oscuro; por defecto, el modo del teléfono. El splash
      // usa siempre su propio tema oscuro.
      theme: TemaApp.claro,
      darkTheme: TemaApp.oscuro,
      themeMode: switch (apariencia) {
        Apariencia.automatico => ThemeMode.system,
        Apariencia.claro => ThemeMode.light,
        Apariencia.oscuro => ThemeMode.dark,
      },
      locale: localeDe(idioma),
      supportedLocales: const [Locale('es', 'HN'), Locale('es'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      // RN-17: la guía guiada va encima de todas las pantallas.
      builder: (context, hijo) => CapaGuia(child: hijo ?? const SizedBox()),
      home: const PantallaSplash(),
    );
  }
}
