import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

import '../../domain/repositorios/repositorio_ajustes.dart';
import '../../domain/repositorios/servicio_compra_pro.dart';
import '../../domain/textos/textos.dart';

/// Google Play Billing para la compra permanente «Pro» (RN-74).
///
/// El estado Pro se guarda en el teléfono. Al abrir la app se verifica con
/// Google Play; si no hay conexión o Play no responde, se respeta el último
/// estado guardado. Ninguna función espera a esta verificación.
final class ServicioFacturacion extends ChangeNotifier
    implements ServicioCompraPro {
  ServicioFacturacion(this._ajustes);

  static const idProductoPro = 'pro';

  final RepositorioAjustes _ajustes;
  StreamSubscription<List<PurchaseDetails>>? _suscripcion;
  ProductDetails? producto;
  bool disponible = false;
  @override
  bool cargando = false;
  final _cambios = StreamController<void>.broadcast();

  @override
  String? get precio => producto?.price;

  @override
  Stream<void> get cambios => _cambios.stream;

  @override
  void notifyListeners() {
    super.notifyListeners();
    if (!_cambios.isClosed) _cambios.add(null);
  }

  /// RN-56: el mensaje se arma al leerlo, en el idioma de ese momento.
  String Function()? _error;
  @override
  String? get error => _error?.call();
  bool _iniciado = false;

  /// Consulta el producto Pro y verifica las compras. Se llama una vez al
  /// abrir la app; las siguientes llamadas no hacen nada.
  @override
  Future<void> iniciar() async {
    if (_iniciado) return;
    _iniciado = true;
    _suscripcion = InAppPurchase.instance.purchaseStream.listen(
      _recibirCompras,
      onError: (Object _) {},
    );
    cargando = true;
    notifyListeners();
    try {
      disponible = await InAppPurchase.instance.isAvailable();
      if (!disponible) {
        _error = () => Textos.actual.playNoDisponible;
        return;
      }
      final respuesta = await InAppPurchase.instance.queryProductDetails({
        idProductoPro,
      });
      if (respuesta.error != null) {
        final mensaje = respuesta.error!.message;
        _error = () => mensaje;
      } else if (respuesta.productDetails.isNotEmpty) {
        producto = respuesta.productDetails.first;
      } else {
        _error = () => Textos.actual.proNoDisponible;
      }
      await verificar();
    } catch (_) {
      // RN-74: sin respuesta de Play se respeta el último estado guardado.
    } finally {
      cargando = false;
      notifyListeners();
    }
  }

  /// RN-74: pregunta a Google Play si la compra Pro sigue vigente y guarda
  /// el resultado. Si la compra se reembolsó, vuelve a la versión gratis
  /// (RN-72: no se borra nada). Si Play no responde, no cambia nada.
  Future<void> verificar() async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    final adicion = InAppPurchase.instance
        .getPlatformAddition<InAppPurchaseAndroidPlatformAddition>();
    final respuesta = await adicion.queryPastPurchases();
    if (respuesta.error != null) return;
    final compras = respuesta.pastPurchases.where(
      (c) => c.productID == idProductoPro,
    );
    final tienePro = compras.any(
      (c) =>
          c.status == PurchaseStatus.purchased ||
          c.status == PurchaseStatus.restored,
    );
    await _ajustes.guardarEsPro(tienePro);
    for (final compra in compras) {
      if (compra.pendingCompletePurchase) {
        await InAppPurchase.instance.completePurchase(compra);
      }
    }
  }

  @override
  Future<void> comprar() async {
    final detalle = producto;
    if (detalle == null) return;
    _error = null;
    cargando = true;
    notifyListeners();
    try {
      await InAppPurchase.instance.buyNonConsumable(
        purchaseParam: PurchaseParam(productDetails: detalle),
      );
    } catch (_) {
      _error = () => Textos.actual.noSeInicioCompra;
      cargando = false;
      notifyListeners();
    }
  }

  @override
  Future<void> restaurar() async {
    _error = null;
    notifyListeners();
    try {
      await InAppPurchase.instance.restorePurchases();
      await verificar();
    } catch (_) {
      _error = () => Textos.actual.noSeConsultoPlay;
      notifyListeners();
    }
  }

  Future<void> _recibirCompras(List<PurchaseDetails> compras) async {
    for (final compra in compras) {
      if (compra.productID != idProductoPro) continue;
      switch (compra.status) {
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          await _ajustes.guardarEsPro(true);
          cargando = false;
        case PurchaseStatus.error:
          final mensaje = compra.error?.message;
          _error = () => mensaje ?? Textos.actual.noSeCompletoCompra;
          cargando = false;
        case PurchaseStatus.pending:
          cargando = true;
        case PurchaseStatus.canceled:
          cargando = false;
      }
      if (compra.pendingCompletePurchase) {
        await InAppPurchase.instance.completePurchase(compra);
      }
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _suscripcion?.cancel();
    _cambios.close();
    super.dispose();
  }
}
