import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../app/dependencias.dart';
import '../../domain/comun/resultado.dart';
import '../../domain/constantes/valores_configurables.dart';
import '../../domain/entidades/cuentas_compra.dart';
import '../../domain/entidades/item_lista.dart';
import '../../domain/entidades/lista.dart';
import '../../domain/entidades/tienda.dart';
import '../../domain/reglas/cuentas_compra.dart';
import '../../domain/reglas/orden_lista.dart';
import '../../domain/valores/dinero.dart';
import '../../domain/valores/moneda.dart';
import '../comun/dialogos.dart';
import '../comun/fondo_app.dart';
import '../comun/tarjeta.dart';
import '../tema/fuentes.dart';

enum _Terminar { pasarPendientes, archivarAsi }

/// RN-80 a RN-88: modo compra con presupuesto y precios pagados.
class PantallaCompra extends ConsumerStatefulWidget {
  const PantallaCompra({super.key, required this.listaId});

  final int listaId;

  @override
  ConsumerState<PantallaCompra> createState() => _PantallaCompraState();
}

class _PantallaCompraState extends ConsumerState<PantallaCompra> {
  @override
  void initState() {
    super.initState();
    WakelockPlus.enable();
  }

  @override
  void dispose() {
    WakelockPlus.disable();
    super.dispose();
  }

  Future<void> _editarPresupuesto(
    BuildContext context,
    ListaConItems datos,
  ) async {
    final resultado = await pedirTexto(
      context,
      titulo: 'Presupuesto',
      etiqueta: 'Límite',
      pista: 'Vacío = sin presupuesto',
      inicial: datos.lista.presupuesto?.aTextoDeCampo() ?? '',
      teclado: tecladoMonto,
      aceptar: 'Guardar',
    );
    if (resultado == null || !context.mounted) return;
    final validado = await ref
        .read(casosListasProvider)
        .actualizarPresupuesto(widget.listaId, resultado);
    if (!context.mounted) return;
    if (validado is Fallo<void>) {
      mostrarAviso(context, validado.mensaje);
    }
  }

  Future<String?> _pedirPrecioPagado(
    BuildContext context,
    ItemLista item,
  ) async {
    // RN-82: solo se llena con un precio pagado que el usuario ya escribió.
    // El estimado se muestra como ayuda, pero no se guarda como pagado.
    final moneda = ref.read(monedaActualProvider);
    final estimado = item.costoEstimado;
    return pedirTexto(
      context,
      titulo: 'Precio pagado · ${item.nombre}',
      etiqueta: 'Lo que realmente costó (opcional)',
      ayuda: estimado == null
          ? 'Sin precio de tienda: si lo dejas vacío no suma'
          : 'Vacío = se usa el estimado, ${estimado.formatear(moneda)}',
      inicial: item.precioPagado?.aTextoDeCampo() ?? '',
      teclado: tecladoMonto,
      autofocus: estimado == null,
      aceptar: 'Continuar',
    );
  }

