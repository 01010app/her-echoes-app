import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:in_app_purchase_storekit/in_app_purchase_storekit.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Planes de suscripción. Todos son anuales.
enum StorePlanKind { individual, trial, familiar }

/// Un plan tal como lo informa la tienda (App Store o Google Play).
class StorePlan {
  final StorePlanKind kind;
  final ProductDetails product;

  const StorePlan(this.kind, this.product);

  String get productId => product.id;

  /// Precio formateado por la tienda, en la moneda del usuario.
  String get priceString => product.price;
  double get rawPrice => product.rawPrice;
  String get currencySymbol => product.currencySymbol;
  String get title => product.title;

  /// Periodo ISO 8601. Los tres productos son anuales (".annual").
  String get subscriptionPeriod => 'P1Y';
}

/// Compras con StoreKit 2 (iOS) y Google Play Billing (Android), sin
/// intermediarios. Reemplaza a RevenueCat desde el build 1.0.6 (21).
///
/// - Estado PRO: suscripciones activas que informa la tienda.
///   iOS: Transaction.currentEntitlements (canal nativo en AppDelegate.swift,
///   firmas verificadas por StoreKit 2). Android: compras vigentes de Play.
/// - Sin validación en servidor: la verificación es en el dispositivo.
/// - El último estado conocido se guarda para abrir la app sin conexión.
class SubscriptionProvider extends ChangeNotifier {
  static const _iosIds = {
    StorePlanKind.individual: 'cl.callmehector.herechoes.individual.annual',
    StorePlanKind.trial: 'cl.callmehector.herechoes.trial.annual',
    StorePlanKind.familiar: 'cl.callmehector.herechoes.familiar.annual',
  };
  static const _androidIds = {
    StorePlanKind.individual: 'cl.herechoes.individual.annual',
    StorePlanKind.trial: 'cl.herechoes.trial.annual',
    StorePlanKind.familiar: 'cl.herechoes.familiar.annual',
  };
  static const _cacheKey = 'is_pro_cache_v1';
  static const _cacheProductKey = 'active_product_cache_v1';
  static const _storeKitChannel = MethodChannel('herechoes/storekit');

  final InAppPurchase _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _purchaseSub;
  AppLifecycleListener? _lifecycle;
  Completer<bool>? _pendingPurchase;
  String? _pendingProductId;

  bool _isPro = false;
  bool _isPurchasing = false;
  String? _activeProductId;
  Map<StorePlanKind, StorePlan>? _plans;

  bool get isPro => _isPro;
  bool get isPurchasing => _isPurchasing;

  Map<StorePlanKind, String> get _ids => Platform.isIOS ? _iosIds : _androidIds;

  /// Plan de la suscripción activa, si los productos ya se cargaron.
  StorePlan? get activePlan {
    final id = _activeProductId;
    if (id == null || _plans == null) return null;
    for (final p in _plans!.values) {
      if (p.productId == id) return p;
    }
    return null;
  }

  void setIsPro(bool value) {
    if (_isPro == value) return;
    _isPro = value;
    notifyListeners();
  }

  /// Llamar UNA VEZ al iniciar la app (main.dart).
  /// Escucha compras, renovaciones y canjes de códigos, y revisa el estado
  /// cada vez que la app vuelve a primer plano.
  Future<void> startListening() async {
    if (!Platform.isIOS && !Platform.isAndroid) return;
    final prefs = await SharedPreferences.getInstance();
    _isPro = prefs.getBool(_cacheKey) ?? false;
    _activeProductId = prefs.getString(_cacheProductKey);
    _purchaseSub = _iap.purchaseStream.listen(
      _onPurchaseUpdates,
      onError: (Object e) => debugPrint('IAP purchaseStream error: $e'),
    );
    _lifecycle = AppLifecycleListener(onResume: () => checkStatus());
    // Carga de productos en segundo plano para tener precios listos.
    unawaited(loadPlans());
  }

  @override
  void dispose() {
    _purchaseSub?.cancel();
    _lifecycle?.dispose();
    super.dispose();
  }

  // ─── Productos ──────────────────────────────────────────────────────────

  /// Productos de la tienda por plan. Vacío si la tienda no está disponible.
  Future<Map<StorePlanKind, StorePlan>> loadPlans({bool refresh = false}) async {
    if (_plans != null && !refresh) return _plans!;
    if (!Platform.isIOS && !Platform.isAndroid) return const {};
    try {
      if (!await _iap.isAvailable()) return const {};
      final response = await _iap.queryProductDetails(_ids.values.toSet());
      if (response.error != null) {
        debugPrint('IAP queryProductDetails error: ${response.error}');
      }
      final plans = <StorePlanKind, StorePlan>{};
      _ids.forEach((kind, id) {
        final matches = response.productDetails.where((p) => p.id == id);
        if (matches.isNotEmpty) plans[kind] = StorePlan(kind, matches.first);
      });
      _plans = plans;
      notifyListeners();
      return plans;
    } catch (e) {
      debugPrint('IAP loadPlans error: $e');
      return const {};
    }
  }

