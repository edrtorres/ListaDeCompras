import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:listadecompras/data/base_datos/base_datos.dart';
import 'package:listadecompras/data/repositorios/repositorio_listas_drift.dart';
import 'package:listadecompras/domain/casos_de_uso/casos_listas.dart';
import 'package:listadecompras/domain/comun/resultado.dart';
import 'package:listadecompras/domain/valores/categoria.dart';
import 'package:listadecompras/domain/valores/unidad.dart';
import 'package:listadecompras/presentation/ajustes/pantalla_ajustes.dart';
import 'package:listadecompras/presentation/listas/pantalla_lista.dart';
import 'package:listadecompras/presentation/listas/pantalla_producto.dart';

import '../ayudas/app_prueba.dart';

void main() {
  testWidgets('RN-50 y RN-52 · el símbolo de moneda se escribe', (
    tester,
  ) async {
    final bd = baseEnMemoria();
    await tester.pumpWidget(pantallaDePrueba(bd, const PantallaAjustes()));
    await tester.pumpAndSettle();
    expect(find.text('L 1,250.00'), findsOneWidget);

    await tester.tap(find.text('Símbolo de moneda'));
    await tester.pumpAndSettle();
    // RN-52: el aviso va en el mismo diálogo.
    expect(
      find.text(
        'Los precios guardados no se convierten; solo cambia el símbolo.',
      ),
      findsOneWidget,
    );

    // Un símbolo inválido se rechaza con el mensaje de RN-50.
    await tester.enterText(find.byType(TextField), 'L 12');
    await tester.tap(find.text('Cambiar'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Escribe un símbolo de 1 a 4 caracteres, sin espacios ni '
        'números',
      ),
      findsOneWidget,
    );
    expect(find.text('L 1,250.00'), findsOneWidget);

    await tester.tap(find.text('Símbolo de moneda'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), r'C$');
    await tester.tap(find.text('Cambiar'));
    await tester.pumpAndSettle();
    expect(find.text(r'C$ 1,250.00'), findsOneWidget);
    await cerrar(tester, bd);
  });

  testWidgets('RN-25 · la lista avisa la unidad y deja cambiarla', (
    tester,
  ) async {
    final bd = baseEnMemoria();
    final casos = CasosListas(RepositorioListasDrift(bd));
    late int lista;
    await tester.runAsync(() async {
      lista =
          (await casos.crearLista('Súper', esPro: false) as Exito<int>).valor;
      final leche = await RepositorioListasDrift(bd).crearProducto(
        nombre: 'Leche',
        nombreNormalizado: 'leche',
        categoria: Categoria.lacteosYHuevos,
        unidadDefecto: Unidad.litro,
        creadoEn: DateTime(2026, 12, 20),
      );
      await casos.agregarProducto(
        lista,
        leche,
        const FormularioProducto(cantidad: '1', unidad: Unidad.litro),
      );
      final ahora = DateTime(2026, 12, 20);
      final tienda = await bd
          .into(bd.tiendas)
          .insert(
            TiendasCompanion.insert(
              nombre: 'Tda01',
              nombreNormalizado: 'tda01',
              creadaEn: ahora,
              activa: const Value(true),
            ),
          );
      final producto = await bd.select(bd.productos).getSingle();
      await bd
          .into(bd.precios)
          .insert(
            PreciosCompanion.insert(
              productoId: producto.id,
              tiendaId: tienda,
              montoCentavos: 3000,
              cantidadMilesimas: 1000,
              unidad: Unidad.unidad,
              fecha: ahora,
            ),
          );
    });
    await tester.pumpWidget(
      pantallaDePrueba(bd, PantallaLista(listaId: lista)),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Hay precios por unidad, pero en la lista está en litros'),
      findsOneWidget,
    );
    await tester.tap(find.text('Cambiar unidad'));
    await tester.pumpAndSettle();
    expect(find.byType(PantallaProducto), findsOneWidget);
    await cerrar(tester, bd);
  });
}