  Future<void> _marcar(
    BuildContext context,
    ListaConItems datos,
    ItemLista item,
  ) async {
    if (item.marcado) {
      await _desmarcar(context, item);
      return;
    }

    final precioTexto = await _pedirPrecioPagado(context, item);
    if (precioTexto == null || !context.mounted) return;

    // RN-81 y RN-82: el costo es el pagado si se escribió; si no, el estimado.
    Dinero? costo = item.costoEstimado;
    if (precioTexto.trim().isNotEmpty) {
      final validado = Dinero.desdeTexto(precioTexto);
      if (validado is Fallo<Dinero>) {
        mostrarAviso(context, validado.mensaje);
        return;
      }
      costo = (validado as Exito<Dinero>).valor;
    }

    // RN-84: avisa antes de pasarse, pero nunca bloquea.
    if (datos.lista.presupuesto != null && costo != null) {
      final cuentas = CuentasCompraReglas.calcular(
        datos.items,
        datos.lista.presupuesto,
      );
      final excedente = CuentasCompraReglas.excedenteAlMarcar(
        cuentas,
        datos.lista.presupuesto,
        costo,
      );
      if (excedente != null) {
        final moneda = ref.read(monedaActualProvider);
        final acepta = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(
              'Con ${item.nombre} te pasas por '
              '${excedente.formatear(moneda)}',
            ),
            content: const Text('Puedes llevarlo igual; la app solo te avisa.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('No llevar'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Agregar igual'),
              ),
            ],
          ),
        );
        if (acepta != true || !context.mounted) return;
      }
    }

    final resultado = await ref
        .read(casosListasProvider)
        .marcarConPrecioPagado(item.id, true, precioTexto);
    if (!context.mounted) return;
    if (resultado is Fallo<void>) {
      mostrarAviso(context, resultado.mensaje);
      return;
    }
    _mostrarDeshacer(context, item);
  }

  Future<void> _desmarcar(BuildContext context, ItemLista item) async {
    await ref
        .read(casosListasProvider)
        .marcarConPrecioPagado(item.id, false, '');
    if (!context.mounted) return;
    _mostrarDeshacer(context, item);
  }

  void _mostrarDeshacer(BuildContext context, ItemLista item) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            item.marcado ? 'Producto quitado' : 'Producto agregado',
          ),
          duration: const Duration(
            seconds: ValoresConfigurables.segundosDeshacer,
          ),
          action: SnackBarAction(
            label: 'Deshacer',
            onPressed: () {
              ref
                  .read(casosListasProvider)
                  .marcar(item.id, marcado: !item.marcado);
            },
          ),
        ),
      );
  }

  /// RN-15 y RN-88: termina la compra, muestra el resumen y ofrece guardar
  /// los precios pagados en el catálogo (nunca sin preguntar).
  Future<void> _terminar(BuildContext context, ListaConItems datos) async {
    final pendientes = datos.items.where((item) => !item.marcado).length;
    final eleccion = await showDialog<_Terminar>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Terminar compra'),
        content: Text(
          pendientes == 0
              ? 'La lista se archiva en "Compras terminadas". '
                    'No se borra nada.'
              : pendientes == 1
              ? 'Queda 1 producto sin marcar.'
              : 'Quedan $pendientes productos sin marcar.',
        ),
        actionsOverflowDirection: VerticalDirection.up,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          if (pendientes > 0)
            TextButton(
              onPressed: () => Navigator.pop(context, _Terminar.archivarAsi),
              child: const Text('Archivar así'),
            ),
          FilledButton(
            autofocus: true,
            onPressed: () => Navigator.pop(
              context,
              pendientes > 0
                  ? _Terminar.pasarPendientes
                  : _Terminar.archivarAsi,
            ),
            child: Text(
              pendientes == 0
                  ? 'Terminar'
                  : pendientes == 1
                  ? 'Pasar el pendiente a una lista nueva'
                  : 'Pasar los $pendientes pendientes a una lista nueva',
            ),
          ),
        ],
      ),
    );
    if (eleccion == null || !context.mounted) return;
    final resultado = await ref
        .read(casosListasProvider)
        .terminarCompra(
          widget.listaId,
          pasarPendientes: eleccion == _Terminar.pasarPendientes,
          esPro: ref.read(esProProvider),
        );
    if (!context.mounted) return;
    switch (resultado) {
      case Exito():
        final cuentas = CuentasCompraReglas.calcular(
          datos.items,
          datos.lista.presupuesto,
        );
        final pagados = datos.items
            .where((item) => item.precioPagado != null)
            .toList();
        // RN-72: solo las tiendas activas reciben precios.
        final tiendas = [
          for (final t in ref.read(tiendasProvider).value ?? const <Tienda>[])
            if (t.activa) t,
        ];
        final tiendaId = await showDialog<int?>(
          context: context,
          builder: (context) => _DialogoResumenCompra(
            gastado: cuentas.enElCarrito,
            presupuesto: datos.lista.presupuesto,
            cantidadPagados: pagados.length,
            tiendas: tiendas,
            moneda: ref.read(monedaActualProvider),
          ),
        );
        if (tiendaId != null) {
          final guardados = await ref
              .read(casosCatalogoProvider)
              .guardarPreciosPagados(pagados, tiendaId);
          if (guardados case Exito(:final valor) when context.mounted) {
            mostrarAviso(
              context,
              valor == 1
                  ? 'Se guardó 1 precio en el catálogo'
                  : 'Se guardaron $valor precios en el catálogo',
            );
          }
        }
        if (!context.mounted) return;
        Navigator.of(context).pop();
      case Fallo(:final mensaje):
        mostrarAviso(context, mensaje);
    }
  }

  @override
  Widget build(BuildContext context) {
    final datosAsync = ref.watch(listaProvider(widget.listaId));
    final moneda = ref.watch(monedaActualProvider);

    return FondoApp(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text(
            'Modo compra',
            style: TextStyle(
              fontFamily: Fuentes.titulos,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        body: datosAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(child: Text(error.toString())),
          data: (datos) {
            if (datos == null) {
              return const Center(child: Text('Esta lista ya no existe'));
            }
            final cuentas = CuentasCompraReglas.calcular(
              datos.items,
              datos.lista.presupuesto,
            );
            final pronostico = CuentasCompraReglas.excedenteSiCompraTodo(
              cuentas,
              datos.lista.presupuesto,
            );
            final cerca = datos.lista.presupuesto == null
                ? false
                : CuentasCompraReglas.cercaDelLimite(
                    cuentas,
                    datos.lista.presupuesto!,
                  );
            // RN-28: mismo orden que la lista (categoría y campo `orden`).
            final grupos = OrdenLista.agrupar(datos.items);
            final pendientes = [for (final g in grupos) ...g.pendientes];
            final marcados = [for (final g in grupos) ...g.marcados];

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
              children: [
                Text(
                  datos.lista.nombre,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                if (datos.lista.presupuesto != null)
                  _ResumenPresupuesto(
                    datos: datos,
                    cuentas: cuentas,
                    moneda: moneda,
                    cerca: cerca,
                    pronostico: pronostico,
                    onEditar: () => _editarPresupuesto(context, datos),
                  ),
                if (datos.lista.presupuesto == null)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton.icon(
                      onPressed: () => _editarPresupuesto(context, datos),
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Agregar presupuesto'),
                    ),
                  ),
                const SizedBox(height: 16),
                Text(
                  'Por agarrar · ${pendientes.length}',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                _ListaItemsCompra(
                  items: pendientes,
                  cuentas: cuentas,
                  moneda: moneda,
                  presupuesto: datos.lista.presupuesto,
                  onTap: (item) => _marcar(context, datos, item),
                ),
                const SizedBox(height: 16),
                Text(
                  'En el carrito · ${marcados.length}',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                _ListaItemsCompra(
                  items: marcados,
                  cuentas: cuentas,
                  moneda: moneda,
                  presupuesto: datos.lista.presupuesto,
                  onTap: (item) => _marcar(context, datos, item),
                ),
              ],
            );
          },
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: FilledButton(
              onPressed: () {
                final datos = datosAsync.value;
                if (datos != null) _terminar(context, datos);
              },
              child: const Text('Terminar compra'),
            ),
          ),
        ),
      ),
    );
  }
}

