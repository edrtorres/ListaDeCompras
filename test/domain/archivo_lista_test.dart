import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:listadecompras/domain/comun/resultado.dart';
import 'package:listadecompras/domain/constantes/valores_configurables.dart';
import 'package:listadecompras/domain/entidades/item_lista.dart';
import 'package:listadecompras/domain/entidades/lista.dart';
import 'package:listadecompras/domain/entidades/lista_compartida.dart';
import 'package:listadecompras/domain/reglas/archivo_lista.dart';
import 'package:listadecompras/domain/valores/cantidad.dart';
import 'package:listadecompras/domain/valores/categoria.dart';
import 'package:listadecompras/domain/valores/dinero.dart';
import 'package:listadecompras/domain/valores/unidad.dart';

ListaConItems listaCon({
  String nombre = 'Súper',
  required List<ItemLista> items,
}) => ListaConItems(
  Lista(
    id: 1,
    nombre: nombre,
    archivada: false,
    creadaEn: DateTime(2026, 12, 20),
  ),
  items,
);

ItemLista item(
  int id,
  String nombre, {
  int milesimas = 1000,
  Unidad unidad = Unidad.unidad,
  Categoria categoria = Categoria.otros,
  bool marcado = false,
}) => ItemLista(
  id: id,
  listaId: 1,
  productoId: id,
  nombre: nombre,
  cantidad: Cantidad(milesimas),
  unidad: unidad,
  categoria: categoria,
  orden: id,
  marcado: marcado,
  agregadoEn: DateTime(2026, 12, 20),
  costoEstimado: const Dinero(5000),
  precioPagado: const Dinero(4500),
);

List<int> json(Object? valor) => utf8.encode(jsonEncode(valor));

Map<String, Object?> productoJson({
  Object? nombre = 'Leche',
  Object? cantidad = 2000,
  Object? unidad = 'litro',
  Object? categoria = 'lacteosYHuevos',
}) => {
  'nombre': nombre,
  'cantidad': cantidad,
  'unidad': unidad,
  'categoria': categoria,
};

Resultado<ListaCompartida> leer(Map<String, Object?> mapa) =>
    ArchivoLista.decodificar(json(mapa));

