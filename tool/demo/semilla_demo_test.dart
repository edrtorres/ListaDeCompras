// Crea una base de datos con datos de ejemplo para tomar capturas de la app
// (página web y ficha de Google Play). Usa los mismos casos de uso que la
// app, así los datos cumplen todas las reglas.
//
// Uso:  flutter test tool/demo/semilla_demo_test.dart
// Deja el archivo en build/demo/lista_de_compras.sqlite.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:listadecompras/data/base_datos/base_datos.dart';
import 'package:listadecompras/data/repositorios/repositorio_ajustes_drift.dart';
import 'package:listadecompras/data/repositorios/repositorio_catalogo_drift.dart';
import 'package:listadecompras/data/repositorios/repositorio_listas_drift.dart';
import 'package:listadecompras/domain/casos_de_uso/casos_catalogo.dart';
import 'package:listadecompras/domain/casos_de_uso/casos_listas.dart';
import 'package:listadecompras/domain/comun/resultado.dart';
import 'package:listadecompras/domain/valores/categoria.dart';
import 'package:listadecompras/domain/valores/dinero.dart';
import 'package:listadecompras/domain/valores/unidad.dart';

T _ok<T>(Resultado<T> r) => switch (r) {
  Exito(:final valor) => valor,
  Fallo(:final mensaje) => throw StateError(mensaje),
};