class _DialogoResumenCompra extends StatefulWidget {
  const _DialogoResumenCompra({
    required this.gastado,
    required this.presupuesto,
    required this.cantidadPagados,
    required this.tiendas,
    required this.moneda,
  });

  final Dinero gastado;
  final Dinero? presupuesto;
  final int cantidadPagados;
  final List<Tienda> tiendas;
  final Moneda moneda;

  @override
  State<_DialogoResumenCompra> createState() => _DialogoResumenCompraState();
}

class _DialogoResumenCompraState extends State<_DialogoResumenCompra> {
  int? _tiendaId;

  @override
  void initState() {
    super.initState();
    if (widget.tiendas.isNotEmpty) _tiendaId = widget.tiendas.first.id;
  }

  @override
  Widget build(BuildContext context) {
    final presupuesto = widget.presupuesto;
    final textoPresupuesto = presupuesto == null
        ? 'Sin presupuesto'
        : 'Presupuesto ${presupuesto.formatear(widget.moneda)}';
    return AlertDialog(
      title: const Text('Compra terminada'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Gastado ${widget.gastado.formatear(widget.moneda)}'),
            Text(textoPresupuesto),
            if (widget.cantidadPagados > 0) ...[
              const SizedBox(height: 16),
              const Text('¿Guardar los precios pagados en el catálogo?'),
              if (widget.tiendas.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text('Primero crea una tienda en el Catálogo.'),
                )
              else
                DropdownButtonFormField<int>(
                  initialValue: _tiendaId,
                  decoration: const InputDecoration(labelText: 'Tienda'),
                  items: [
                    for (final tienda in widget.tiendas)
                      DropdownMenuItem(
                        value: tienda.id,
                        child: Text(tienda.nombre),
                      ),
                  ],
                  onChanged: (valor) => setState(() => _tiendaId = valor),
                ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cerrar'),
        ),
        if (widget.cantidadPagados > 0 && widget.tiendas.isNotEmpty)
          FilledButton(
            onPressed: () => Navigator.pop(context, _tiendaId),
            child: const Text('Guardar precios'),
          ),
      ],
    );
  }
}

class _ResumenPresupuesto extends StatelessWidget {
  const _ResumenPresupuesto({
    required this.datos,
    required this.cuentas,
    required this.moneda,
    required this.cerca,
    required this.pronostico,
    required this.onEditar,
  });