  // ─── Estado PRO ─────────────────────────────────────────────────────────

  Future<void> checkStatus() async {
    try {
      _applyActiveIds(await _fetchActiveProductIds());
    } catch (e) {
      // Sin conexión u otro error: se mantiene el último estado conocido.
      debugPrint('IAP checkStatus error: $e');
    }
  }

  Future<List<String>> _fetchActiveProductIds() async {
    if (Platform.isIOS) {
      return await _storeKitChannel.invokeListMethod<String>('activeProductIds') ??
          const [];
    }
    if (Platform.isAndroid) {
      final android =
          _iap.getPlatformAddition<InAppPurchaseAndroidPlatformAddition>();
      final response = await android.queryPastPurchases();
      if (response.error != null) throw response.error!;
      final ids = <String>[];
      for (final p in response.pastPurchases) {
        if (p.status != PurchaseStatus.purchased) continue;
        if (p.pendingCompletePurchase) await _iap.completePurchase(p);
        ids.add(p.productID);
      }
      return ids;
    }
    return const [];
  }

  void _applyActiveIds(List<String> ids) {
    final ours = ids.where(_ids.values.contains).toList();
    _activeProductId = ours.isEmpty ? null : ours.first;
    _isPro = ours.isNotEmpty;
    notifyListeners();
    SharedPreferences.getInstance().then((prefs) {
      prefs.setBool(_cacheKey, _isPro);
      if (_activeProductId == null) {
        prefs.remove(_cacheProductKey);
      } else {
        prefs.setString(_cacheProductKey, _activeProductId!);
      }
    });
  }

  // ─── Compra ─────────────────────────────────────────────────────────────

  /// Inicia la compra. Devuelve true si al terminar el usuario quedó PRO;
  /// false si canceló, quedó pendiente (ej. "Pedir permiso") o hubo error.
  Future<bool> purchase(StorePlan plan) async {
    if (_isPurchasing) return false;
    _isPurchasing = true;
    notifyListeners();
    try {
      final completer = Completer<bool>();
      _pendingPurchase = completer;
      _pendingProductId = plan.productId;
      final started = await _iap.buyNonConsumable(
        purchaseParam: PurchaseParam(productDetails: plan.product),
      );
      if (!started) return false;
      return await completer.future;
    } catch (e) {
      debugPrint('IAP purchase error: $e');
      return false;
    } finally {
      _pendingPurchase = null;
      _pendingProductId = null;
      _isPurchasing = false;
      notifyListeners();
    }
  }

  Future<void> _onPurchaseUpdates(List<PurchaseDetails> purchases) async {
    var refresh = false;
    for (final p in purchases) {
      final isPending = _pendingProductId == p.productID;
      switch (p.status) {
        case PurchaseStatus.pending:
          // Esperando aprobación (ej. compra pedida por un menor).
          if (isPending) _finishPending(false);
          break;
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          refresh = true;
          break;
        case PurchaseStatus.error:
          debugPrint('IAP purchase error: ${p.error}');
          if (isPending) _finishPending(false);
          break;
        case PurchaseStatus.canceled:
          if (isPending) _finishPending(false);
          break;
      }
      if (p.pendingCompletePurchase) {
        try {
          await _iap.completePurchase(p);
        } catch (e) {
          debugPrint('IAP completePurchase error: $e');
        }
      }
    }
    if (refresh) {
      await checkStatus();
      // Si la tienda aún no refleja la compra, la compra recién verificada
      // por la tienda basta para desbloquear.
      if (!_isPro &&
          purchases.any((p) =>
              p.status == PurchaseStatus.purchased &&
              _ids.values.contains(p.productID))) {
        _applyActiveIds(purchases
            .where((p) => p.status == PurchaseStatus.purchased)
            .map((p) => p.productID)
            .toList());
      }
      _finishPending(_isPro);
    }
  }

  void _finishPending(bool value) {
    final c = _pendingPurchase;
    if (c != null && !c.isCompleted) c.complete(value);
  }

  // ─── Restaurar / códigos ────────────────────────────────────────────────

  Future<bool> restorePurchases() async {
    try {
      if (Platform.isIOS) {
        // AppStore.sync(): pide iniciar sesión si hace falta.
        final ids = await _storeKitChannel.invokeListMethod<String>('sync') ??
            const <String>[];
        _applyActiveIds(ids);
      } else {
        await checkStatus();
      }
      return _isPro;
    } catch (e) {
      debugPrint('IAP restorePurchases error: $e');
      return false;
    }
  }

  /// Hoja para canjear códigos de oferta (solo iOS).
  Future<void> presentCodeRedemptionSheet() async {
    if (!Platform.isIOS) return;
    final storekit =
        _iap.getPlatformAddition<InAppPurchaseStoreKitPlatformAddition>();
    await storekit.presentCodeRedemptionSheet();
  }
}
