import 'package:flutter/material.dart';

import '../comun/boton_icono.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/dependencias.dart';
import '../../domain/comun/resultado.dart';
import '../../domain/entidades/lista.dart';
import '../comun/dialogos.dart';
import '../tema/fuentes.dart';
import '../textos/textos_app.dart';

/// RN-80: hoja para poner, cambiar o quitar el presupuesto de [lista]: el
/// dinero que lleva el comprador.
Future<void> editarPresupuesto(BuildContext context, Lista lista) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      // La última línea queda encima de la barra de Android.
      builder: (_) =>
          SafeArea(top: false, child: _HojaPresupuesto(lista: lista)),
    );

class _HojaPresupuesto extends ConsumerStatefulWidget {
  const _HojaPresupuesto({required this.lista});

  final Lista lista;

  @override
  ConsumerState<_HojaPresupuesto> createState() => _HojaPresupuestoState();
}

class _HojaPresupuestoState extends ConsumerState<_HojaPresupuesto> {
  late final _monto = TextEditingController(
    text: widget.lista.presupuesto?.aTextoDeCampo() ?? '',
  );
  String? _error;

  @override
  void dispose() {
    _monto.dispose();
    super.dispose();
  }

  Future<void> _guardar(String texto) async {
    final r = await ref
        .read(casosListasProvider)
        .actualizarPresupuesto(widget.lista.id, texto);
    if (!mounted) return;
    switch (r) {
      case Exito():
        Navigator.pop(context);
      case Fallo(:final mensaje):
        setState(() => _error = mensaje);
    }
  }

  @override
  Widget build(BuildContext context) {
    final moneda = ref.watch(monedaActualProvider);
    final tiene = widget.lista.presupuesto != null;
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.t.cuantoLlevas,
              style: TextStyle(
                fontFamily: Fuentes.titulos,
                fontSize: 26,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _monto,
              autofocus: true,
              keyboardType: tecladoMonto,
              onChanged: (_) => setState(() => _error = null),
              onSubmitted: _guardar,
              style: const TextStyle(
                fontFamily: Fuentes.titulos,
                fontSize: 28,
                fontWeight: FontWeight.w700,
              ),
              decoration: InputDecoration(
                prefixText: '${moneda.simbolo} ',
                hintText: '0.00',
                errorText: _error,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (tiene) ...[
                  BotonIcono(
                    icono: Icons.delete_outline_rounded,
                    etiqueta: context.t.quitarPresupuesto,
                    estilo: EstiloBoton.peligro,
                    onPressed: () => _guardar(''),
                  ),
                  const SizedBox(width: 16),
                ],
                BotonIcono(
                  icono: Icons.check_rounded,
                  etiqueta: context.t.guardar,
                  onPressed: () => _guardar(_monto.text),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