  final ListaConItems datos;
  final CuentasCompra cuentas;
  final Moneda moneda;
  final bool cerca;
  final Dinero? pronostico;
  final VoidCallback onEditar;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final presupuesto = datos.lista.presupuesto!;
    final teQuedan = cuentas.teQuedan!;
    final progreso = presupuesto.centavos == 0
        ? 0.0
        : cuentas.enElCarrito.centavos / presupuesto.centavos;
    final porcentaje = (progreso.clamp(0.0, 1.0) * 100).round();

    return Tarjeta(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Presupuesto ${presupuesto.formatear(moneda)}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              IconButton(
                tooltip: 'Editar presupuesto',
                onPressed: onEditar,
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),
          Text(
            teQuedan.esNegativo ? 'Te pasaste por' : 'Te quedan',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          // RN-86: cerca del límite (o pasado), la cifra y la barra cambian
          // al mismo color de alerta.
          Text(
            teQuedan.formatear(moneda),
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(color: cerca ? esquema.error : esquema.primary),
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: progreso.clamp(0.0, 1.0),
            color: cerca ? esquema.error : esquema.secondary,
          ),
          const SizedBox(height: 8),
          Text(
            'En el carrito ${cuentas.enElCarrito.formatear(moneda)} '
            '· Falta comprar ${cuentas.faltaComprar.formatear(moneda)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          // RN-83: "+ N sin precio" con su aviso.
          if (CuentasCompraReglas.avisoSinPrecio(cuentas) case final aviso?)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                '+ ${cuentas.sinPrecio} sin precio · $aviso',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          if (pronostico case final pasa?)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Si compras todo te pasas por ${pasa.formatear(moneda)}',
                style: TextStyle(color: esquema.error),
              ),
            ),
          Text('$porcentaje %'),
        ],
      ),
    );
  }
}

class _ListaItemsCompra extends StatelessWidget {
  const _ListaItemsCompra({
    required this.items,
    required this.cuentas,
    required this.moneda,
    required this.presupuesto,
    required this.onTap,
  });

  final List<ItemLista> items;
  final CuentasCompra cuentas;
  final Moneda moneda;
  final Dinero? presupuesto;
  final ValueChanged<ItemLista> onTap;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Tarjeta(
        child: Text(
          'No hay productos en este grupo.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      );
    }
    return Tarjeta(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            InkWell(
              onTap: () => onTap(items[i]),
              child: SizedBox(
                height: 64,
                child: Row(
                  children: [
                    SizedBox.square(
                      dimension: ValoresConfigurables.tamanoMinCasilla,
                      child: Checkbox(
                        value: items[i].marcado,
                        onChanged: (_) => onTap(items[i]),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        items[i].nombre,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          decoration: items[i].marcado
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                    ),
                    // RN-85: el pendiente cuesta más de lo que queda.
                    if (!items[i].marcado &&
                        CuentasCompraReglas.yaNoAlcanza(cuentas, items[i].id))
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Text(
                          'Ya no alcanza',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    Text(
                      (items[i].precioPagado ?? items[i].costoEstimado)
                              ?.formatear(moneda) ??
                          'Sin precio',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
