import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../comun/espacio_final.dart';
import '../tema/tema_app.dart';
import '../../app/dependencias.dart';
import '../../domain/comun/resultado.dart';
import '../../domain/constantes/valores_configurables.dart';
import '../../domain/reglas/estado_pro.dart';
import '../../domain/repositorios/servicio_compra_pro.dart';
import '../../domain/valores/apariencia.dart';
import '../../domain/valores/dinero.dart';
import '../../domain/valores/idioma.dart';
import '../comun/boton_icono.dart';
import '../comun/dialogos.dart';
import '../comun/fondo_app.dart';
import '../comun/pro.dart';
import '../comun/tarjeta.dart';
import '../acerca/pantalla_acerca.dart';
import '../textos/textos_app.dart';

/// RN-50 a RN-53: símbolo de moneda y ajustes configurables.
class PantallaAjustes extends ConsumerWidget {
  const PantallaAjustes({super.key});

  /// RN-56: Español o English; cada idioma se muestra con su propio nombre.
  Future<void> _elegirIdioma(BuildContext context, WidgetRef ref) async {
    final elegido = await elegirOpcion<Idioma>(
      context,
      titulo: context.t.idioma,
      opciones: [for (final idioma in Idioma.values) (idioma, idioma.nombre)],
    );
    if (elegido == null) return;
    await ref.read(casosAjustesProvider).cambiarIdioma(elegido);
  }

  static String _nombreApariencia(BuildContext context, Apariencia a) =>
      switch (a) {
        Apariencia.automatico => context.t.automatico,
        Apariencia.claro => context.t.modoClaro,
        Apariencia.oscuro => context.t.modoOscuro,
      };

  /// RN-57: Automático (el del teléfono), Claro u Oscuro.
  Future<void> _elegirApariencia(BuildContext context, WidgetRef ref) async {
    final elegida = await elegirOpcion<Apariencia>(
      context,
      titulo: context.t.apariencia,
      opciones: [
        for (final a in Apariencia.values) (a, _nombreApariencia(context, a)),
      ],
    );
    if (elegida == null) return;
    await ref.read(casosAjustesProvider).cambiarApariencia(elegida);
  }

