import 'package:flutter/material.dart';

import '../comun/boton_icono.dart';
import '../comun/dialogos.dart';
import '../tema/tema_app.dart';
import '../textos/textos_app.dart';

/// RN-17: al tocar "?" se elige entre ver qué se puede hacer con la app o
/// la ayuda guiada de esa pantalla. Devuelve true si se eligió la ayuda
/// guiada.
Future<bool> mostrarAyuda(BuildContext context) async {
  final opcion = await mostrarHoja<_Opcion>(
    context,
    builder: (context) => HojaFormulario(
      title: Text(context.t.ayuda),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _OpcionAyuda(
            icono: Icons.lightbulb_outline_rounded,
            texto: context.t.quePuedoHacer,
            onTap: () => Navigator.pop(context, _Opcion.objetivo),
          ),
          const SizedBox(height: 12),
          _OpcionAyuda(
            icono: Icons.touch_app_outlined,
            texto: context.t.ayudaGuiada,
            onTap: () => Navigator.pop(context, _Opcion.guiada),
          ),
        ],
      ),
    ),
  );
  if (opcion == _Opcion.guiada) return true;
  if (opcion != _Opcion.objetivo || !context.mounted) return false;
  return await mostrarHoja<bool>(
        context,
        builder: (context) => const _HojaObjetivo(),
      ) ??
      false;
}

enum _Opcion { objetivo, guiada }

/// Una opción grande de la hoja de ayuda (ícono y texto, 64 dp de alto).
class _OpcionAyuda extends StatelessWidget {
  const _OpcionAyuda({
    required this.icono,
    required this.texto,
    required this.onTap,
  });

  final IconData icono;
  final String texto;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return Material(
      color: esquema.surfaceContainerLow,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                _Circulo(icono: icono),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    texto,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: esquema.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// RN-17: el objetivo de la app en 5 pasos.
class _HojaObjetivo extends StatelessWidget {
  const _HojaObjetivo();

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final pasos = [
      (Icons.edit_note_rounded, t.pasoCrea, t.pasoCreaResto),
      (Icons.add_shopping_cart_rounded, t.pasoAgrega, t.pasoAgregaResto),
      (Icons.sell_outlined, t.pasoPrecio, t.pasoPrecioResto),
      (Icons.storefront_outlined, t.pasoCompara, t.pasoComparaResto),
      (
        Icons.account_balance_wallet_outlined,
        t.pasoPresupuesto,
        t.pasoPresupuestoResto,
      ),
    ];
    return HojaFormulario(
      title: Text(t.compraSinPasarte),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, (icono, fuerte, resto)) in pasos.indexed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  _Circulo(icono: icono, numero: i + 1),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: fuerte,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                          TextSpan(text: ' $resto'),
                        ],
                      ),
                      style: const TextStyle(fontSize: 16, height: 1.3),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      actions: [
        BotonIcono.cancelar(context, resultado: false),
        BotonIcono(
          icono: Icons.touch_app_outlined,
          etiqueta: t.ayudaGuiada,
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    );
  }
}

/// Ícono en un círculo verde suave; con [numero], una insignia lima.
class _Circulo extends StatelessWidget {
  const _Circulo({required this.icono, this.numero});

  final IconData icono;
  final int? numero;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return SizedBox(
      width: 48,
      height: 48,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: esquema.primary.withValues(alpha: .14),
            ),
            child: Icon(icono, color: esquema.primary),
          ),
          if (numero != null)
            Positioned(
              right: -4,
              top: -4,
              child: Container(
                width: 22,
                height: 22,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: esquema.secondary,
                  border: Border.all(color: context.coloresApp.fondoBase),
                ),
                child: Text(
                  '$numero',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: esquema.onSecondary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
