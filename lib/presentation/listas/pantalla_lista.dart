import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/dependencias.dart';
import '../../domain/comun/resultado.dart';
import '../../domain/constantes/valores_configurables.dart';
import '../../domain/entidades/item_lista.dart';
import '../../domain/entidades/lista.dart';
import '../../domain/reglas/orden_lista.dart';
import '../../domain/reglas/resumen_lista.dart';
import '../../domain/reglas/archivo_lista.dart';
import '../../domain/valores/moneda.dart';
import '../../domain/valores/nombre.dart';
import '../comun/barra_progreso.dart';
import '../comun/boton_principal.dart';
import '../comun/dialogos.dart';
import '../comun/entrada_animada.dart';
import '../comun/estado_vacio.dart';
import '../comun/fondo_app.dart';
import '../comun/tarjeta.dart';
import '../comparar/pantalla_comparar.dart';
import '../compra/pantalla_compra.dart';
import '../tema/fuentes.dart';
import '../tema/tema_app.dart';
import 'fila_producto.dart';
import 'pantalla_producto.dart';

/// Una lista abierta: progreso, total estimado y productos por categoría
/// (RN-13, RN-14, RN-26, RN-28). Una lista archivada se muestra solo para leer.
class PantallaLista extends ConsumerWidget {
  const PantallaLista({super.key, required this.listaId});

  final int listaId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final datos = ref.watch(listaProvider(listaId));
    final moneda = ref.watch(monedaActualProvider);
    final lista = datos.value;

    return FondoApp(
      child: Scaffold(
        extendBody: true,
        body: SafeArea(
          bottom: false,
          child: switch (datos) {
            AsyncData(value: null) => const EstadoVacio(
              icono: Icons.delete_outline_rounded,
              titulo: 'Esta lista ya no existe',
              mensaje: 'Vuelve a "Mis listas".',
            ),
            AsyncData(value: final ListaConItems l) => _Contenido(
              lista: l,
              moneda: moneda,
            ),
            _ => const Center(child: CircularProgressIndicator()),
          },
        ),
        bottomNavigationBar: lista == null || lista.lista.archivada
            ? null
            : _BarraAgregar(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => PantallaProducto(listaId: listaId),
                  ),
                ),
              ),
      ),
    );
  }
}

enum _Accion { renombrar, compartir, terminar, eliminar }

enum _Terminar { pasarPendientes, archivarAsi }

class _Contenido extends ConsumerWidget {
  const _Contenido({required this.lista, required this.moneda});

  final ListaConItems lista;
  final Moneda moneda;

  int get _id => lista.lista.id;
  bool get _archivada => lista.lista.archivada;

  Future<void> _renombrar(BuildContext context, WidgetRef ref) async {
    final nombre = await pedirTexto(
      context,
      titulo: 'Cambiar nombre',
      etiqueta: 'Nombre de la lista',
      aceptar: 'Guardar',
      inicial: lista.lista.nombre,
      largoMaximo: ValoresConfigurables.largoNombreLista,
      validar: (texto) => switch (Nombre.validarLista(texto)) {
        Fallo(:final mensaje) => mensaje,
        Exito() => null,
      },
    );
    if (nombre == null) return;
    final r = await ref.read(casosListasProvider).renombrarLista(_id, nombre);
    if (r case Fallo(:final mensaje) when context.mounted) {
      mostrarAviso(context, mensaje);
    }
  }

