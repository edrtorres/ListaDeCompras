import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../comun/boton_icono.dart';
import '../comun/espacio_final.dart';
import '../../app/dependencias.dart';
import '../../domain/comun/resultado.dart';
import '../../domain/constantes/valores_configurables.dart';
import '../../domain/entidades/cuentas_compra.dart';
import '../../domain/entidades/item_lista.dart';
import '../../domain/entidades/lista.dart';
import '../../domain/casos_de_uso/casos_listas.dart';
import '../../domain/reglas/archivo_lista.dart';
import '../../domain/reglas/estado_pro.dart';
import '../../domain/reglas/guia.dart';
import '../../domain/reglas/cuentas_compra.dart';
import '../../domain/reglas/orden_lista.dart';
import '../../domain/reglas/resumen_lista.dart';
import '../../domain/valores/categoria.dart';
import '../../domain/valores/dinero.dart';
import '../../domain/valores/moneda.dart';
import '../../domain/valores/nombre.dart';
import '../catalogo/pantalla_producto_catalogo.dart';
import '../comparar/pantalla_comparar.dart';
import '../comun/barra_progreso.dart';
import '../comun/boton_flotante.dart';
import '../comun/boton_mas.dart';
import '../comun/icono_categoria.dart';
import '../comun/dialogos.dart';
import '../comun/entrada_animada.dart';
import '../comun/estado_vacio.dart';
import '../comun/fondo_app.dart';
import '../comun/pro.dart';
import '../comun/tarjeta.dart';
import '../guia/marca_guia.dart';
import '../tema/fuentes.dart';
import '../tema/tema_app.dart';
import 'fila_producto.dart';
import 'hoja_presupuesto.dart';
import 'hoja_producto_lista.dart';
import 'pantalla_agregar.dart';
import '../textos/textos_app.dart';

part 'pantalla_lista_resumen.dart';
part 'pantalla_lista_terminar.dart';

/// Una lista abierta (RN-13 a RN-16, RN-25 a RN-28, RN-80 a RN-88). Aquí se
/// tacha lo que se va comprando; no hay una pantalla aparte de "modo
/// compra". Una compra terminada se muestra solo para leer y se puede
/// repetir (RN-16).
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
        body: SafeArea(
          bottom: false,
          child: switch (datos) {
            AsyncData(value: null) => EstadoVacio(
              icono: Icons.delete_outline_rounded,
              titulo: context.t.listaNoExiste,
              mensaje: context.t.vuelveAMisListas,
            ),
            AsyncData(value: final ListaConItems l) =>
              l.lista.archivada
                  ? _Contenido(lista: l, moneda: moneda)
                  : _PantallaEncendida(
                      child: _Contenido(lista: l, moneda: moneda),
                    ),
            _ => const Center(child: CircularProgressIndicator()),
          },
        ),
        floatingActionButton: lista == null
            ? null
            : _BotonDeLista(lista: lista),
      ),
    );
  }
}

/// RN-15, RN-16 y RN-29: el botón flotante cambia según la lista: "Repetir"
/// en una compra terminada, "Terminar compra" con todo tachado y "Agregar"
/// en lo demás.
class _BotonDeLista extends ConsumerWidget {
  const _BotonDeLista({required this.lista});

  final ListaConItems lista;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = lista.items;
    final Widget boton;
    if (lista.lista.archivada) {
      boton = BotonFlotante(
        key: const ValueKey('repetir'),
        etiqueta: context.t.repetir,
        icono: Icons.replay_rounded,
        // RN-76: en gratis se ve con "PRO".
        pro: !EstadoPro.repetirDisponible(esPro: ref.watch(esProProvider)),
        onPressed: () => _repetir(context, ref, lista),
      );
    } else if (items.isNotEmpty && items.every((i) => i.marcado)) {
      boton = BotonFlotante(
        key: const ValueKey('terminar'),
        etiqueta: context.t.terminarCompra,
        icono: Icons.done_all_rounded,
        onPressed: () => _terminar(context, ref, lista),
      );
    } else {
      boton = MarcaGuia(
        key: const ValueKey('agregar'),
        objetivo: ObjetivoGuia.masLista,
        child: BotonMas(
          tooltip: context.t.agregarProducto,
          onPressed: () => abrirAgregar(context, lista.lista.id),
        ),
      );
    }
    return AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 250),
      transitionBuilder: (hijo, animacion) =>
          ScaleTransition(scale: animacion, child: hijo),
      child: boton,
    );
  }
}

