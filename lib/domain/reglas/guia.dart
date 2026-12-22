import '../textos/textos.dart';

/// RN-17 · Guía guiada: los controles que la guía señala, en las pantallas
/// reales de la app.
enum ObjetivoGuia {
  pestanaCatalogo,
  botonTiendas,
  nuevaTienda,
  hojaTienda,
  masCatalogo,
  hojaProducto,
  productoCatalogo,
  masPrecio,
  hojaPrecio,
  volverPrecios,
  pestanaListas,
  masListas,
  menuNuevaLista,
  masLista,
  productoBuscador,
  botonListo,
  filaLista,
  resumenLista,
  presupuesto,
  dondeComprar,
}

/// Cómo avanza un paso de la guía.
enum AvanceGuia {
  /// Al tocar el control señalado (solo ese control responde).
  toque,

  /// Con el botón "Siguiente": el control solo se muestra.
  siguiente,

  /// Cuando se guarda lo de la hoja abierta (tienda, producto o precio).
  /// Si la hoja se cierra sin guardar, la guía vuelve a [PasoGuia.alCancelar].
  guardado,
}

/// Lo que la app avisa a la guía al guardar algo.
enum EventoGuia { tiendaCreada, productoCreado, precioGuardado }

/// Los recorridos: el completo (primera vez y "?" de Mis listas) y el de
/// cada pantalla con "?".
enum RecorridoGuia { completo, catalogo, precios, lista }

/// Un paso: qué control se señala y la línea de texto que lo acompaña.
final class PasoGuia {
  const PasoGuia(
    this.objetivo, {
    this.avance = AvanceGuia.toque,
    this.evento,
    this.saltable = true,
    this.saltarA,
    this.saltarTermina = false,
    this.alCancelar,
  });

  final ObjetivoGuia objetivo;

  /// La línea de texto, en el idioma de la app (RN-56).
  String get texto => Textos.actual.pasoGuia(objetivo);
  final AvanceGuia avance;

  /// Con [AvanceGuia.guardado], el evento que lo completa.
  final EventoGuia? evento;

  /// Los pasos que solo llevan a otra pantalla no se saltan: sin ellos la
  /// guía no puede seguir.
  final bool saltable;

  /// Adónde lleva "Saltar paso": al primer paso posterior con ese
  /// control. Sin él, al paso siguiente; si el recorrido no lo tiene,
  /// termina.
  final ObjetivoGuia? saltarA;

  /// "Saltar paso" termina la guía: lo que sigue depende de este paso.
  final bool saltarTermina;

  /// Con [AvanceGuia.guardado], adónde vuelve si la hoja se cierra sin
  /// guardar: al último paso anterior con ese control.
  final ObjetivoGuia? alCancelar;
}

/// RN-17 · Guía guiada. Una línea de texto por paso.
abstract final class Guia {
  static const _tienda = [
    PasoGuia(ObjetivoGuia.botonTiendas, saltarA: ObjetivoGuia.masCatalogo),
    PasoGuia(ObjetivoGuia.nuevaTienda, saltarA: ObjetivoGuia.masCatalogo),
    PasoGuia(
      ObjetivoGuia.hojaTienda,
      avance: AvanceGuia.guardado,
      evento: EventoGuia.tiendaCreada,
      saltarA: ObjetivoGuia.masCatalogo,
      alCancelar: ObjetivoGuia.botonTiendas,
    ),
  ];

  static const _producto = [
    PasoGuia(ObjetivoGuia.masCatalogo, saltarA: ObjetivoGuia.pestanaListas),
    PasoGuia(
      ObjetivoGuia.hojaProducto,
      avance: AvanceGuia.guardado,
      evento: EventoGuia.productoCreado,
      saltarA: ObjetivoGuia.pestanaListas,
      alCancelar: ObjetivoGuia.masCatalogo,
    ),
    PasoGuia(
      ObjetivoGuia.productoCatalogo,
      saltarA: ObjetivoGuia.pestanaListas,
    ),
  ];

  static const _precio = [
    PasoGuia(ObjetivoGuia.masPrecio, saltarA: ObjetivoGuia.volverPrecios),
    PasoGuia(
      ObjetivoGuia.hojaPrecio,
      avance: AvanceGuia.guardado,
      evento: EventoGuia.precioGuardado,
      saltarA: ObjetivoGuia.volverPrecios,
      alCancelar: ObjetivoGuia.masPrecio,
    ),
  ];

  static const _comprar = [
    PasoGuia(ObjetivoGuia.productoBuscador, saltarA: ObjetivoGuia.botonListo),
    PasoGuia(ObjetivoGuia.botonListo, saltable: false),
    PasoGuia(ObjetivoGuia.filaLista, saltarA: ObjetivoGuia.resumenLista),
    PasoGuia(ObjetivoGuia.resumenLista, avance: AvanceGuia.siguiente),
    PasoGuia(ObjetivoGuia.presupuesto, avance: AvanceGuia.siguiente),
    PasoGuia(ObjetivoGuia.dondeComprar),
  ];

  /// Los pasos de [recorrido], en orden.
  static List<PasoGuia> pasos(RecorridoGuia recorrido) => switch (recorrido) {
    RecorridoGuia.completo => const [
      PasoGuia(ObjetivoGuia.pestanaCatalogo, saltable: false),
      ..._tienda,
      ..._producto,
      ..._precio,
      PasoGuia(ObjetivoGuia.volverPrecios, saltable: false),
      PasoGuia(ObjetivoGuia.pestanaListas, saltable: false),
      PasoGuia(ObjetivoGuia.masListas, saltarTermina: true),
      PasoGuia(ObjetivoGuia.menuNuevaLista, saltarTermina: true),
      ..._comprar,
    ],
    RecorridoGuia.catalogo => const [..._tienda, ..._producto, ..._precio],
    RecorridoGuia.precios => _precio,
    RecorridoGuia.lista => const [
      PasoGuia(ObjetivoGuia.masLista, saltarA: ObjetivoGuia.filaLista),
      ..._comprar,
    ],
  };

  /// El paso después de [indice], o null si el recorrido terminó.
  static int? siguiente(RecorridoGuia recorrido, int indice) =>
      indice + 1 < pasos(recorrido).length ? indice + 1 : null;

  /// Adónde lleva "Saltar paso" desde [indice], o null si termina.
  static int? saltar(RecorridoGuia recorrido, int indice) {
    final lista = pasos(recorrido);
    if (lista[indice].saltarTermina) return null;
    final destino = lista[indice].saltarA;
    if (destino == null) return siguiente(recorrido, indice);
    for (var i = indice + 1; i < lista.length; i++) {
      if (lista[i].objetivo == destino) return i;
    }
    return null;
  }

  /// Adónde vuelve un paso de hoja si se cierra sin guardar.
  static int alCancelar(RecorridoGuia recorrido, int indice) {
    final lista = pasos(recorrido);
    final destino = lista[indice].alCancelar;
    if (destino == null) return indice;
    for (var i = indice - 1; i >= 0; i--) {
      if (lista[i].objetivo == destino) return i;
    }
    return indice;
  }

  /// true si [evento] completa el paso [indice].
  static bool completa(RecorridoGuia recorrido, int indice, EventoGuia evento) {
    final paso = pasos(recorrido)[indice];
    return paso.avance == AvanceGuia.guardado && paso.evento == evento;
  }
}
