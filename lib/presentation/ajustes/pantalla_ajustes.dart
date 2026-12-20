import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/dependencias.dart';
import '../../data/facturacion/servicio_facturacion.dart';
import '../../domain/comun/resultado.dart';
import '../../domain/constantes/valores_configurables.dart';
import '../../domain/reglas/estado_pro.dart';
import '../../domain/valores/dinero.dart';
import '../comun/dialogos.dart';
import '../comun/fondo_app.dart';
import '../comun/tarjeta.dart';

/// RN-50 a RN-53: símbolo de moneda y ajustes configurables.
class PantallaAjustes extends ConsumerWidget {
  const PantallaAjustes({super.key});

  Future<void> _editarTexto({
    required BuildContext context,
    required WidgetRef ref,
    required String titulo,
    required String etiqueta,
    required String inicial,
    required Future<Resultado<void>> Function(String) guardar,
    TextInputType teclado = tecladoMonto,
    String? mensaje,
    String aceptar = 'Guardar',
  }) async {
    final texto = await pedirTexto(
      context,
      titulo: titulo,
      etiqueta: etiqueta,
      inicial: inicial,
      teclado: teclado,
      mensaje: mensaje,
      aceptar: aceptar,
    );
    if (texto == null || texto.trim() == inicial || !context.mounted) return;
    final resultado = await guardar(texto);
    if (!context.mounted) return;
    switch (resultado) {
      case Exito():
        mostrarAviso(context, 'Ajuste guardado');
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

    return FondoApp(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 120),
            children: [
              Text(
                'Ajustes',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 20),
              Text('Moneda', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              // RN-50 y RN-52: el símbolo se escribe; el aviso de que no se
              // convierte nada va en el mismo diálogo, que pide confirmar.
              Tarjeta(
                padding: EdgeInsets.zero,
                child: ListTile(
                  title: const Text('Símbolo de moneda'),
                  subtitle: Text(actual.simbolo),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: () => _editarTexto(
                    context: context,
                    ref: ref,
                    titulo: 'Cambiar moneda',
                    etiqueta: 'Símbolo (por ejemplo L, \$, Q)',
                    inicial: actual.simbolo,
                    teclado: TextInputType.text,
                    mensaje:
                        'Los precios guardados no se convierten; '
                        'solo cambia el símbolo.',
                    aceptar: 'Cambiar',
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
                      'Así se verán tus precios',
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
                'Preferencias',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Tarjeta(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      title: const Text('Precio viejo después de'),
                      subtitle: Text('$dias días'),
                      trailing: const Icon(Icons.edit_outlined),
                      onTap: () => _editarTexto(
                        context: context,
                        ref: ref,
                        titulo: 'Días para precio viejo',
                        etiqueta: 'Días',
                        inicial: '$dias',
                        guardar: (texto) => ref
                            .read(casosAjustesProvider)
                            .cambiarDiasPrecioViejo(texto),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      title: const Text('Ahorro mínimo para repartir'),
                      subtitle: Text(ahorro.formatear(actual)),
                      trailing: const Icon(Icons.edit_outlined),
                      onTap: () => _editarTexto(
                        context: context,
                        ref: ref,
                        titulo: 'Ahorro mínimo',
                        etiqueta: 'Monto',
                        inicial: ahorro.aTextoDeCampo(),
                        guardar: (texto) => ref
                            .read(casosAjustesProvider)
                            .cambiarAhorroMinimo(texto),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      title: const Text('Máximo de tiendas al repartir'),
                      subtitle: Text('$maxTiendas tiendas'),
                      trailing: const Icon(Icons.edit_outlined),
                      onTap: () => _editarTexto(
                        context: context,
                        ref: ref,
                        titulo: 'Máximo de tiendas',
                        etiqueta: 'Cantidad',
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
                        'Cambiar la moneda solo cambia el símbolo. '
                        'Los precios guardados no se convierten.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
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

    return ListenableBuilder(
      listenable: facturacion,
      builder: (context, _) => _contenido(context, esPro, facturacion, activa),
    );
  }

  Widget _contenido(
    BuildContext context,
    bool esPro,
    ServicioFacturacion facturacion,
    bool activa,
  ) {
    return Tarjeta(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            esPro ? 'Versión Pro activa' : 'Versión gratis',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            esPro
                ? 'Listas y tiendas ilimitadas. Reparto e historial disponibles.'
                : EstadoPro.resumenGratis,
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
          if (!esPro)
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed:
                    !activa ||
                        facturacion.cargando ||
                        facturacion.producto == null
                    ? null
                    : facturacion.comprar,
                child: Text(
                  facturacion.producto == null
                      ? 'Comprar Pro'
                      : 'Comprar Pro · '
                            '${facturacion.producto!.price}',
                ),
              ),
            ),
          TextButton(
            onPressed: !activa || facturacion.cargando
                ? null
                : facturacion.restaurar,
            child: const Text('Restaurar compras'),
          ),
        ],
      ),
    );
  }
}
