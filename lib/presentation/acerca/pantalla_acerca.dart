import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../app/dependencias.dart';
import '../comun/dialogos.dart';
import '../comun/entrada_animada.dart';
import '../comun/espacio_final.dart';
import '../comun/fondo_app.dart';
import '../comun/tarjeta.dart';
import '../tema/tema_app.dart';
import '../textos/textos_app.dart';

/// RN-58: versión, autor, fuentes con su licencia, contacto y política de
/// privacidad.
class PantallaAcerca extends ConsumerWidget {
  const PantallaAcerca({super.key});

  static const correoContacto = 'etorres504hn@gmail.com';
  static const politicaPrivacidad =
      'https://edrtorres.github.io/ListaDeCompras/politica-de-privacidad.html';
  static const autor = 'Edwin Torres';

  Future<void> _abrir(
    BuildContext context,
    WidgetRef ref,
    String direccion,
  ) async {
    final abierto = await ref.read(servicioEnlacesProvider).abrir(direccion);
    if (!abierto && context.mounted) {
      mostrarAviso(context, context.t.noSePudoAbrir);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final version = ref.watch(versionAppProvider).value;
    final esPro = ref.watch(esProProvider);
    final plan = esPro ? 'Pro' : context.t.gratis;

    final recursos = [
      ('Inter', context.t.licenciaOfl),
      ('Space Grotesk', context.t.licenciaOfl),
      ('Material Icons', context.t.licenciaApache),
    ];

    Widget seccion(String titulo) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
      child: Text(
        titulo.toUpperCase(),
        style: tema.textTheme.labelMedium?.copyWith(
          color: context.coloresApp.textoSuaveSobreFondo,
          letterSpacing: 1.2,
        ),
      ),
    );

    final hijos = <Widget>[
      // Encabezado con el ícono, el nombre y la versión.
      Center(
        child: Column(
          children: [
            // El mismo ícono de la app (bolsa con ✓).
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                boxShadow: context.coloresApp.sombraBotonPrincipal,
              ),
              child: SvgPicture.asset(
                'assets/imagenes/icono_app.svg',
                width: 88,
                height: 88,
                semanticsLabel: context.t.tituloApp,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              context.t.tituloApp,
              style: tema.textTheme.headlineSmall?.copyWith(
                color: context.coloresApp.textoSobreFondo,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              version == null ? plan : context.t.versionYPlan(version, plan),
              style: tema.textTheme.bodyMedium?.copyWith(
                color: context.coloresApp.textoSuaveSobreFondo,
              ),
            ),
          ],
        ),
      ),
      seccion(context.t.equipo),
      Tarjeta(
        padding: EdgeInsets.zero,
        child: ListTile(
          leading: const Icon(Icons.person_outline_rounded),
          title: const Text(autor),
          subtitle: Text(context.t.ideaYDesarrollo),
        ),
      ),
      seccion(context.t.tipografiasYRecursos),
      Tarjeta(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            for (final (i, (nombre, licencia)) in recursos.indexed) ...[
              if (i > 0) const Divider(height: 1),
              ListTile(
                leading: Icon(
                  i < 2 ? Icons.text_fields_rounded : Icons.category_outlined,
                ),
                title: Text(nombre),
                subtitle: Text(licencia),
              ),
            ],
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.description_outlined),
              title: Text(context.t.licencias),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => showLicensePage(
                context: context,
                applicationName: context.t.tituloApp,
                applicationVersion: version,
              ),
            ),
          ],
        ),
      ),
      seccion(context.t.contactoYPrivacidad),
      Tarjeta(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.mail_outline_rounded),
              title: Text(context.t.contactoYSoporte),
              subtitle: const Text(correoContacto),
              trailing: const Icon(Icons.open_in_new_rounded),
              onTap: () => _abrir(context, ref, 'mailto:$correoContacto'),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.privacy_tip_outlined),
              title: Text(context.t.politicaDePrivacidad),
              trailing: const Icon(Icons.open_in_new_rounded),
              onTap: () => _abrir(context, ref, politicaPrivacidad),
            ),
          ],
        ),
      ),
      const SizedBox(height: 20),
      Text(
        context.t.piAcerca(autor),
        textAlign: TextAlign.center,
        style: tema.textTheme.bodySmall?.copyWith(
          color: context.coloresApp.textoSuaveSobreFondo,
        ),
      ),
    ];

    return FondoApp(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(context.t.acercaDe)),
        body: ListView(
          padding: EdgeInsets.fromLTRB(20, 8, 20, espacioFinal(context)),
          children: [
            for (final (i, hijo) in hijos.indexed)
              EntradaAnimada(
                retraso: EntradaAnimada.escalonado(i),
                child: hijo,
              ),
          ],
        ),
      ),
    );
  }
}
