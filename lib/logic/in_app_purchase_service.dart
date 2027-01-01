import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../model/user_preferences.dart';
import 'ad_service.dart';
import 'monetization.dart';

/// Singleton service managing Google Play & App Store In-App Purchases (IAP).
/// Handles querying product details, initiating non-consumable purchases,
/// restoring previous purchases, and updating local preferences.
class InAppPurchaseService {
  InAppPurchaseService._({
    InAppPurchase? iapOverride,
    TargetPlatform? platformOverride,
  })  : _iapOverride = iapOverride,
        _platformOverride = platformOverride;

  static final InAppPurchaseService instance = InAppPurchaseService._();

  @visibleForTesting
  factory InAppPurchaseService.forTesting({
    required InAppPurchase iap,
    TargetPlatform platform = TargetPlatform.android,
  }) {
    return InAppPurchaseService._(iapOverride: iap, platformOverride: platform);
  }

  static const String removeAdsProductId = 'remove_ads';
  static const Set<String> _productIds = {removeAdsProductId};

  final InAppPurchase? _iapOverride;
  final TargetPlatform? _platformOverride;

  InAppPurchase get _iap => _iapOverride ?? InAppPurchase.instance;
  TargetPlatform get _platform => _platformOverride ?? defaultTargetPlatform;

  StreamSubscription<List<PurchaseDetails>>? _subscription;

  UserPreferences? _prefs;

  bool _isAvailable = false;
  bool get isAvailable => _isAvailable;

  ProductDetails? _removeAdsProduct;
  ProductDetails? get removeAdsProduct => _removeAdsProduct;

  bool _isPurchasePending = false;
  bool get isPurchasePending => _isPurchasePending;

  bool _isManualRestoreInFlight = false;
  bool _isSyncInFlight = false;

  String? _lastPurchaseError;
  String? _lastPurchaseInfo;
  bool _justPurchasedAdFree = false;

  /// Returns and clears the most recent purchase error message, if any.
  String? consumePurchaseError() {
    final error = _lastPurchaseError;
    _lastPurchaseError = null;
    return error;
  }

  /// Returns and clears the most recent informational purchase message, if any.
  String? consumePurchaseInfo() {
    final info = _lastPurchaseInfo;
    _lastPurchaseInfo = null;
    return info;
  }

  /// Returns and clears whether the Remove Ads pack was just unlocked.
  bool consumePurchaseSuccess() {
    final success = _justPurchasedAdFree;
    _justPurchasedAdFree = false;
    return success;
  }

  /// Debug-only helper to simulate a fresh Remove Ads purchase.
  void debugMarkPurchaseSuccess() {
    if (!kDebugMode) return;
    _justPurchasedAdFree = true;
  }

  /// Notifier to let listeners (e.g. Settings UI) update when products/statuses change.
  final ValueNotifier<bool> purchaseStateNotifier = ValueNotifier<bool>(false);

  void _notifyStateChanged() {
    purchaseStateNotifier.value = !purchaseStateNotifier.value;
  }

