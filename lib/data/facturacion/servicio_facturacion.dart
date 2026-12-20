import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

import '../../domain/repositorios/repositorio_ajustes.dart';

/// Google Play Billing para la compra permanente «Pro» (RN-74).
///
/// El estado Pro se guarda en el teléfono. Al abrir la app se verifica con
/// Google Play; si no hay conexión o Play no responde, se respeta el último
/// estado guardado. Ninguna función espera a esta verificación.
final class ServicioFacturacion extends ChangeNotifier {
  ServicioFacturacion(this._ajustes);

  static const idProductoPro = 'pro';

  final RepositorioAjustes _ajustes;
  StreamSubscription<List<PurchaseDetails>>? _suscripcion;
  ProductDetails? producto;
  bool disponible = false;
  bool cargando = false;
  String? error;
  bool _iniciado = false;

  /// Consulta el producto Pro y verifica las compras. Se llama una vez al
  /// abrir la app; las siguientes llamadas no hacen nada.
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
        error = 'Google Play no está disponible. Puedes seguir usando la app.';
        return;
      }
      final respuesta = await InAppPurchase.instance.queryProductDetails({
        idProductoPro,
      });
      if (respuesta.error != null) {
        error = respuesta.error!.message;
      } else if (respuesta.productDetails.isNotEmpty) {
        producto = respuesta.productDetails.first;
      } else {
        error = 'El producto Pro aún no está disponible en Google Play.';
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

  Future<void> comprar() async {
    final detalle = producto;
    if (detalle == null) return;
    error = null;
    cargando = true;
    notifyListeners();
    try {
      await InAppPurchase.instance.buyNonConsumable(
        purchaseParam: PurchaseParam(productDetails: detalle),
      );
    } catch (_) {
      error = 'No se pudo iniciar la compra.';
      cargando = false;
      notifyListeners();
    }
  }

  Future<void> restaurar() async {
    error = null;
    notifyListeners();
    try {
      await InAppPurchase.instance.restorePurchases();
      await verificar();
    } catch (_) {
      error = 'No se pudo consultar Google Play. Intenta más tarde.';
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
          error = compra.error?.message ?? 'No se pudo completar la compra.';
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
    super.dispose();
  }
}
