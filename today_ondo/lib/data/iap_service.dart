import 'dart:async';
import 'dart:convert';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:in_app_purchase/in_app_purchase.dart';
import 'ad_service.dart';
import 'plus_service.dart';
import 'theme_service.dart';

class IAPService {
  static const productId            = 'com.ondoapp.ondoApp.removeAds';
  static const themeProductId       = 'com.ondoapp.ondoApp.premiumThemes';
  static const plusProductId        = 'com.ondoapp.ondoApp.plus.monthly';
  static const plusYearlyProductId  = 'com.ondoapp.ondoApp.plus.yearly';

  static const _webhookUrl    = String.fromEnvironment('WEBHOOK_URL');
  static const _webhookSecret = String.fromEnvironment('WEBHOOK_SECRET');

  IAPService._();
  static final instance = IAPService._();

  StreamSubscription<List<PurchaseDetails>>? _sub;
  VoidCallback? onPurchased;
  VoidCallback? onThemePurchased;
  VoidCallback? onPlusPurchased;
  VoidCallback? onRestoreEmpty;
  VoidCallback? onRestoreSuccess;
  bool _restoredThisSession = false;
  bool _restoredSuccessNotified = false;

  void init() {
    _sub = InAppPurchase.instance.purchaseStream.listen(
      _handlePurchases,
      onError: (_) => _log('purchase_stream_error'),
    );
  }

  void dispose() => _sub?.cancel();

  Future<void> _handlePurchases(List<PurchaseDetails> purchases) async {
    for (final p in purchases) {
      if (p.productID == productId) {
        await _handleAdRemoval(p);
      } else if (p.productID == themeProductId) {
        await _handleThemePurchase(p);
      } else if (p.productID == plusProductId) {
        await _handlePlusPurchase(p, yearly: false);
      } else if (p.productID == plusYearlyProductId) {
        await _handlePlusPurchase(p, yearly: true);
      } else {
        if (p.status != PurchaseStatus.pending) {
          await InAppPurchase.instance.completePurchase(p);
        }
      }
    }
  }

  Future<void> _handleAdRemoval(PurchaseDetails p) async {
    switch (p.status) {
      case PurchaseStatus.pending:
        break;
      case PurchaseStatus.purchased:
        await AdService.setAdFree();
        onPurchased?.call();
        await _log('purchase_success');
        await _notify(productId: productId, event: 'success');
      case PurchaseStatus.restored:
        _restoredThisSession = true;
        await AdService.setAdFree();
        onPurchased?.call();
        _notifyRestoreSuccess();
        await _log('purchase_restored');
        await _notify(productId: productId, event: 'restored');
      case PurchaseStatus.error:
        final msg = p.error?.message ?? 'unknown';
        await _log('purchase_failed', params: {'error_message': msg});
        await _notify(productId: productId, event: 'failed', detail: msg);
      case PurchaseStatus.canceled:
        await _log('purchase_cancelled');
        await _notify(productId: productId, event: 'cancelled');
    }
    if (p.status != PurchaseStatus.pending) {
      await InAppPurchase.instance.completePurchase(p);
    }
  }

  Future<void> _handleThemePurchase(PurchaseDetails p) async {
    switch (p.status) {
      case PurchaseStatus.pending:
        break;
      case PurchaseStatus.purchased:
      case PurchaseStatus.restored:
        _restoredThisSession = true;
        await setThemeUnlocked();
        onThemePurchased?.call();
        if (p.status == PurchaseStatus.restored) _notifyRestoreSuccess();
        await _log('theme_purchase_${p.status.name}');
        await _notify(productId: themeProductId, event: p.status.name);
      case PurchaseStatus.error:
        final errMsg = p.error?.message ?? 'unknown';
        await _log('theme_purchase_failed', params: {'error_message': errMsg});
        await _notify(productId: themeProductId, event: 'failed', detail: errMsg);
      case PurchaseStatus.canceled:
        await _log('theme_purchase_cancelled');
    }
    if (p.status != PurchaseStatus.pending) {
      await InAppPurchase.instance.completePurchase(p);
    }
  }

