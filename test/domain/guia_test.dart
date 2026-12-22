import 'package:flutter_test/flutter_test.dart';
import 'package:listadecompras/domain/reglas/guia.dart';

void main() {
  int indiceDe(RecorridoGuia r, ObjetivoGuia o) =>
      Guia.pasos(r).indexWhere((p) => p.objetivo == o);

  group('RN-17 · Guía guiada', () {
    test('el recorrido completo va de tienda a precio, lista y comparar', () {
      final objetivos = [
        for (final p in Guia.pasos(RecorridoGuia.completo)) p.objetivo,
      ];
      expect(objetivos.first, ObjetivoGuia.pestanaCatalogo);
      expect(
        objetivos.indexOf(ObjetivoGuia.hojaTienda),
        lessThan(objetivos.indexOf(ObjetivoGuia.hojaPrecio)),
      );
      expect(
        objetivos.indexOf(ObjetivoGuia.hojaPrecio),
        lessThan(objetivos.indexOf(ObjetivoGuia.filaLista)),
      );
      expect(objetivos.last, ObjetivoGuia.dondeComprar);
    });

    test('cada "?" tiene su recorrido de esa pantalla', () {
      expect(Guia.pasos(RecorridoGuia.precios).map((p) => p.objetivo), [
        ObjetivoGuia.masPrecio,
        ObjetivoGuia.hojaPrecio,
      ]);
      expect(
        Guia.pasos(RecorridoGuia.catalogo).first.objetivo,
        ObjetivoGuia.botonTiendas,
      );
      expect(
        Guia.pasos(RecorridoGuia.lista).first.objetivo,
        ObjetivoGuia.masLista,
      );
    });

    test('una sola línea de texto por paso', () {
      for (final r in RecorridoGuia.values) {
        for (final p in Guia.pasos(r)) {
          expect(p.texto.contains('\n'), isFalse);
          expect(p.texto.length, lessThanOrEqualTo(70));
        }
      }
    });

    test('"Saltar paso" en la tienda lleva al producto', () {
      const r = RecorridoGuia.completo;
      for (final o in [
        ObjetivoGuia.botonTiendas,
        ObjetivoGuia.nuevaTienda,
        ObjetivoGuia.hojaTienda,
      ]) {
        expect(
          Guia.saltar(r, indiceDe(r, o)),
          indiceDe(r, ObjetivoGuia.masCatalogo),
        );
      }
    });

    test('sin producto se salta también el precio', () {
      const r = RecorridoGuia.completo;
      expect(
        Guia.saltar(r, indiceDe(r, ObjetivoGuia.masCatalogo)),
        indiceDe(r, ObjetivoGuia.pestanaListas),
      );
    });

    test('saltar la lista termina la guía', () {
      const r = RecorridoGuia.completo;
      expect(Guia.saltar(r, indiceDe(r, ObjetivoGuia.masListas)), isNull);
    });

    test('si el destino no está en el recorrido, termina', () {
      const r = RecorridoGuia.precios;
      expect(Guia.saltar(r, 0), isNull);
    });

    test('los pasos que solo cambian de pantalla no se saltan', () {
      const r = RecorridoGuia.completo;
      for (final o in [
        ObjetivoGuia.pestanaCatalogo,
        ObjetivoGuia.volverPrecios,
        ObjetivoGuia.pestanaListas,
        ObjetivoGuia.botonListo,
      ]) {
        expect(Guia.pasos(r)[indiceDe(r, o)].saltable, isFalse);
      }
    });

    test('cerrar la hoja sin guardar vuelve al paso que la abre', () {
      const r = RecorridoGuia.completo;
      expect(
        Guia.alCancelar(r, indiceDe(r, ObjetivoGuia.hojaTienda)),
        indiceDe(r, ObjetivoGuia.botonTiendas),
      );
      expect(
        Guia.alCancelar(r, indiceDe(r, ObjetivoGuia.hojaProducto)),
        indiceDe(r, ObjetivoGuia.masCatalogo),
      );
      expect(
        Guia.alCancelar(r, indiceDe(r, ObjetivoGuia.hojaPrecio)),
        indiceDe(r, ObjetivoGuia.masPrecio),
      );
    });

    test('solo el guardado esperado completa un paso de hoja', () {
      const r = RecorridoGuia.completo;
      final i = indiceDe(r, ObjetivoGuia.hojaTienda);
      expect(Guia.completa(r, i, EventoGuia.tiendaCreada), isTrue);
      expect(Guia.completa(r, i, EventoGuia.precioGuardado), isFalse);
      expect(Guia.completa(r, 0, EventoGuia.tiendaCreada), isFalse);
    });

    test('después del último paso no hay siguiente', () {
      for (final r in RecorridoGuia.values) {
        expect(Guia.siguiente(r, Guia.pasos(r).length - 1), isNull);
      }
    });
  });
}