void main() {
  test('semilla de demostración', () async {
    final archivo = File('build/demo/lista_de_compras.sqlite');
    if (archivo.existsSync()) archivo.deleteSync();
    archivo.parent.createSync(recursive: true);
    final bd = BaseDatos(NativeDatabase(archivo));
    final hoy = DateTime.now();
    final catalogo = CasosCatalogo(
      RepositorioCatalogoDrift(bd),
      reloj: () => hoy.subtract(const Duration(days: 2)),
    );
    final listas = CasosListas(RepositorioListasDrift(bd));

    final ahorro = _ok(
      await catalogo.crearTienda('Súper Ahorro', esPro: false),
    );
    final central = _ok(
      await catalogo.crearTienda('Mercado Central', esPro: false),
    );

    // nombre, categoría, unidad, precio Súper Ahorro, precio Mercado Central
    // (por 1 de la unidad).
    const productos = [
      ('Tomate', Categoria.frutasYVerduras, Unidad.lb, '18', '15'),
      ('Plátano maduro', Categoria.frutasYVerduras, Unidad.unidad, '5', '4.50'),
      ('Aguacate', Categoria.frutasYVerduras, Unidad.unidad, '15', '18'),
      ('Leche', Categoria.lacteosYHuevos, Unidad.galon, '125', '119'),
      (
        'Huevos (cartón de 30)',
        Categoria.lacteosYHuevos,
        Unidad.paquete,
        '110',
        '104',
      ),
      ('Queso seco', Categoria.lacteosYHuevos, Unidad.lb, '95', '88'),
      ('Pollo', Categoria.carnes, Unidad.lb, '62', '58'),
      ('Carne molida', Categoria.carnes, Unidad.lb, '105', '112'),
      ('Arroz', Categoria.granosYDespensa, Unidad.lb, '22', '24'),
      ('Frijoles rojos', Categoria.granosYDespensa, Unidad.lb, '30', '27'),
      ('Café molido', Categoria.granosYDespensa, Unidad.lb, '140', '135'),
      ('Tortillas', Categoria.granosYDespensa, Unidad.paquete, '25', '24'),
      ('Detergente', Categoria.limpieza, Unidad.kg, '85', '92'),
      ('Cloro', Categoria.limpieza, Unidad.litro, '30', '28'),
    ];
    final ids = <String, int>{};
    for (final (nombre, categoria, unidad, a, b) in productos) {
      final id = _ok(
        await catalogo.crearProducto(
          nombre: nombre,
          categoria: categoria,
          unidad: unidad,
          esPro: true,
        ),
      );
      ids[nombre] = id;
      for (final (tienda, monto) in [(ahorro, a), (central, b)]) {
        _ok(
          await catalogo.guardarPrecio(
            productoId: id,
            tiendaId: tienda,
            monto: monto,
          ),
        );
      }
    }

    // RN-29: los productos se eligen del catálogo; la categoría es la suya.
    Future<void> agregar(
      int lista,
      String nombre,
      String cantidad,
      Unidad unidad,
      Categoria _,
    ) async => _ok(
      await listas.agregarProducto(
        lista,
        ids[nombre]!,
        FormularioProducto(cantidad: cantidad, unidad: unidad),
      ),
    );

    // Una compra terminada, para "Compras terminadas".
    final quincena = _ok(
      await listas.crearLista('Compra de quincena', esPro: false),
    );
    await agregar(
      quincena,
      'Arroz',
      '10',
      Unidad.lb,
      Categoria.granosYDespensa,
    );
    await agregar(
      quincena,
      'Frijoles rojos',
      '5',
      Unidad.lb,
      Categoria.granosYDespensa,
    );
    await agregar(quincena, 'Detergente', '2', Unidad.kg, Categoria.limpieza);
    for (final item in await RepositorioListasDrift(
      bd,
    ).itemsDeLista(quincena)) {
      await listas.marcar(item.id, marcado: true);
    }
    _ok(
      await listas.terminarCompra(
        quincena,
        pasarPendientes: false,
        esPro: false,
      ),
    );

    // Compras de meses anteriores para la pestaña Resumen (RN-90 a RN-96).
    final unidades = {for (final p in productos) p.$1: p.$3};
    for (final (meses, nombres) in [
      (5, ['Pollo', 'Arroz', 'Leche', 'Tomate']),
      (4, ['Carne molida', 'Arroz', 'Leche', 'Cloro']),
      (3, ['Pollo', 'Frijoles rojos', 'Queso seco', 'Café molido', 'Leche']),
      (2, ['Pollo', 'Arroz', 'Leche', 'Huevos (cartón de 30)']),
      (1, ['Carne molida', 'Arroz', 'Leche', 'Tomate', 'Detergente', 'Pollo']),
      (0, ['Pollo', 'Leche', 'Queso seco']),
    ]) {
      final fecha = DateTime(hoy.year, hoy.month - meses, 3);
      final pasadas = CasosListas(
        RepositorioListasDrift(bd),
        reloj: () => fecha,
      );
      final id = _ok(await pasadas.crearLista('Compra', esPro: true));
      for (final nombre in nombres) {
        _ok(
          await pasadas.agregarProducto(
            id,
            ids[nombre]!,
            FormularioProducto(cantidad: '3', unidad: unidades[nombre]!),
          ),
        );
      }
      for (final item in await RepositorioListasDrift(bd).itemsDeLista(id)) {
        await pasadas.marcar(item.id, marcado: true);
      }
      await RepositorioListasDrift(bd).actualizarPresupuesto(
        id,
        _ok(Dinero.desdeTexto(meses.isEven ? '900' : '700')),
      );
      _ok(
        await pasadas.terminarCompra(id, pasarPendientes: false, esPro: true),
      );
    }

    // Precios que cambiaron (RN-94).
    for (final (nombre, tienda, monto) in [
      ('Pollo', ahorro, '66'),
      ('Leche', central, '112'),
      ('Arroz', ahorro, '25'),
      ('Café molido', central, '129'),
    ]) {
      _ok(
        await catalogo.guardarPrecio(
          productoId: ids[nombre]!,
          tiendaId: tienda,
          monto: monto,
        ),
      );
    }
    await RepositorioAjustesDrift(bd).guardarEsPro(true);

    final semana = _ok(
      await listas.crearLista('Súper de la semana', esPro: false),
    );
    await agregar(semana, 'Tomate', '2', Unidad.lb, Categoria.frutasYVerduras);
    await agregar(
      semana,
      'Plátano maduro',
      '6',
      Unidad.unidad,
      Categoria.frutasYVerduras,
    );
    await agregar(
      semana,
      'Aguacate',
      '3',
      Unidad.unidad,
      Categoria.frutasYVerduras,
    );
    await agregar(semana, 'Leche', '1', Unidad.galon, Categoria.lacteosYHuevos);
    await agregar(
      semana,
      'Huevos (cartón de 30)',
      '1',
      Unidad.paquete,
      Categoria.lacteosYHuevos,
    );
    await agregar(
      semana,
      'Queso seco',
      '1',
      Unidad.lb,
      Categoria.lacteosYHuevos,
    );
    await agregar(semana, 'Pollo', '4', Unidad.lb, Categoria.carnes);
    await agregar(semana, 'Arroz', '5', Unidad.lb, Categoria.granosYDespensa);
    await agregar(
      semana,
      'Frijoles rojos',
      '3',
      Unidad.lb,
      Categoria.granosYDespensa,
    );
    await agregar(
      semana,
      'Café molido',
      '1',
      Unidad.lb,
      Categoria.granosYDespensa,
    );
    await agregar(
      semana,
      'Tortillas',
      '2',
      Unidad.paquete,
      Categoria.granosYDespensa,
    );
    await agregar(semana, 'Cloro', '1', Unidad.litro, Categoria.limpieza);
    _ok(await listas.actualizarPresupuesto(semana, '1500'));
    final items = await RepositorioListasDrift(bd).itemsDeLista(semana);
    for (final item in items) {
      if ([
        'Tomate',
        'Aguacate',
        'Leche',
        'Arroz',
        'Pollo',
      ].contains(item.nombre)) {
        await listas.marcar(item.id, marcado: true);
      }
    }

    final fiesta = _ok(
      await listas.crearLista('Carne asada del sábado', esPro: false),
    );
    await agregar(fiesta, 'Carne molida', '3', Unidad.lb, Categoria.carnes);
    await agregar(
      fiesta,
      'Tortillas',
      '3',
      Unidad.paquete,
      Categoria.granosYDespensa,
    );
    await agregar(
      fiesta,
      'Aguacate',
      '4',
      Unidad.unidad,
      Categoria.frutasYVerduras,
    );
    await agregar(
      fiesta,
      'Tomate',
      '1.5',
      Unidad.lb,
      Categoria.frutasYVerduras,
    );

    await bd.close();
    expect(archivo.existsSync(), isTrue);
  });
}
