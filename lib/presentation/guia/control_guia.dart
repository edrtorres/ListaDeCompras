import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/reglas/guia.dart';

/// RN-17: estado de la guía guiada (qué recorrido y en qué paso va) y los
/// controles de la pantalla que se pueden señalar. Las reglas de cada paso
/// están en [Guia]; aquí solo se aplican.
class ControlGuia extends ChangeNotifier {
  RecorridoGuia? _recorrido;
  int _indice = 0;
  Timer? _cancelar;

  /// Si el siguiente control aparece solo (otra pantalla, una hoja), el
  /// paso avanza al aparecer; así también funciona con TalkBack. Se decide
  /// la primera vez que se ve el control del paso.
  bool? _adelantoArmado;

  final _marcas = <ObjetivoGuia, List<MarcaRegistrada>>{};

  /// La capa que oscurece la pantalla está montada. Sin ella la guía no
  /// arranca (por ejemplo, en pruebas de una pantalla suelta).
  bool capaPresente = false;

  bool get activa => _recorrido != null;
  RecorridoGuia? get recorrido => _recorrido;
  int get indice => _indice;
  int get total => _recorrido == null ? 0 : Guia.pasos(_recorrido!).length;

  PasoGuia? get paso =>
      _recorrido == null ? null : Guia.pasos(_recorrido!)[_indice];

  /// Arranca [recorrido] desde el primer paso.
  void iniciar(RecorridoGuia recorrido) {
    if (!capaPresente) return;
    _recorrido = recorrido;
    _ir(0);
  }

  void salir() {
    _cancelar?.cancel();
    _recorrido = null;
    _adelantoArmado = null;
    notifyListeners();
  }

  void _ir(int? indice) {
    _cancelar?.cancel();
    if (indice == null) return salir();
    _indice = indice;
    _adelantoArmado = null;
    notifyListeners();
  }

  /// "Siguiente" en los pasos que solo muestran.
  void siguiente() {
    final recorrido = _recorrido;
    if (recorrido != null) _ir(Guia.siguiente(recorrido, _indice));
  }

  /// "Saltar paso". Si el control señalado está en una hoja, la cierra.
  void saltar() {
    final recorrido = _recorrido;
    final paso = this.paso;
    if (recorrido == null || paso == null) return;
    final marca = _visible(paso.objetivo);
    _ir(Guia.saltar(recorrido, _indice));
    final ruta = marca?.ruta;
    if (marca != null && ruta is PopupRoute && ruta.isCurrent) {
      Navigator.of(marca.context).pop();
    }
  }

  /// El usuario tocó el control [objetivo].
  void tocado(ObjetivoGuia objetivo) {
    final paso = this.paso;
    if (paso == null ||
        paso.objetivo != objetivo ||
        paso.avance != AvanceGuia.toque) {
      return;
    }
    // Si el siguiente control aparecerá solo, se espera a que aparezca
    // (el toque pudo no hacer nada, por ejemplo un aviso de Pro).
    if (_adelantoArmado != true) siguiente();
  }

  /// Se guardó algo: completa el paso de hoja que lo esperaba.
  void avisar(EventoGuia evento) {
    final recorrido = _recorrido;
    if (recorrido != null && Guia.completa(recorrido, _indice, evento)) {
      siguiente();
    }
  }

  /// Dónde está en la pantalla el control del paso actual, o null si no
  /// se ve. La capa lo llama en cada cuadro; aquí también se revisa si el
  /// siguiente control ya apareció.
  Rect? medir() {
    final recorrido = _recorrido;
    final paso = this.paso;
    if (recorrido == null || paso == null) return null;
    final rect = _visible(paso.objetivo)?.rect;
    if (paso.avance == AvanceGuia.toque) {
      final sig = Guia.siguiente(recorrido, _indice);
      final siguienteVisible =
          sig != null && _visible(Guia.pasos(recorrido)[sig].objetivo) != null;
      if (_adelantoArmado == null && rect != null) {
        _adelantoArmado = sig != null && !siguienteVisible;
      }
      if (_adelantoArmado == true && siguienteVisible) {
        _adelantoArmado = false;
        final indice = _indice;
        scheduleMicrotask(() {
          if (_recorrido == recorrido && _indice == indice) siguiente();
        });
      }
    }
    return rect;
  }

  MarcaRegistrada? _visible(ObjetivoGuia objetivo) {
    for (final marca in (_marcas[objetivo] ?? const []).reversed) {
      if (marca.rect != null) return marca;
    }
    return null;
  }

  void registrar(ObjetivoGuia objetivo, MarcaRegistrada marca) =>
      (_marcas[objetivo] ??= []).add(marca);

  /// Si se cierra la hoja del paso sin guardar, la guía vuelve al paso que
  /// la abre. Espera un momento: el guardado llega justo después de cerrar.
  void quitar(ObjetivoGuia objetivo, MarcaRegistrada marca) {
    _marcas[objetivo]?.remove(marca);
    final recorrido = _recorrido;
    final paso = this.paso;
    if (recorrido == null ||
        paso == null ||
        paso.objetivo != objetivo ||
        paso.avance != AvanceGuia.guardado) {
      return;
    }
    final indice = _indice;
    _cancelar?.cancel();
    _cancelar = Timer(const Duration(milliseconds: 700), () {
      if (_recorrido == recorrido && _indice == indice) {
        _ir(Guia.alCancelar(recorrido, indice));
      }
    });
  }

  @override
  void dispose() {
    _cancelar?.cancel();
    super.dispose();
  }
}

/// Un control señalable montado en la pantalla.
abstract interface class MarcaRegistrada {
  BuildContext get context;
  ModalRoute<dynamic>? get ruta;

  /// Su lugar en la pantalla, o null si no se ve (otra pantalla encima).
  Rect? get rect;
}

final controlGuiaProvider = Provider<ControlGuia>((ref) {
  final control = ControlGuia();
  ref.onDispose(control.dispose);
  return control;
});