/// RN-29: abre el buscador del catálogo para agregar a la lista.
Future<void> abrirAgregar(BuildContext context, int listaId) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PantallaAgregar(listaId: listaId),
      ),
    );

enum _Accion { renombrar, compartir, terminar, eliminar }

enum _Terminar { pasarPendientes, terminarSinEllos }

// ─────────────────────────────── Acciones ───────────────────────────────

/// RN-16: "Repetir" crea una lista nueva con los mismos productos.
Future<void> _repetir(
  BuildContext context,
  WidgetRef ref,
  ListaConItems lista,
) async {
  final esPro = ref.read(esProProvider);
  // RN-76: en gratis, la hoja de Pro.
  if (!EstadoPro.repetirDisponible(esPro: esPro)) {
    await mostrarHojaPro(context, titulo: EstadoPro.tituloRepetir);
    return;
  }
  final r = await ref
      .read(casosListasProvider)
      .repetirCompra(lista.lista.id, esPro: esPro);
  if (!context.mounted) return;
  switch (r) {
    case Exito(:final valor):
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => PantallaLista(listaId: valor)),
      );
    case Fallo(:final mensaje) when mensaje == CasosListas.avisoLimiteListas:
      await mostrarHojaPro(context, titulo: EstadoPro.tituloListas);
    case Fallo(:final mensaje):
      mostrarAviso(context, mensaje);
  }
}

/// RN-15 y RN-88: una sola hoja con el resumen y, si quedan pendientes, las
/// dos opciones. Después archiva la lista.
Future<void> _terminar(
  BuildContext context,
  WidgetRef ref,
  ListaConItems lista,
) async {
  final eleccion = await showModalBottomSheet<_Terminar>(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    isScrollControlled: true,
    // La última línea queda encima de la barra de Android.
    builder: (_) => SafeArea(top: false, child: _HojaTerminar(lista: lista)),
  );
  if (eleccion == null || !context.mounted) return;

  final r = await ref
      .read(casosListasProvider)
      .terminarCompra(
        lista.lista.id,
        pasarPendientes: eleccion == _Terminar.pasarPendientes,
        esPro: ref.read(esProProvider),
      );
  if (!context.mounted) return;
  switch (r) {
    case Exito(valor: final int nueva):
      mostrarAviso(context, context.t.compraTerminadaPendientes);
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => PantallaLista(listaId: nueva)),
      );
    case Exito():
      mostrarAviso(context, context.t.compraTerminada);
      Navigator.of(context).pop();
    case Fallo(:final mensaje):
      mostrarAviso(context, mensaje);
  }
}

class _Contenido extends ConsumerStatefulWidget {
  const _Contenido({required this.lista, required this.moneda});

  final ListaConItems lista;
  final Moneda moneda;

  @override
  ConsumerState<_Contenido> createState() => _ContenidoState();
}

class _ContenidoState extends ConsumerState<_Contenido> {
  /// Productos que se acaban de deslizar para quitarlos: se esconden ya,
  /// antes de que la base de datos avise del cambio.
  final _quitados = <int>{};

  ListaConItems get _lista => widget.lista;
  int get _id => _lista.lista.id;
  bool get _archivada => _lista.lista.archivada;

  /// RN-26, RN-84 y RN-87: tachar o destachar con un toque. Si al tachar se
  /// pasa del presupuesto, vibra fuerte; la cifra y la barra se ponen en
  /// alerta. Nunca bloquea ni pregunta.
  Future<void> _marcar(ItemLista item, bool marcado) async {
    final presupuesto = _lista.lista.presupuesto;
    final costo = item.costoEstimado;
    final sePasa =
        marcado &&
        presupuesto != null &&
        costo != null &&
        CuentasCompraReglas.excedenteAlMarcar(
              CuentasCompraReglas.calcular(_lista.items, presupuesto),
              presupuesto,
              costo,
            ) !=
            null;
    if (sePasa) {
      HapticFeedback.heavyImpact();
    } else {
      HapticFeedback.selectionClick();
    }
    await ref.read(casosListasProvider).marcar(item.id, marcado: marcado);
  }

