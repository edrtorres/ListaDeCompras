import 'package:flutter_test/flutter_test.dart';
import 'package:listadecompras/data/base_datos/base_datos.dart';
import 'package:listadecompras/data/repositorios/repositorio_ajustes_drift.dart';
import 'package:listadecompras/data/repositorios/repositorio_catalogo_drift.dart';
import 'package:listadecompras/data/repositorios/repositorio_listas_drift.dart';
import 'package:listadecompras/domain/casos_de_uso/casos_listas.dart';
import 'package:listadecompras/domain/comun/resultado.dart';
import 'package:listadecompras/domain/constantes/valores_configurables.dart';
import 'package:listadecompras/domain/valores/categoria.dart';
import 'package:listadecompras/domain/valores/nombre.dart';
import 'package:listadecompras/domain/valores/unidad.dart';
import 'package:listadecompras/presentation/inicio/pantalla_inicio.dart';
import 'package:listadecompras/presentation/listas/tarjeta_lista.dart';

import '../ayudas/app_prueba.dart';

void main() {
  const deshacer = Duration(seconds: ValoresConfigurables.segundosDeshacer + 1);

  /// Crea una lista activa 'Súper' y los [productos] en el catálogo; los de
  /// [enLista] se agregan a la lista.
  Future<int> preparar(
    WidgetTester tester,
    BaseDatos bd, {
    List<String> productos = const [],
    List<String> enLista = const [],
  }) async {
    final repo = RepositorioListasDrift(bd);
    final casos = CasosListas(repo);
    late int lista;
    await tester.runAsync(() async {
      lista =
          (await casos.crearLista('Súper', esPro: true) as Exito<int>).valor;
      for (final producto in productos) {
        final id = await repo.crearProducto(
          nombre: producto,
          nombreNormalizado: Nombre.normalizar(producto),
          categoria: Categoria.carnes,
          unidadDefecto: Unidad.lb,
          creadoEn: DateTime(2026, 12, 20),
        );
        if (enLista.contains(producto)) await casos.agregarRapido(lista, id);
      }
    });
    return lista;
  }

  Future<void> deslizar(WidgetTester tester, Finder objetivo) async {
    await tester.drag(objetivo, const Offset(-600, 0));
    await esperarBase(tester);
  }

  group('RN-15 · Borrar una lista deslizando', () {
    testWidgets('se esconde, "Deshacer" la devuelve y si no, se borra', (
      tester,
    ) async {
      final bd = baseEnMemoria();
      final lista = await preparar(
        tester,
        bd,
        productos: ['Pollo'],
        enLista: ['Pollo'],
      );
      await tester.pumpWidget(pantallaDePrueba(bd, const PantallaInicio()));
      await esperarBase(tester);
      expect(find.text('Activas · 1'), findsOneWidget);

      await deslizar(tester, find.byType(TarjetaLista));
      expect(find.text('Lista "Súper" borrada'), findsOneWidget);
      expect(find.text('Activas · 0'), findsOneWidget);

      await tester.tap(find.byTooltip('Deshacer'));
      await esperarBase(tester);
      expect(find.text('Activas · 1'), findsOneWidget);
      // Pasado el tiempo, sigue ahí.
      await tester.pump(deshacer);
      await esperarBase(tester);
      expect(find.text('Activas · 1'), findsOneWidget);

      await deslizar(tester, find.byType(TarjetaLista));
      await tester.pump(deshacer);
      await esperarBase(tester);
      expect(find.text('Activas · 0'), findsOneWidget);
      late final Object? borrada;
      late final int productos;
      await tester.runAsync(() async {
        borrada = await RepositorioListasDrift(bd).lista(lista);
        productos = (await bd.select(bd.productos).get()).length;
      });
      expect(borrada, isNull);
      // Borrar la lista no borra el producto del catálogo.
      expect(productos, 1);
      await cerrar(tester, bd);
    });
  });

  group('RN-37 · Borrar un producto del catálogo deslizando', () {
    testWidgets('en una lista activa vuelve; si no, se borra', (tester) async {
      final bd = baseEnMemoria();
      await preparar(
        tester,
        bd,
        productos: ['Pollo', 'Res'],
        enLista: ['Pollo'],
      );
      await tester.pumpWidget(pantallaDePrueba(bd, const PantallaInicio()));
      await esperarBase(tester);
      await tester.tap(find.text('Catálogo'));
      await esperarBase(tester);

      await deslizar(tester, find.text('Pollo'));
      expect(find.textContaining('No se puede borrar'), findsOneWidget);
      expect(find.text('Pollo'), findsOneWidget);

      await deslizar(tester, find.text('Res'));
      expect(find.text('Res borrado del catálogo'), findsOneWidget);
      expect(find.text('Res'), findsNothing);
      await tester.pump(deshacer);
      await esperarBase(tester);
      late final List<String> nombres;
      await tester.runAsync(() async {
        nombres = [
          for (final p in await bd.select(bd.productos).get()) p.nombre,
        ];
      });
      expect(nombres, ['Pollo']);
      await cerrar(tester, bd);
    });
  });

  group('RN-90 a RN-97 · Resumen', () {
    /// Una compra terminada hoy con Pollo a L 30.00.
    Future<void> compraTerminada(WidgetTester tester, BaseDatos bd) async {
      final lista = await preparar(
        tester,
        bd,
        productos: ['Pollo'],
        enLista: ['Pollo'],
      );
      await tester.runAsync(() async {
        final catalogo = RepositorioCatalogoDrift(bd);
        final casos = CasosListas(RepositorioListasDrift(bd));
        final tienda = await catalogo.crearTienda(
          'Maxi',
          'maxi',
          DateTime(2026),
        );
        final pollo = (await catalogo.productoPorNombreNormalizado('pollo'))!;
        await catalogo.guardarPrecio(
          productoId: pollo.id,
          tiendaId: tienda,
          montoCentavos: 3000,
          cantidadMilesimas: 1000,
          unidad: Unidad.lb,
          fecha: DateTime.now(),
        );
        final item = (await RepositorioListasDrift(bd).itemsDeLista(lista))
            .single;
        await casos.marcar(item.id, marcado: true);
        await casos.terminarCompra(lista, pasarPendientes: false, esPro: true);
      });
    }

    Future<void> abrirResumen(WidgetTester tester, BaseDatos bd) async {
      await tester.pumpWidget(pantallaDePrueba(bd, const PantallaInicio()));
      await esperarBase(tester);
      await tester.tap(find.text('Resumen'));
      await esperarBase(tester);
      await tester.pumpAndSettle();
    }

    testWidgets('sin compras terminadas muestra el estado vacío', (
      tester,
    ) async {
      final bd = baseEnMemoria();
      await abrirResumen(tester, bd);
      expect(find.text('Aún no hay compras terminadas'), findsOneWidget);
      await cerrar(tester, bd);
    });

    testWidgets('gratis: gasto del mes y por mes; lo demás con "PRO"', (
      tester,
    ) async {
      final bd = baseEnMemoria();
      await compraTerminada(tester, bd);
      await abrirResumen(tester, bd);
      expect(find.text('Este mes'), findsOneWidget);
      expect(find.text('L 30.00'), findsOneWidget);
      expect(find.text('Gasto por mes'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Lo que más compras'), 300);
      expect(find.text('PRO'), findsWidgets);
      expect(find.text('Toca para verlo con Pro'), findsWidgets);
      await cerrar(tester, bd);
    });

    testWidgets('Pro: categorías y lo que más compras con sus datos', (
      tester,
    ) async {
      final bd = baseEnMemoria();
      await compraTerminada(tester, bd);
      await tester.runAsync(
        () => RepositorioAjustesDrift(bd).guardarEsPro(true),
      );
      await abrirResumen(tester, bd);
      await tester.scrollUntilVisible(find.text('Lo que más compras'), 300);
      await tester.pumpAndSettle();
      expect(find.text('Carnes'), findsOneWidget);
      expect(find.text('L 30.00 · 100 %'), findsOneWidget);
      expect(find.text('1 compra'), findsOneWidget);
      expect(find.text('Toca para verlo con Pro'), findsNothing);
      await cerrar(tester, bd);
    });
  });
}