void main() {
  group('RN-60 y RN-61 · Crear el archivo', () {
    test('lleva nombre, cantidad, unidad y categoría; sin montos ni '
        'moneda', () {
      final r = ArchivoLista.codificar(
        listaCon(
          items: [
            item(
              1,
              'Leche',
              milesimas: 2000,
              unidad: Unidad.litro,
              categoria: Categoria.lacteosYHuevos,
              marcado: true,
            ),
            item(2, 'Arroz', milesimas: 1500, unidad: Unidad.lb),
          ],
        ),
      );
      final archivo = (r as Exito<ArchivoGenerado>).valor;
      expect(archivo.nombreArchivo, 'Súper.json');
      expect(archivo.texto, ArchivoLista.textoAcompana);
      final mapa = jsonDecode(utf8.decode(archivo.bytes)) as Map;
      expect(mapa.keys, unorderedEquals(['v', 'nombre', 'productos']));
      expect(mapa['v'], ValoresConfigurables.versionArchivo);
      expect(mapa['productos'], [
        productoJson(),
        productoJson(
          nombre: 'Arroz',
          cantidad: 1500,
          unidad: 'lb',
          categoria: 'otros',
        ),
      ]);
    });

    test('el archivo se lee de vuelta igual', () {
      final archivo = (ArchivoLista.codificar(
        listaCon(
          items: [
            item(1, 'Leche', unidad: Unidad.litro),
            item(2, 'Pan'),
          ],
        ),
      ) as Exito<ArchivoGenerado>).valor;
      final leida = (ArchivoLista.decodificar(
        archivo.bytes,
      ) as Exito<ListaCompartida>).valor;
      expect(leida.nombre, 'Súper');
      expect(leida.productos.map((p) => p.nombre), ['Leche', 'Pan']);
      expect(leida.productos.first.unidad, Unidad.litro);
    });

    test('el nombre del archivo cambia los caracteres no permitidos', () {
      expect(
        ArchivoLista.nombreArchivo('Casa/Súper: sábado?'),
        'Casa-Súper- sábado-.json',
      );
    });
  });

  group('RN-62 y RN-63 · Límites', () {
    test('lista vacía no se comparte', () {
      expect(
        ArchivoLista.revisar(listaCon(items: const [])),
        isA<NoSePuedeCompartir>(),
      );
      expect(
        ArchivoLista.codificar(listaCon(items: const [])),
        isA<Fallo<ArchivoGenerado>>(),
      );
    });

    test('hasta MAX_PRODUCTOS_ARCHIVO productos va completa', () {
      final items = [
        for (var i = 1; i <= ValoresConfigurables.maxProductosArchivo; i++)
          item(i, 'Producto con un nombre bastante largo $i'),
      ];
      expect(
        ArchivoLista.revisar(listaCon(items: items)),
        isA<CompartirTodo>(),
      );
      final archivo = (ArchivoLista.codificar(
        listaCon(items: items),
      ) as Exito<ArchivoGenerado>).valor;
      expect(
        archivo.bytes.length,
        lessThanOrEqualTo(ValoresConfigurables.maxTamanoArchivo),
      );
    });

    test('con más productos ofrece solo los pendientes', () {
      final items = [
        for (var i = 1; i <= 170; i++) item(i, 'P$i', marcado: i <= 30),
      ];
      final revision = ArchivoLista.revisar(listaCon(items: items));
      expect(revision, isA<CompartirSoloPendientes>());
      revision as CompartirSoloPendientes;
      expect(revision.pendientes, 140);
      expect(
        revision.aviso,
        'Esta lista tiene 170 productos; se pueden compartir hasta 150',
      );
      final archivo = (ArchivoLista.codificar(
        listaCon(items: items),
        soloPendientes: true,
      ) as Exito<ArchivoGenerado>).valor;
      final leida = (ArchivoLista.decodificar(
        archivo.bytes,
      ) as Exito<ListaCompartida>).valor;
      expect(leida.productos, hasLength(140));
    });

    test('si ni los pendientes caben, no se comparte', () {
      final items = [for (var i = 1; i <= 160; i++) item(i, 'P$i')];
      expect(
        ArchivoLista.revisar(listaCon(items: items)),
        isA<NoSePuedeCompartir>(),
      );
    });
  });

  group('RN-64 · Validar al recibir', () {
    void rechaza(List<int> bytes, String razon) {
      final r = ArchivoLista.decodificar(bytes);
      expect(r, isA<Fallo<ListaCompartida>>(), reason: razon);
      expect((r as Fallo).mensaje, ArchivoLista.mensajeInvalido);
    }

    test('acepta un archivo válido e ignora campos desconocidos', () {
      final r = leer({
        'v': 1,
        'nombre': 'Súper',
        'm': 'HNL',
        'productos': [
          {...productoJson(), 'precio': 3000},
        ],
      });
      final leida = (r as Exito<ListaCompartida>).valor;
      expect(leida.productos.single.cantidadMilesimas, 2000);
    });

    test('rechaza archivos dañados sin lanzar excepciones', () {
      rechaza(const [], 'vacío');
      rechaza(utf8.encode('no es json'), 'texto');
      rechaza([0xff, 0xfe, 0x00], 'binario');
      rechaza(json([1, 2]), 'no es un objeto');
      rechaza(
        json({
          'v': 2,
          'nombre': 'Súper',
          'productos': [productoJson()],
        }),
        'versión desconocida',
      );
      rechaza(
        json({'v': 1, 'nombre': 'Súper', 'productos': []}),
        'sin productos',
      );
      rechaza(
        json({
          'v': 1,
          'nombre': '',
          'productos': [productoJson()],
        }),
        'nombre vacío (RN-10)',
      );
      rechaza(
        json({
          'v': 1,
          'nombre': 'Súper',
          'productos': [productoJson(unidad: 'docena')],
        }),
        'unidad desconocida (RN-22)',
      );
      rechaza(
        json({
          'v': 1,
          'nombre': 'Súper',
          'productos': [productoJson(categoria: 'juguetes')],
        }),
        'categoría desconocida (RN-23)',
      );
      rechaza(
        json({
          'v': 1,
          'nombre': 'Súper',
          'productos': [productoJson(cantidad: 1500, unidad: 'unidad')],
        }),
        'decimales en unidad (RN-21)',
      );
      rechaza(
        json({
          'v': 1,
          'nombre': 'Súper',
          'productos': [productoJson(cantidad: 0)],
        }),
        'cantidad cero (RN-21)',
      );
      rechaza(
        json({
          'v': 1,
          'nombre': 'Súper',
          'productos': [
            for (var i = 0; i <= ValoresConfigurables.maxProductosArchivo; i++)
              productoJson(nombre: 'P$i'),
          ],
        }),
        'más de MAX_PRODUCTOS_ARCHIVO',
      );
    });

    test('rechaza un archivo más grande que MAX_TAMANO_ARCHIVO', () {
      final relleno = ' ' * ValoresConfigurables.maxTamanoArchivo;
      rechaza(
        utf8.encode(
          '{"v":1,"nombre":"Súper","productos":'
          '[${jsonEncode(productoJson())}]}$relleno',
        ),
        'muy grande',
      );
    });
  });
}