  /// RN-87: deslizar quita el producto, con "Deshacer".
  void _quitar(ItemLista item) {
    setState(() => _quitados.add(item.id));
    final casos = ref.read(casosListasProvider);
    casos.quitarProducto(item.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          // "Deshacer" solo con ícono (RN-86).
          content: Row(
            children: [
              Expanded(child: Text('${item.nombre} quitado')),
              IconButton(
                tooltip: context.t.deshacer,
                color: Theme.of(context).colorScheme.inversePrimary,
                icon: const Icon(Icons.undo_rounded),
                onPressed: () {
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                  casos.restaurarProducto(item);
                },
              ),
            ],
          ),
          duration: const Duration(
            seconds: ValoresConfigurables.segundosDeshacer,
          ),
        ),
      );
  }

  Future<void> _renombrar() async {
    final nombre = await pedirTexto(
      context,
      titulo: context.t.cambiarNombre,
      etiqueta: context.t.nombreDeLaLista,
      aceptar: context.t.guardar,
      inicial: _lista.lista.nombre,
      largoMaximo: ValoresConfigurables.largoNombreLista,
      validar: (texto) => switch (Nombre.validarLista(texto)) {
        Fallo(:final mensaje) => mensaje,
        Exito() => null,
      },
    );
    if (nombre == null) return;
    final r = await ref.read(casosListasProvider).renombrarLista(_id, nombre);
    if (r case Fallo(:final mensaje) when mounted) {
      mostrarAviso(context, mensaje);
    }
  }

  /// RN-60 a RN-63: comparte la lista como archivo. Si tiene más productos
  /// de los que caben, avisa y ofrece compartir solo los pendientes; nunca
  /// la recorta sin avisar.
  Future<void> _compartir() async {
    // RN-77: enviar es de Pro.
    if (!EstadoPro.compartirDisponible(esPro: ref.read(esProProvider))) {
      await mostrarHojaPro(context, titulo: EstadoPro.tituloCompartir);
      return;
    }
    var soloPendientes = false;
    switch (ArchivoLista.revisar(_lista)) {
      case NoSePuedeCompartir(:final mensaje):
        mostrarAviso(context, mensaje);
        return;
      case CompartirSoloPendientes(:final aviso, :final pendientes):
        final ok = await confirmar(
          context,
          titulo: context.t.compartirLista,
          mensaje: aviso,
          aceptar: context.t.compartirPendientes(pendientes),
        );
        if (!ok || !mounted) return;
        soloPendientes = true;
      case CompartirTodo():
    }

    // RN-61: el archivo se envía con el menú Compartir de Android.
    switch (ArchivoLista.codificar(_lista, soloPendientes: soloPendientes)) {
      case Fallo(:final mensaje):
        if (mounted) mostrarAviso(context, mensaje);
      case Exito(:final valor):
        try {
          await ref.read(repositorioArchivosProvider).compartir(valor);
        } catch (_) {
          if (mounted) {
            mostrarAviso(context, context.t.noSeAbrioCompartir);
          }
        }
    }
  }

  /// RN-15: borrar pide confirmación y no se puede deshacer.
  Future<void> _eliminar() async {
    final ok = await confirmar(
      context,
      titulo: context.t.eliminarLista,
      mensaje: context.t.seBorraLista(_lista.lista.nombre),
      aceptar: context.t.eliminar,
      peligro: true,
    );
    if (!ok || !mounted) return;
    Navigator.of(context).pop();
    await ref.read(casosListasProvider).borrarLista(_id);
  }

  Widget _fila(ItemLista item, {required bool yaNoAlcanza}) {
    final productoId = item.productoId;
    final fila = FilaProducto(
      item: item,
      moneda: widget.moneda,
      onMarcar: _archivada ? null : (v) => _marcar(item, v),
      onEditar: _archivada ? null : () => editarProductoDeLista(context, item),
      onPonerPrecio: _archivada || productoId == null
          ? null
          : () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    PantallaProductoCatalogo(productoId: productoId),
              ),
            ),
      yaNoAlcanza: yaNoAlcanza,
    );
    if (_archivada) return fila;
    final esquema = Theme.of(context).colorScheme;
    return Dismissible(
      key: ValueKey('fila-${item.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => _quitar(item),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 22),
        decoration: BoxDecoration(
          color: esquema.error,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.delete_outline_rounded, color: esquema.onError),
            const SizedBox(width: 8),
            Text(
              context.t.quitar,
              style: TextStyle(
                color: esquema.onError,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      child: fila,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final esquema = tema.colorScheme;
    final colores = context.coloresApp;
    final items = _lista.items.where((i) => !_quitados.contains(i.id)).toList();
    final resumen = ResumenLista.de(items);
    final grupos = OrdenLista.agrupar(items);
    final terminada = _lista.lista.archivadaEn;
    final presupuesto = _lista.lista.presupuesto;
    final cuentas = CuentasCompraReglas.calcular(items, presupuesto);
    final conPresupuesto = presupuesto != null && !_archivada;
    // RN-17: la guía señala la primera fila.
    final primero = grupos.firstOrNull?.items.firstOrNull?.id;

    bool yaNoAlcanza(ItemLista item) =>
        conPresupuesto && CuentasCompraReglas.yaNoAlcanza(cuentas, item.id);

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: EntradaAnimada(
            tipo: TipoEntrada.bajar,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
              child: Row(
                children: [
                  BackButton(color: colores.textoSobreFondo),
                  Expanded(
                    child: Semantics(
                      header: true,
                      button: !_archivada,
                      hint: _archivada ? null : context.t.tocaParaCambiarNombre,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: _archivada ? null : _renombrar,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 8,
                          ),
                          child: Text(
                            _lista.lista.nombre,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: Fuentes.titulos,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: colores.textoSobreFondo,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (!_archivada)
                    BotonGuia(
                      recorrido: RecorridoGuia.lista,
                      color: colores.textoSobreFondo,
                    ),
                  PopupMenuButton<_Accion>(
                    tooltip: context.t.masOpciones,
                    icon: Icon(
                      Icons.more_vert_rounded,
                      color: colores.textoSobreFondo,
                    ),
                    onSelected: (accion) => switch (accion) {
                      _Accion.renombrar => _renombrar(),
                      _Accion.compartir => _compartir(),
                      _Accion.terminar => _terminar(context, ref, _lista),
                      _Accion.eliminar => _eliminar(),
                    },
                    itemBuilder: (_) => [
                      if (!_archivada) ...[
                        PopupMenuItem(
                          value: _Accion.renombrar,
                          child: Text(context.t.cambiarNombre),
                        ),
                        PopupMenuItem(
                          value: _Accion.compartir,
                          child: TextoConPro(
                            context.t.compartirLista,
                            mostrarPro: !EstadoPro.compartirDisponible(
                              esPro: ref.read(esProProvider),
                            ),
                          ),
                        ),
                        PopupMenuItem(
                          value: _Accion.terminar,
                          child: Text(context.t.terminarCompra),
                        ),
                      ],
                      PopupMenuItem(
                        value: _Accion.eliminar,
                        child: Text(
                          context.t.eliminarLista,
                          style: TextStyle(color: esquema.error),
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
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_archivada && terminada != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
                    child: Text(
                      context.t.compraTerminadaEl(
                        MaterialLocalizations.of(context)
                            .formatShortDate(terminada),
                      ),
                      style: TextStyle(color: colores.textoSuaveSobreFondo),
                    ),
                  ),
                if (!resumen.vacia)
                  EntradaAnimada(
                    tipo: TipoEntrada.acercar,
                    retraso: const Duration(milliseconds: 100),
                    child: MarcaGuia(
                      objetivo: ObjetivoGuia.resumenLista,
                      child: _Encabezado(
                        resumen: resumen,
                        cuentas: cuentas,
                        presupuesto: conPresupuesto ? presupuesto : null,
                        moneda: widget.moneda,
                        onTap: () => _mostrarDetalle(
                          context,
                          resumen: resumen,
                          cuentas: cuentas,
                          presupuesto: conPresupuesto ? presupuesto : null,
                          moneda: widget.moneda,
                        ),
                      ),
                    ),
                  ),
                if (!_archivada && !resumen.vacia) ...[
                  const SizedBox(height: 12),
                  EntradaAnimada(
                    tipo: TipoEntrada.acercar,
                    retraso: const Duration(milliseconds: 150),
                    // Solo íconos; el nombre va en el tooltip.
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        MarcaGuia(
                          objetivo: ObjetivoGuia.presupuesto,
                          child: BotonIcono(
                            icono: Icons.account_balance_wallet_outlined,
                            etiqueta: context.t.presupuesto,
                            estilo: EstiloBoton.secundario,
                            onPressed: () =>
                                editarPresupuesto(context, _lista.lista),
                          ),
                        ),
                        const SizedBox(width: 16),
                        // Acción principal en lima.
                        MarcaGuia(
                          objetivo: ObjetivoGuia.dondeComprar,
                          child: BotonIcono(
                            icono: Icons.storefront_outlined,
                            etiqueta: context.t.dondeComprar,
                            estilo: EstiloBoton.destacado,
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => PantallaComparar(lista: _lista),
                              ),
                            ),
                          ),
                        ),
                      ],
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
                child: EstadoVacio(
                  icono: Icons.add_shopping_cart_rounded,
                  titulo: context.t.listaVacia,
                  mensaje: _archivada
                      ? ''
                      : context.t.agregaProductosDelCatalogo,
                ),
              ),
            ),
          ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(16, 4, 16, espacioFinal(context)),
          sliver: SliverList.list(
            children: [
              for (final (i, grupo) in grupos.indexed)
                EntradaAnimada(
                  key: ValueKey(grupo.categoria),
                  retraso: EntradaAnimada.escalonado(i),
                  child: _Grupo(
                    categoria: grupo.categoria,
                    filas: [
                      for (final item in grupo.items)
                        if (item.id == primero && !_archivada)
                          MarcaGuia(
                            key: ValueKey('guia-${item.id}'),
                            objetivo: ObjetivoGuia.filaLista,
                            child: _fila(item, yaNoAlcanza: yaNoAlcanza(item)),
                          )
                        else
                          _fila(item, yaNoAlcanza: yaNoAlcanza(item)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PantallaEncendida extends StatefulWidget {
  const _PantallaEncendida({required this.child});

  final Widget child;

  @override
  State<_PantallaEncendida> createState() => _PantallaEncendidaState();
}

class _PantallaEncendidaState extends State<_PantallaEncendida> {
  @override
  void initState() {
    super.initState();
    WakelockPlus.enable().catchError((_) {});
  }

  @override
  void dispose() {
    WakelockPlus.disable().catchError((_) {});
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Productos de una categoría, tachados en su lugar (RN-26, RN-28).
class _Grupo extends StatelessWidget {
  const _Grupo({required this.categoria, required this.filas});

  final Categoria categoria;
  final List<Widget> filas;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 18, 0, 8),
          child: Semantics(
            container: true,
            header: true,
            child: Row(
              children: [
                ExcludeSemantics(
                  child: Icon(
                    categoria.icono,
                    size: 16,
                    color: esquema.primary,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  categoria.etiqueta.toUpperCase(),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: .6,
                    color: context.coloresApp.textoSuaveSobreFondo,
                  ),
                ),
              ],
            ),
          ),
        ),
        Tarjeta(
          radio: 22,
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              for (final (i, fila) in filas.indexed) ...[
                if (i > 0)
                  Divider(height: 1, indent: 60, color: esquema.outlineVariant),
                fila,
              ],
            ],
          ),
        ),
      ],
    );
  }
}
