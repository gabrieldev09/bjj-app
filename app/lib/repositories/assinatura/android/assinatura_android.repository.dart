import 'dart:async';

import 'package:app/repositories/assinatura/i_assinatura.repository.dart';
import 'package:app/repositories/firebase_analytics.repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

class AssinaturaAndroidRepository extends IAssinaturaRepository {
  static final AssinaturaAndroidRepository instance =
      AssinaturaAndroidRepository._internal();

  @override
  bool get assinaturaAtiva => _skuAssinaturaAtiva != null;

  String? _skuAssinaturaAtiva;

  @override
  String? get skuAssinaturaAtiva => _skuAssinaturaAtiva;

  AssinaturaAndroidRepository._internal();

  late StreamSubscription<List<PurchaseDetails>> _subscription;
  ValueChanged<Map<String, dynamic>>? onError;
  ValueChanged<Map<String, dynamic>>? onSuccess;

  @override
  Future<void> inicializar() async {
    try {
      final Stream<List<PurchaseDetails>> purchaseUpdated =
          InAppPurchase.instance.purchaseStream;

      _subscription = purchaseUpdated.listen(
        (purchaseDetailsList) {
          AssinaturaAndroidRepository.instance.listenToPurchaseUpdated(
            purchaseDetailsList,
          );
        },
        onDone: () {
          _subscription.cancel();
        },
        onError: (error) {
          if (onError != null) {
            onError!({});
          }
        },
      );
    } on PlatformException catch (e) {
      if (kDebugMode) {
        print(e.message);
      }
    }

    await atualizarAssinatura();
  }

  void listenToPurchaseUpdated(
    List<PurchaseDetails> purchaseDetailsList,
  ) async {
    for (var purchaseDetails in purchaseDetailsList) {
      if (purchaseDetails.status == PurchaseStatus.pending) {
      } else {
        if (purchaseDetails.status == PurchaseStatus.error ||
            purchaseDetails.status == PurchaseStatus.canceled) {
          _skuAssinaturaAtiva = null;
          //_handleError(purchaseDetails.error!);
        } else if (purchaseDetails.status == PurchaseStatus.purchased ||
            purchaseDetails.status == PurchaseStatus.restored) {
          // bool valid = await _verifyPurchase(purchaseDetails);
          // if (valid) {
          //   _deliverProduct(purchaseDetails);
          // } else {
          //   _handleInvalidPurchase(purchaseDetails);
          // }
          if (onSuccess != null) {
            onSuccess!({});
          }
          _skuAssinaturaAtiva = purchaseDetails.productID;
        }
        if (purchaseDetails.pendingCompletePurchase) {
          await InAppPurchase.instance.completePurchase(purchaseDetails);
        }
      }
    }
  }

  @override
  Future<void> dispose() async {
    _subscription.cancel();
  }

  @override
  Future<void> atualizarAssinatura() async {
    bool lojaDisponivel = await InAppPurchase.instance.isAvailable();

    if (!lojaDisponivel) {
      return;
    }

    InAppPurchaseAndroidPlatformAddition androidPlatformAddition =
        InAppPurchase.instance.getPlatformAddition();
    final purchases = await androidPlatformAddition.queryPastPurchases(
      applicationUserName: null,
    );
    for (var purchase in purchases.pastPurchases) {
      if (purchase.status == PurchaseStatus.purchased ||
          purchase.status == PurchaseStatus.restored) {
        _skuAssinaturaAtiva = purchase.productID;
        break;
      }
    }
  }

  @override
  Future<void> assinarPlanoComSku(
    String sku, {
    ValueChanged<Map<String, dynamic>>? onError,
    ValueChanged<Map<String, dynamic>>? onSuccess,
  }) async {
    FirebaseAnalyticsRepository.instance.logEvent(
      name: "inicio_compra_assinatura",
    );
    this.onError = onError;
    this.onSuccess = onSuccess;

    final productDetails = await _getProductDetails(sku);

    if (productDetails == null) {
      if (onError != null) {
        onError({});
      }
      return;
    }

    final purchaseParam = PurchaseParam(productDetails: productDetails);
    await InAppPurchase.instance.buyNonConsumable(purchaseParam: purchaseParam);
  }

  Future<ProductDetails?> _getProductDetails(String sku) async {
    final response = await InAppPurchase.instance.queryProductDetails({sku});

    if (response.notFoundIDs.isNotEmpty) {
      return null;
    }

    return response.productDetails.first;
  }

  String? getSkuAssinaturaAtiva() {
    return _skuAssinaturaAtiva;
  }

  Future<List<ProductDetails>> _getProductDetailsList(List<String> skus) async {
    final response = await InAppPurchase.instance.queryProductDetails(
      skus.toSet(),
    );

    if (response.notFoundIDs.isNotEmpty) {
      return [];
    }

    return response.productDetails;
  }
}
