import 'package:flutter/material.dart';

import 'boton_icono.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/dependencias.dart';
import '../../domain/reglas/estado_pro.dart';
import '../textos/textos_app.dart';

/// Etiqueta "PRO" junto a una opción de la versión Pro (RN-70): avisa antes
/// de tocar. Con [invertida] va sobre un fondo lima (por ejemplo, un botón
/// flotante).
class EtiquetaPro extends StatelessWidget {
  const EtiquetaPro({super.key, this.invertida = false});

  final bool invertida;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return Semantics(
      label: context.t.versionPro,
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: invertida ? esquema.onSecondary : esquema.secondary,
            borderRadius: BorderRadius.circular(99),
          ),
          child: Text(
            'PRO',
            style: TextStyle(
              fontSize: 11,
              height: 1.3,
              fontWeight: FontWeight.w800,
              letterSpacing: .6,
              color: invertida ? esquema.secondary : esquema.onSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

/// Texto con la etiqueta "PRO" al lado, para menús y ajustes.
class TextoConPro extends StatelessWidget {
  const TextoConPro(this.texto, {super.key, required this.mostrarPro});

  final String texto;
  final bool mostrarPro;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Flexible(child: Text(texto)),
      if (mostrarPro) ...[const SizedBox(width: 8), const EtiquetaPro()],
    ],
  );
}

/// RN-70: hoja corta al tocar una opción de Pro en la versión gratis, con
/// el siguiente paso: pasarse a Pro (Google Play) o cerrar.
Future<void> mostrarHojaPro(BuildContext context, {required String titulo}) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      // Con texto grande (hasta 200 %) la hoja crece y se desplaza.
      isScrollControlled: true,
      builder: (_) => SafeArea(
        top: false,
        child: SingleChildScrollView(child: _HojaPro(titulo: titulo)),
      ),
    );

class _HojaPro extends ConsumerStatefulWidget {
  const _HojaPro({required this.titulo});

  final String titulo;

  @override
  ConsumerState<_HojaPro> createState() => _HojaProState();
}

class _HojaProState extends ConsumerState<_HojaPro> {
  @override
  void initState() {
    super.initState();
    // RN-74: carga el precio de Pro; no repite si ya se inició.
    if (ref.read(facturacionActivaProvider)) {
      ref.read(servicioFacturacionProvider).iniciar();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final esquema = tema.colorScheme;
    final facturacion = ref.watch(servicioFacturacionProvider);
    final activa = ref.watch(facturacionActivaProvider);
    return StreamBuilder<void>(
      stream: facturacion.cambios,
      builder: (context, _) {
        final precio = facturacion.precio;
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: esquema.secondary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.workspace_premium_rounded,
                    size: 30,
                    color: esquema.onSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                widget.titulo,
                textAlign: TextAlign.center,
                style: tema.textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                EstadoPro.resumenPro,
                textAlign: TextAlign.center,
                style: tema.textTheme.bodyMedium?.copyWith(
                  color: esquema.onSurfaceVariant,
                ),
              ),
              if (facturacion.error != null) ...[
                const SizedBox(height: 8),
                Text(
                  facturacion.error!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: esquema.error),
                ),
              ],
              const SizedBox(height: 20),
              // Solo íconos; el precio va como cifra (Google Play pide que
              // se vea antes de comprar).
              if (precio != null) ...[
                Text(
                  precio,
                  textAlign: TextAlign.center,
                  style: tema.textTheme.headlineMedium,
                ),
                const SizedBox(height: 12),
              ],
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  BotonIcono(
                    icono: Icons.close_rounded,
                    etiqueta: context.t.ahoraNo,
                    estilo: EstiloBoton.secundario,
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 24),
                  BotonIcono(
                    icono: Icons.workspace_premium_rounded,
                    etiqueta: context.t.pasarmeAPro,
                    onPressed: !activa || facturacion.cargando || precio == null
                        ? null
                        : () async {
                            await facturacion.comprar();
                            if (context.mounted) Navigator.pop(context);
                          },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