  Future<void> _editarTexto({
    required BuildContext context,
    required WidgetRef ref,
    required String titulo,
    required String etiqueta,
    required String inicial,
    required Future<Resultado<void>> Function(String) guardar,
    TextInputType teclado = tecladoMonto,
    String? mensaje,
    String? aceptar,
  }) async {
    final texto = await pedirTexto(
      context,
      titulo: titulo,
      etiqueta: etiqueta,
      inicial: inicial,
      teclado: teclado,
      mensaje: mensaje,
      aceptar: aceptar ?? context.t.guardar,
    );
    if (texto == null || texto.trim() == inicial || !context.mounted) return;
    final resultado = await guardar(texto);
    if (!context.mounted) return;
    switch (resultado) {
      case Exito():
        mostrarAviso(context, context.t.ajusteGuardado);
      case Fallo(:final mensaje):
        mostrarAviso(context, mensaje);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actual = ref.watch(monedaActualProvider);
    // Mientras cargan, los valores iniciales de RN-05.
    final dias =
        ref.watch(diasPrecioViejoProvider).value ??
        ValoresConfigurables.diasPrecioViejo;
    final ahorro = Dinero(
      ref.watch(ahorroMinimoProvider).value ??
          ValoresConfigurables.ahorroMinimoRepartir,
    );
    final maxTiendas =
        ref.watch(maxTiendasRepartirProvider).value ??
        ValoresConfigurables.maxTiendasRepartir;
    final reparto = EstadoPro.repartoDisponible(
      esPro: ref.watch(esProProvider),
    );

    return FondoApp(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: ListView(
            padding: EdgeInsets.fromLTRB(20, 24, 20, espacioFinal(context)),
            children: [
              Text(
                context.t.ajustes,
                style: Theme.of(context).textTheme.headlineMedium
                    ?.copyWith(color: context.coloresApp.textoSobreFondo),
              ),
              const SizedBox(height: 20),
              // RN-56: el idioma elegido aquí manda sobre el del teléfono.
              Tarjeta(
                padding: EdgeInsets.zero,
                child: ListTile(
                  leading: const Icon(Icons.translate_rounded),
                  title: Text(context.t.idioma),
                  subtitle: Text(ref.watch(idiomaProvider).nombre),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: () => _elegirIdioma(context, ref),
                ),
              ),
              const SizedBox(height: 12),
              // RN-57: por defecto sigue el modo del teléfono.
              Tarjeta(
                padding: EdgeInsets.zero,
                child: ListTile(
                  leading: const Icon(Icons.brightness_6_outlined),
                  title: Text(context.t.apariencia),
                  subtitle: Text(
                    _nombreApariencia(
                      context,
                      ref.watch(aparienciaProvider).value ??
                          Apariencia.automatico,
                    ),
                  ),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: () => _elegirApariencia(context, ref),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                context.t.moneda,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(color: context.coloresApp.textoSuaveSobreFondo),
              ),
              const SizedBox(height: 8),
              // RN-50 y RN-52: el símbolo se escribe; el aviso de que no se
              // convierte nada va en el mismo diálogo, que pide confirmar.
              Tarjeta(
                padding: EdgeInsets.zero,
                child: ListTile(
                  title: Text(context.t.simboloMoneda),
                  subtitle: Text(actual.simbolo),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: () => _editarTexto(
                    context: context,
                    ref: ref,
                    titulo: context.t.cambiarMoneda,
                    etiqueta: context.t.simboloEjemplo,
                    inicial: actual.simbolo,
                    teclado: TextInputType.text,
                    mensaje: context.t.preciosNoSeConvierten,
                    aceptar: context.t.cambiar,
                    guardar: (texto) =>
                        ref.read(casosAjustesProvider).cambiarMoneda(texto),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Tarjeta(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.t.asiSeVeran,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      const Dinero(125000).formatear(actual),
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const _TarjetaPro(),
              const SizedBox(height: 16),
              Text(
                context.t.preferencias,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(color: context.coloresApp.textoSuaveSobreFondo),
              ),
              const SizedBox(height: 8),
              Tarjeta(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      title: Text(context.t.precioViejoDespues),
                      subtitle: Text(context.t.dias(dias)),
                      trailing: const Icon(Icons.edit_outlined),
                      onTap: () => _editarTexto(
                        context: context,
                        ref: ref,
                        titulo: context.t.diasParaPrecioViejo,
                        etiqueta: context.t.diasEtiqueta,
                        inicial: '$dias',
                        guardar: (texto) => ref
                            .read(casosAjustesProvider)
                            .cambiarDiasPrecioViejo(texto),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      title: TextoConPro(
                        context.t.ahorroMinimoRepartir,
                        mostrarPro: !reparto,
                      ),
                      subtitle: Text(ahorro.formatear(actual)),
                      trailing: Icon(
                        reparto ? Icons.edit_outlined : Icons.lock_outline,
                      ),
                      // RN-73: los ajustes del reparto son de Pro.
                      onTap: () => !reparto
                          ? mostrarHojaPro(
                              context,
                              titulo: EstadoPro.tituloReparto,
                            )
                          : _editarTexto(
                              context: context,
                              ref: ref,
                              titulo: context.t.ahorroMinimo,
                              etiqueta: context.t.monto,
                              inicial: ahorro.aTextoDeCampo(),
                              guardar: (texto) => ref
                                  .read(casosAjustesProvider)
                                  .cambiarAhorroMinimo(texto),
                            ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      title: TextoConPro(
                        context.t.maximoTiendasRepartir,
                        mostrarPro: !reparto,
                      ),
                      subtitle: Text(context.t.nTiendas(maxTiendas)),
                      trailing: Icon(
                        reparto ? Icons.edit_outlined : Icons.lock_outline,
                      ),
                      onTap: () => !reparto
                          ? mostrarHojaPro(
                              context,
                              titulo: EstadoPro.tituloReparto,
                            )
                          : _editarTexto(
                              context: context,
                              ref: ref,
                              titulo: context.t.maximoTiendas,
                              etiqueta: context.t.cantidad,
                              inicial: '$maxTiendas',
                              guardar: (texto) => ref
                                  .read(casosAjustesProvider)
                                  .cambiarMaxTiendas(texto),
                            ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Tarjeta(
                child: Row(
                  children: [
                    const Icon(Icons.info_outline),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        context.t.monedaSoloSimbolo,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // RN-58: versión, créditos, contacto y política de privacidad.
              Tarjeta(
                padding: EdgeInsets.zero,
                child: ListTile(
                  leading: const Icon(Icons.info_outline_rounded),
                  title: Text(context.t.acercaDe),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const PantallaAcerca(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TarjetaPro extends ConsumerStatefulWidget {
  const _TarjetaPro();

  @override
  ConsumerState<_TarjetaPro> createState() => _TarjetaProState();
}

class _TarjetaProState extends ConsumerState<_TarjetaPro> {
  @override
  void initState() {
    super.initState();
    // RN-74: normalmente ya se inició al abrir la app; iniciar() no repite.
    if (ref.read(facturacionActivaProvider)) {
      ref.read(servicioFacturacionProvider).iniciar();
    }
  }

  @override
  Widget build(BuildContext context) {
    final esPro = ref.watch(esProProvider);
    final facturacion = ref.watch(servicioFacturacionProvider);
    final activa = ref.watch(facturacionActivaProvider);

    return StreamBuilder<void>(
      stream: facturacion.cambios,
      builder: (context, _) => _contenido(context, esPro, facturacion, activa),
    );
  }

  Widget _contenido(
    BuildContext context,
    bool esPro,
    ServicioCompraPro facturacion,
    bool activa,
  ) {
    return Tarjeta(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            esPro ? context.t.versionProActiva : context.t.versionGratis,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            esPro ? EstadoPro.resumenPro : EstadoPro.resumenGratis,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          if (facturacion.error != null) ...[
            const SizedBox(height: 8),
            Text(
              facturacion.error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 12),
          // Solo íconos; el precio se muestra como cifra (Google Play pide
          // que se vea antes de comprar).
          Row(
            children: [
              if (!esPro && facturacion.precio != null)
                Expanded(
                  child: Text(
                    facturacion.precio!,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                )
              else
                const Spacer(),
              BotonIcono(
                icono: Icons.restore_rounded,
                etiqueta: context.t.restaurarCompras,
                estilo: EstiloBoton.secundario,
                onPressed: !activa || facturacion.cargando
                    ? null
                    : facturacion.restaurar,
              ),
              if (!esPro) ...[
                const SizedBox(width: 16),
                BotonIcono(
                  icono: Icons.shopping_cart_checkout_rounded,
                  etiqueta: context.t.comprarPro,
                  onPressed:
                      !activa ||
                          facturacion.cargando ||
                          facturacion.precio == null
                      ? null
                      : facturacion.comprar,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
