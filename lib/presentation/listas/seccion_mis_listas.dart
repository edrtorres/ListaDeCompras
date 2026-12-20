import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/dependencias.dart';
import '../../domain/reglas/orden_lista.dart';
import '../comun/encabezado.dart';
import '../comun/entrada_animada.dart';
import '../comun/estado_vacio.dart';
import 'pantalla_lista.dart';
import 'tarjeta_lista.dart';

/// Pestaña "Mis listas": listas activas y, debajo, las compras terminadas.
class SeccionMisListas extends ConsumerWidget {
  const SeccionMisListas({super.key, this.alImportar});

  /// RN-65: abre el selector de archivos para importar una lista.
  final VoidCallback? alImportar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final datos = ref.watch(listasProvider);
    final moneda = ref.watch(monedaActualProvider);
    final esquema = Theme.of(context).colorScheme;

    final listas = datos.value;
    if (listas == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final (:activas, :archivadas) = OrdenLista.separarListas(listas);

    void abrir(int id) => Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => PantallaLista(listaId: id)));

    var indice = 0;
    Widget entrada(Widget hijo) => EntradaAnimada(
      retraso: EntradaAnimada.escalonado(indice++),
      child: Padding(padding: const EdgeInsets.only(bottom: 12), child: hijo),
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 120),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Encabezado(
                titulo: 'Mis listas',
                subtitulo: activas.length == 1
                    ? '1 lista activa'
                    : '${activas.length} listas activas',
              ),
            ),
            if (alImportar != null)
              TextButton.icon(
                onPressed: alImportar,
                icon: const Icon(Icons.file_open_outlined),
                label: const Text('Importar lista'),
              ),
          ],
        ),
        const SizedBox(height: 24),
        if (activas.isEmpty)
          entrada(
            const EstadoVacio(
              icono: Icons.checklist_rounded,
              titulo: 'Todavía no tienes listas',
              mensaje:
                  'Crea tu primera lista para anotar lo que vas a comprar.',
            ),
          ),
        for (final lista in activas)
          entrada(
            TarjetaLista(
              key: ValueKey(lista.lista.id),
              lista: lista,
              moneda: moneda,
              onTap: () => abrir(lista.lista.id),
            ),
          ),
        if (archivadas.isNotEmpty) ...[
          const SizedBox(height: 16),
          Semantics(
            container: true,
            header: true,
            child: Text(
              'COMPRAS TERMINADAS',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                letterSpacing: .5,
                color: esquema.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 8),
          for (final lista in archivadas)
            entrada(
              TarjetaLista(
                key: ValueKey(lista.lista.id),
                lista: lista,
                moneda: moneda,
                onTap: () => abrir(lista.lista.id),
              ),
            ),
        ],
      ],
    );
  }
}