  Future<void> _handlePlusPurchase(PurchaseDetails p, {required bool yearly}) async {
    switch (p.status) {
      case PurchaseStatus.pending:
        break;
      case PurchaseStatus.purchased:
      case PurchaseStatus.restored:
        _restoredThisSession = true;
        await PlusService.setActive(yearly: yearly);
        onPlusPurchased?.call();
        if (p.status == PurchaseStatus.restored) _notifyRestoreSuccess();
        await _log('plus_purchase_${p.status.name}');
        await _notify(productId: plusProductId, event: p.status.name);
      case PurchaseStatus.error:
        final errMsg = p.error?.message ?? 'unknown';
        await _log('plus_purchase_failed', params: {'error_message': errMsg});
        await _notify(productId: plusProductId, event: 'failed', detail: errMsg);
      case PurchaseStatus.canceled:
        await _log('plus_purchase_cancelled');
    }
    if (p.status != PurchaseStatus.pending) {
      await InAppPurchase.instance.completePurchase(p);
    }
  }

  Future<bool> buy() async {
    final available = await InAppPurchase.instance.isAvailable();
    if (!available) return false;
    final res = await InAppPurchase.instance.queryProductDetails({productId});
    if (res.productDetails.isEmpty) return false;
    await _log('purchase_initiated');
    await _notify(productId: productId, event: 'initiated');
    await InAppPurchase.instance.buyNonConsumable(
      purchaseParam: PurchaseParam(productDetails: res.productDetails.first),
    );
    return true;
  }

  Future<bool> buyThemes() async {
    final available = await InAppPurchase.instance.isAvailable();
    if (!available) return false;
    final res = await InAppPurchase.instance.queryProductDetails({themeProductId});
    if (res.productDetails.isEmpty) return false;
    await _log('theme_purchase_initiated');
    await _notify(productId: themeProductId, event: 'initiated');
    await InAppPurchase.instance.buyNonConsumable(
      purchaseParam: PurchaseParam(productDetails: res.productDetails.first),
    );
    return true;
  }

  Future<bool> buyPlus() async {
    final available = await InAppPurchase.instance.isAvailable();
    if (!available) return false;
    final res = await InAppPurchase.instance.queryProductDetails({plusProductId});
    if (res.productDetails.isEmpty) return false;
    await _log('plus_purchase_initiated');
    await _notify(productId: plusProductId, event: 'initiated');
    await InAppPurchase.instance.buyNonConsumable(
      purchaseParam: PurchaseParam(productDetails: res.productDetails.first),
    );
    return true;
  }

  Future<bool> buyPlusYearly() async {
    final available = await InAppPurchase.instance.isAvailable();
    if (!available) return false;
    final res = await InAppPurchase.instance.queryProductDetails({plusYearlyProductId});
    if (res.productDetails.isEmpty) return false;
    await _log('plus_yearly_purchase_initiated');
    await _notify(productId: plusYearlyProductId, event: 'initiated');
    await InAppPurchase.instance.buyNonConsumable(
      purchaseParam: PurchaseParam(productDetails: res.productDetails.first),
    );
    return true;
  }

  bool _isRestoring = false;

  // 앱 시작 시 조용히 호출 — UI 콜백 없이 갱신 트랜잭션만 처리
  Future<void> silentRestore() async {
    try {
      await InAppPurchase.instance.restorePurchases();
    } catch (_) {}
  }

  Future<void> restore() async {
    if (_isRestoring) return;
    _isRestoring = true;
    _restoredThisSession = false;
    _restoredSuccessNotified = false;
    try {
      await InAppPurchase.instance.restorePurchases();
    } catch (_) {}
    final cb = onRestoreEmpty;
    Future.delayed(const Duration(seconds: 8), () {
      _isRestoring = false;
      if (!_restoredThisSession) cb?.call();
    });
  }

  void _notifyRestoreSuccess() {
    if (_restoredSuccessNotified) return;
    _restoredSuccessNotified = true;
    _isRestoring = false;
    onRestoreSuccess?.call();
  }

  Future<void> _log(String name, {Map<String, Object>? params}) async {
    try {
      await FirebaseAnalytics.instance.logEvent(name: name, parameters: params);
    } catch (_) {}
  }

  Future<void> _notify({required String productId, required String event, String? detail}) async {
    if (_webhookUrl.isEmpty) return;
    final body = jsonEncode({
      'secret': _webhookSecret,
      'event': event,
      'productId': productId,
      'detail': detail ?? '',
      'timestamp': DateTime.now().toIso8601String(),
    });
    try {
      final client = http.Client();
      Future<void> post(String url) async {
        final req = http.Request('POST', Uri.parse(url))
          ..headers['Content-Type'] = 'application/json'
          ..body = body;
        final res = await client.send(req).timeout(const Duration(seconds: 5));
        if (res.statusCode == 302 || res.statusCode == 301) {
          final location = res.headers['location'];
          if (location != null) await post(location);
        }
      }
      await post(_webhookUrl);
      client.close();
    } catch (_) {}
  }
}