  Future<bool> _ensureAvailable() async {
    if (_isAvailable) return true;
    try {
      _isAvailable = await _iap.isAvailable();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[InAppPurchaseService] isAvailable check failed: $e');
      }
      _isAvailable = false;
    }
    return _isAvailable;
  }

  /// Initializes the purchase stream listener, loads product metadata,
  /// and on Android silently reconciles owned purchases if not yet ad-free.
  Future<void> initialize(UserPreferences prefs) async {
    _prefs = prefs;

    // Sync current pref status with AdService
    AdService.instance.setAdFree(prefs.isAdFree);

    // Always listen to purchase updates
    await _subscription?.cancel();
    _subscription = _iap.purchaseStream.listen(
      _onPurchaseDetailsUpdated,
      onDone: () => _subscription?.cancel(),
      onError: (error) {
        if (kDebugMode) {
          debugPrint('[InAppPurchaseService] Purchase stream error: $error');
        }
        final wasSilentSync = _isSyncInFlight && !_isManualRestoreInFlight;
        _isPurchasePending = false;
        _isManualRestoreInFlight = false;
        _isSyncInFlight = false;
        if (!wasSilentSync) {
          _lastPurchaseError = 'Purchase failed. Please try again.';
        }
        _notifyStateChanged();
      },
    );

    if (await _ensureAvailable()) {
      await loadProducts();
      // On Android, Play Billing silently queries locally cached/store purchases
      // without prompting the user, recovering delayed UPI/prior purchases
      // and revoking refunded/removed entitlements.
      if (_platform == TargetPlatform.android) {
        await syncPendingPurchases();
      }
    }
  }

  /// Queries the store for product details (e.g. localized price and title).
  Future<void> loadProducts() async {
    if (!await _ensureAvailable()) return;

    try {
      final ProductDetailsResponse response = await _iap.queryProductDetails(
        _productIds,
      );

      if (response.error != null) {
        if (kDebugMode) {
          debugPrint(
            '[InAppPurchaseService] queryProductDetails error: ${response.error}',
          );
        }
      }

      for (final product in response.productDetails) {
        if (product.id == removeAdsProductId) {
          _removeAdsProduct = product;
        }
      }
      _notifyStateChanged();
    } catch (e) {
      if (kDebugMode) {
        debugPrint(
          '[InAppPurchaseService] Failed to query product details: $e',
        );
      }
    }
  }

  /// Launches the native store flow to buy Remove Ads (non-consumable).
  Future<bool> buyRemoveAds() async {
    if (_isPurchasePending || _prefs?.isAdFree == true) return false;
    Monetization.instance.event('premium_checkout');
    _lastPurchaseError = null;
    _lastPurchaseInfo = null;

    if (_removeAdsProduct == null) {
      await loadProducts();
    }

    if (_removeAdsProduct == null) {
      if (kDebugMode) {
        debugPrint('[InAppPurchaseService] remove_ads product not found');
      }
      _lastPurchaseError =
          'Store product unavailable. Check your connection and try again.';
      _notifyStateChanged();
      return false;
    }

    final PurchaseParam purchaseParam = PurchaseParam(
      productDetails: _removeAdsProduct!,
    );

    _isPurchasePending = true;
    _notifyStateChanged();

    try {
      final bool started = await _iap.buyNonConsumable(
        purchaseParam: purchaseParam,
      );
      if (!started) {
        _isPurchasePending = false;
        _lastPurchaseError = 'Could not start purchase. Please try again.';
        _notifyStateChanged();
      }
      return started;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[InAppPurchaseService] buyNonConsumable exception: $e');
      }
      _isPurchasePending = false;
      _lastPurchaseError = 'Purchase failed. Please try again.';
      _notifyStateChanged();
      return false;
    }
  }

  /// Restores previous non-consumable purchases made on this store account.
  Future<void> restorePurchases() async {
    _lastPurchaseError = null;
    _lastPurchaseInfo = null;

    if (!await _ensureAvailable()) {
      _isPurchasePending = false;
      _lastPurchaseError =
          'Store unavailable. Please check your connection and try again.';
      _notifyStateChanged();
      return;
    }

    if (_prefs?.isAdFree == true) {
      _isPurchasePending = false;
      _lastPurchaseInfo = 'Chess Offline Pro is already active.';
      _notifyStateChanged();
      return;
    }

    _isManualRestoreInFlight = true;
    _isSyncInFlight = true;
    _isPurchasePending = true;
    _notifyStateChanged();

    try {
      await _iap.restorePurchases();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[InAppPurchaseService] restorePurchases exception: $e');
      }
      _isPurchasePending = false;
      _isManualRestoreInFlight = false;
      _isSyncInFlight = false;
      _lastPurchaseError = 'Could not restore purchases. Please try again.';
      _notifyStateChanged();
    }
  }

  /// Silently checks Google Play for completed, pending, or revoked purchases
  /// (e.g. on Android startup or when returning from an external UPI payment app).
  Future<void> syncPendingPurchases() async {
    if (_platform != TargetPlatform.android) {
      return;
    }
    if (_isSyncInFlight) return;
    if (!await _ensureAvailable()) return;

    _isSyncInFlight = true;
    try {
      await _iap.restorePurchases();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[InAppPurchaseService] syncPendingPurchases exception: $e');
      }
      _isSyncInFlight = false;
    }
  }

  /// Reconciles pending Android purchases after returning from a payment app
  /// (such as GPay/PhonePe/Paytm during a UPI flow).
  void syncOnAppResume() {
    if (_platform != TargetPlatform.android) return;
    if (!_isPurchasePending || _prefs?.isAdFree == true) return;
    Future.delayed(const Duration(milliseconds: 500), () {
      if (_isPurchasePending && _prefs?.isAdFree != true) {
        unawaited(syncPendingPurchases());
      }
    });
  }

  /// Clears a stuck local pending flag so the user can retry checkout.
  void clearPendingState() {
    if (!_isPurchasePending) return;
    _isPurchasePending = false;
    _isManualRestoreInFlight = false;
    _isSyncInFlight = false;
    _notifyStateChanged();
  }

  bool _isAlreadyOwnedError(IAPError? error) {
    if (error == null) return false;
    final code = error.code.toLowerCase();
    final msg = error.message.toLowerCase();
    return code.contains('already') ||
        msg.contains('alreadyowned') ||
        msg.contains('already own') ||
        msg.contains('item_already_owned');
  }

  /// Handles stream updates for purchases.
  Future<void> _onPurchaseDetailsUpdated(
    List<PurchaseDetails> purchaseDetailsList,
  ) async {
    final wasManualRestore = _isManualRestoreInFlight;
    final wasSilentSync = _isSyncInFlight && !wasManualRestore;
    _isManualRestoreInFlight = false;
    _isSyncInFlight = false;

    if (purchaseDetailsList.isEmpty) {
      _isPurchasePending = false;
      if (wasSilentSync && _prefs?.isAdFree == true) {
        await _revokeAdFree();
      }
      if (wasManualRestore) {
        _lastPurchaseInfo = 'No previous purchases found.';
      }
      _notifyStateChanged();
      return;
    }

    var unlockedInBatch = false;
    var pendingInBatch = false;
    var erroredInBatch = false;
    var alreadyOwnedTriggered = false;

    for (final purchaseDetails in purchaseDetailsList) {
      if (purchaseDetails.productID != removeAdsProductId) continue;

      if (purchaseDetails.status == PurchaseStatus.pending) {
        pendingInBatch = true;
        _isPurchasePending = true;
        if (!wasSilentSync) {
          _lastPurchaseInfo =
              'Payment is pending confirmation. It will unlock automatically once approved.';
        }
        continue;
      }

      if (purchaseDetails.status == PurchaseStatus.purchased ||
          purchaseDetails.status == PurchaseStatus.restored) {
        _lastPurchaseError = null;
        final wasAdFree = _prefs?.isAdFree ?? false;
        await _unlockAdFree();
        if (!wasAdFree && purchaseDetails.status == PurchaseStatus.purchased) {
          Monetization.instance.event('premium_unlocked');
        }
        unlockedInBatch = true;
        if (wasManualRestore && !wasAdFree) {
          _lastPurchaseInfo = 'Chess Offline Pro restored!';
        }
      } else if (purchaseDetails.status == PurchaseStatus.error) {
        if (kDebugMode) {
          debugPrint(
            '[InAppPurchaseService] Purchase error: ${purchaseDetails.error}',
          );
        }
        if (_isAlreadyOwnedError(purchaseDetails.error)) {
          alreadyOwnedTriggered = true;
        } else {
          erroredInBatch = true;
          final detailMsg = purchaseDetails.error?.message.trim();
          _lastPurchaseError = (detailMsg != null && detailMsg.isNotEmpty)
              ? 'Purchase failed: $detailMsg'
              : 'Purchase failed. Please try again.';
        }
      } else if (purchaseDetails.status == PurchaseStatus.canceled) {
        if (kDebugMode) {
          debugPrint('[InAppPurchaseService] Purchase canceled');
        }
      }

      // Complete transaction with store so it's not redelivered repeatedly
      if (purchaseDetails.pendingCompletePurchase) {
        try {
          await _iap.completePurchase(purchaseDetails);
        } catch (e) {
          if (kDebugMode) {
            debugPrint('[InAppPurchaseService] completePurchase exception: $e');
          }
        }
      }
    }

    if (!pendingInBatch) {
      _isPurchasePending = false;
    }

    if (alreadyOwnedTriggered && !unlockedInBatch && !wasManualRestore) {
      await restorePurchases();
      return;
    }

    if (wasSilentSync &&
        !unlockedInBatch &&
        !pendingInBatch &&
        !erroredInBatch &&
        _prefs?.isAdFree == true) {
      await _revokeAdFree();
    }

    if (wasManualRestore &&
        !unlockedInBatch &&
        !pendingInBatch &&
        !erroredInBatch) {
      _lastPurchaseInfo = 'No previous purchases found.';
    }

    _notifyStateChanged();
  }

  Future<void> _unlockAdFree() async {
    final wasAdFree = _prefs?.isAdFree ?? false;
    if (_prefs != null) {
      await _prefs!.setIsAdFree(true);
    }
    AdService.instance.setAdFree(true);
    if (!wasAdFree) {
      _justPurchasedAdFree = true;
    }
  }

  Future<void> _revokeAdFree() async {
    if (_prefs != null) {
      await _prefs!.setIsAdFree(false);
    }
    AdService.instance.setAdFree(false);
  }

  void dispose() {
    _subscription?.cancel();
    _subscription = null;
    purchaseStateNotifier.dispose();
  }
}