  /// RN-15: "Terminar compra". Con pendientes, pregunta si pasarlos a una
  /// lista nueva (opción por defecto) o archivar así.
  Future<void> _terminar(BuildContext context, WidgetRef ref) async {
    final pendientes = lista.items.where((i) => !i.marcado).length;
    final _Terminar? eleccion;
    if (pendientes == 0) {
      final ok = await confirmar(
        context,
        titulo: 'Terminar compra',
        mensaje:
            'La lista se archiva en "Compras terminadas". '
            'No se borra nada.',
        aceptar: 'Terminar',
      );
      eleccion = ok ? _Terminar.archivarAsi : null;
    } else {
      eleccion = await showDialog<_Terminar>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Terminar compra'),
          content: Text(
            pendientes == 1
                ? 'Queda 1 producto sin marcar.'
                : 'Quedan $pendientes productos sin marcar.',
          ),
          actionsOverflowDirection: VerticalDirection.up,
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, _Terminar.archivarAsi),
              child: const Text('Archivar así'),
            ),
            FilledButton(
              autofocus: true,
              onPressed: () =>
                  Navigator.pop(context, _Terminar.pasarPendientes),
              child: Text(
                pendientes == 1
                    ? 'Pasar el pendiente a una lista nueva'
                    : 'Pasar los $pendientes pendientes a una lista nueva',
              ),
            ),
          ],
        ),
      );
    }
    if (eleccion == null) return;

    final r = await ref
        .read(casosListasProvider)
        .terminarCompra(
          _id,
          pasarPendientes: eleccion == _Terminar.pasarPendientes,
          esPro: ref.read(esProProvider),
        );
    if (!context.mounted) return;
    switch (r) {
      case Exito(valor: final int nueva):
        mostrarAviso(context, 'Compra terminada. Los pendientes están aquí');
        await Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => PantallaLista(listaId: nueva),
          ),
        );
      case Exito():
        mostrarAviso(context, 'Compra terminada');
        Navigator.of(context).pop();
      case Fallo(:final mensaje):
        mostrarAviso(context, mensaje);
    }
  }

  /// RN-60 a RN-63: comparte la lista como archivo. Si tiene más productos
  /// de los que caben, avisa y ofrece compartir solo los pendientes; nunca
  /// la recorta sin avisar.
  Future<void> _compartir(BuildContext context, WidgetRef ref) async {
    var soloPendientes = false;
    switch (ArchivoLista.revisar(lista)) {
      case NoSePuedeCompartir(:final mensaje):
        mostrarAviso(context, mensaje);
        return;
      case CompartirSoloPendientes(:final aviso, :final pendientes):
        final ok = await confirmar(
          context,
          titulo: 'Compartir lista',
          mensaje: aviso,
          aceptar: pendientes == 1
              ? 'Compartir el pendiente'
              : 'Compartir los $pendientes pendientes',
        );
        if (!ok || !context.mounted) return;
        soloPendientes = true;
      case CompartirTodo():
    }

    // RN-61: el archivo se envía con el menú Compartir de Android.
    switch (ArchivoLista.codificar(lista, soloPendientes: soloPendientes)) {
      case Fallo(:final mensaje):
        if (context.mounted) mostrarAviso(context, mensaje);
      case Exito(:final valor):
        try {
          await ref.read(repositorioArchivosProvider).compartir(valor);
        } catch (_) {
          if (context.mounted) {
            mostrarAviso(context, 'No se pudo abrir el menú Compartir');
          }
        }
    }
  }

  /// RN-15: borrar pide confirmación y no se puede deshacer.
  Future<void> _eliminar(BuildContext context, WidgetRef ref) async {
    final ok = await confirmar(
      context,
      titulo: 'Eliminar lista',
      mensaje:
          'Se borra «${lista.lista.nombre}» con sus productos. '
          'No se puede deshacer.',
      aceptar: 'Eliminar',
      peligro: true,
    );
    if (!ok || !context.mounted) return;
    Navigator.of(context).pop();
    await ref.read(casosListasProvider).borrarLista(_id);
  }

  void _editar(BuildContext context, ItemLista item) => Navigator.of(context)
      .push(
        MaterialPageRoute<void>(
          builder: (_) => PantallaProducto(listaId: _id, item: item),
        ),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final resumen = ResumenLista.de(lista.items);
    final grupos = OrdenLista.agrupar(lista.items);
    final casos = ref.read(casosListasProvider);
    final terminada = lista.lista.archivadaEn;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: EntradaAnimada(
            tipo: TipoEntrada.bajar,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
              child: Row(
                children: [
                  const BackButton(),
                  const Spacer(),
                  PopupMenuButton<_Accion>(
                    tooltip: 'Más opciones',
                    icon: const Icon(Icons.more_vert_rounded),
                    onSelected: (accion) => switch (accion) {
                      _Accion.renombrar => _renombrar(context, ref),
                      _Accion.compartir => _compartir(context, ref),
                      _Accion.terminar => _terminar(context, ref),
                      _Accion.eliminar => _eliminar(context, ref),
                    },
                    itemBuilder: (_) => [
                      if (!_archivada) ...const [
                        PopupMenuItem(
                          value: _Accion.renombrar,
                          child: Text('Cambiar nombre'),
                        ),
                        PopupMenuItem(
                          value: _Accion.compartir,
                          child: Text('Compartir lista'),
                        ),
                        PopupMenuItem(
                          value: _Accion.terminar,
                          child: Text('Terminar compra'),
                        ),
                      ],
                      PopupMenuItem(
                        value: _Accion.eliminar,
                        child: Text(
                          'Eliminar lista',
                          style: TextStyle(color: tema.colorScheme.error),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    lista.lista.nombre,
                    style: const TextStyle(
                      fontFamily: Fuentes.titulos,
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (_archivada && terminada != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      'Compra terminada el '
                      '${MaterialLocalizations.of(context).formatShortDate(terminada)}',
                      style: TextStyle(
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                const SizedBox(height: 14),
                EntradaAnimada(
                  tipo: TipoEntrada.acercar,
                  retraso: const Duration(milliseconds: 100),
                  child: _TarjetaResumen(resumen: resumen, moneda: moneda),
                ),
                if (!_archivada && !resumen.vacia) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => PantallaCompra(listaId: _id),
                        ),
                      ),
                      icon: const Icon(Icons.shopping_cart_outlined),
                      label: const Text('Modo compra'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => PantallaComparar(lista: lista),
                        ),
                      ),
                      icon: const Icon(Icons.compare_arrows_rounded),
                      label: const Text('Ver dónde sale más barato'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (resumen.vacia)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            sliver: SliverToBoxAdapter(
              child: EntradaAnimada(
                retraso: EntradaAnimada.escalonado(0),
                child: const EstadoVacio(
                  icono: Icons.add_shopping_cart_rounded,
                  titulo: 'La lista está vacía',
                  mensaje: 'Agrega el primer producto con el botón de abajo.',
                ),
              ),
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
          sliver: SliverList.list(
            children: [
              for (final (i, grupo) in grupos.indexed)
                EntradaAnimada(
                  key: ValueKey(grupo.categoria),
                  retraso: EntradaAnimada.escalonado(i),
                  child: _Grupo(
                    grupo: grupo,
                    moneda: moneda,
                    soloLectura: _archivada,
                    onMarcar: (item, valor) =>
                        casos.marcar(item.id, marcado: valor),
                    onEditar: (item) => _editar(context, item),
                    onReordenar: (desde, hasta) =>
                        casos.reordenar(grupo.pendientes, desde, hasta),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Progreso y total estimado (RN-13, RN-14).
class _TarjetaResumen extends StatelessWidget {
  const _TarjetaResumen({required this.resumen, required this.moneda});

  final ResumenLista resumen;
  final Moneda moneda;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final etiqueta = TextStyle(fontSize: 14, color: esquema.onSurfaceVariant);
    const cifra = TextStyle(
      fontFamily: Fuentes.titulos,
      fontSize: 24,
      fontWeight: FontWeight.w700,
    );
    final total = resumen.totalEstimado.formatear(moneda);
    final nota = resumen.notaSinPrecio;
    final enCarrito =
        '${resumen.marcados} de ${resumen.totalProductos} en el carrito';

    return Semantics(
      container: true,
      label:
          '$enCarrito, ${resumen.porcentaje} %. Total estimado $total'
          '${nota == null ? '' : ', $nota'}',
      excludeSemantics: true,
      child: Tarjeta(
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(enCarrito, style: etiqueta),
                Text('Total estimado', style: etiqueta),
              ],
            ),
            const SizedBox(height: 2),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text('${resumen.porcentaje}%', style: cifra),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      total,
                      style: cifra.copyWith(color: esquema.primary),
                    ),
                  ),
                ),
              ],
            ),
            if (nota != null)
              Align(
                alignment: Alignment.centerRight,
                child: Text(nota, style: etiqueta.copyWith(fontSize: 13)),
              ),
            const SizedBox(height: 10),
            BarraProgreso(valor: resumen.progreso),
          ],
        ),
      ),
    );
  }
}

/// Productos de una categoría: pendientes (se pueden arrastrar) y marcados.
class _Grupo extends StatelessWidget {
  const _Grupo({
    required this.grupo,
    required this.moneda,
    required this.soloLectura,
    required this.onMarcar,
    required this.onEditar,
    required this.onReordenar,
  });

  final GrupoCategoria grupo;
  final Moneda moneda;
  final bool soloLectura;
  final void Function(ItemLista, bool) onMarcar;
  final void Function(ItemLista) onEditar;
  final void Function(int desde, int hasta) onReordenar;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final divisor = Divider(height: 1, color: esquema.outlineVariant);

    FilaProducto fila(ItemLista item) => FilaProducto(
      item: item,
      moneda: moneda,
      onMarcar: soloLectura ? null : (v) => onMarcar(item, v),
      onTap: soloLectura ? null : () => onEditar(item),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 18, 0, 8),
          child: Semantics(
            container: true,
            header: true,
            child: Text(
              grupo.categoria.etiqueta.toUpperCase(),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                letterSpacing: .5,
                color: esquema.onSurfaceVariant,
              ),
            ),
          ),
        ),
        Tarjeta(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Column(
            children: [
              // RN-28: arrastrar (tocar y mantener) cambia el orden.
              ReorderableListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                buildDefaultDragHandles: false,
                itemCount: grupo.pendientes.length,
                proxyDecorator: (hijo, _, animacion) => Material(
                  color: esquema.surfaceContainerLowest,
                  elevation: 6 * animacion.value,
                  borderRadius: BorderRadius.circular(12),
                  child: hijo,
                ),
                onReorderItem: onReordenar,
                itemBuilder: (context, i) {
                  final item = grupo.pendientes[i];
                  final contenido = Column(
                    key: ValueKey(item.id),
                    children: [if (i > 0) divisor, fila(item)],
                  );
                  return soloLectura
                      ? contenido
                      : ReorderableDelayedDragStartListener(
                          key: ValueKey(item.id),
                          index: i,
                          child: contenido,
                        );
                },
              ),
              for (final (i, item) in grupo.marcados.indexed) ...[
                if (i > 0 || grupo.pendientes.isNotEmpty) divisor,
                fila(item),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Barra de abajo con "Agregar producto".
class _BarraAgregar extends StatelessWidget {
  const _BarraAgregar({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: context.coloresApp.barraInferior,
            border: Border(
              top: BorderSide(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
              child: EntradaAnimada(
                retraso: const Duration(milliseconds: 350),
                child: BotonPrincipal(
                  etiqueta: 'Agregar producto',
                  icono: Icons.add_rounded,
                  anchoCompleto: true,
                  onPressed: onPressed,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
