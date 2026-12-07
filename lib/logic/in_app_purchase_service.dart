import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../model/user_preferences.dart';
import 'ad_service.dart';

/// Singleton service managing Google Play & App Store In-App Purchases (IAP).
/// Handles querying product details, initiating non-consumable purchases,
/// restoring previous purchases, and updating local preferences.
class InAppPurchaseService {
  InAppPurchaseService._();

  static final InAppPurchaseService instance = InAppPurchaseService._();

  static const String removeAdsProductId = 'remove_ads';
  static const Set<String> _productIds = {removeAdsProductId};

  InAppPurchase get _iap => InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _subscription;

  UserPreferences? _prefs;

  bool _isAvailable = false;
  bool get isAvailable => _isAvailable;

  ProductDetails? _removeAdsProduct;
  ProductDetails? get removeAdsProduct => _removeAdsProduct;

  bool _isPurchasePending = false;
  bool get isPurchasePending => _isPurchasePending;

  String? _lastPurchaseError;
  bool _justPurchasedAdFree = false;

  /// Returns and clears the most recent purchase error message, if any.
  String? consumePurchaseError() {
    final error = _lastPurchaseError;
    _lastPurchaseError = null;
    return error;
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

  /// Initializes the purchase stream listener and loads product metadata.
  Future<void> initialize(UserPreferences prefs) async {
    _prefs = prefs;

    // Sync current pref status with AdService
    AdService.instance.setAdFree(prefs.isAdFree);

    try {
      _isAvailable = await _iap.isAvailable();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[InAppPurchaseService] isAvailable check failed: $e');
      }
      _isAvailable = false;
    }

    // Always listen to purchase updates
    _subscription?.cancel();
    _subscription = _iap.purchaseStream.listen(
      _onPurchaseDetailsUpdated,
      onDone: () => _subscription?.cancel(),
      onError: (error) {
        if (kDebugMode) {
          debugPrint('[InAppPurchaseService] Purchase stream error: $error');
        }
        _isPurchasePending = false;
        _lastPurchaseError = 'Purchase failed. Please try again.';
        purchaseStateNotifier.value = !purchaseStateNotifier.value;
      },
    );

    if (_isAvailable) {
      await loadProducts();
    }
  }

  /// Queries the store for product details (e.g. localized price and title).
  Future<void> loadProducts() async {
    if (!_isAvailable) return;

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
      purchaseStateNotifier.value = !purchaseStateNotifier.value;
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
    _lastPurchaseError = null;

    if (_removeAdsProduct == null) {
      await loadProducts();
    }

    if (_removeAdsProduct == null) {
      if (kDebugMode) {
        debugPrint('[InAppPurchaseService] remove_ads product not found');
      }
      _lastPurchaseError = 'Store product unavailable. Please try again later.';
      purchaseStateNotifier.value = !purchaseStateNotifier.value;
      return false;
    }

    final PurchaseParam purchaseParam = PurchaseParam(
      productDetails: _removeAdsProduct!,
    );

    _isPurchasePending = true;
    purchaseStateNotifier.value = !purchaseStateNotifier.value;

    try {
      final bool started = await _iap.buyNonConsumable(
        purchaseParam: purchaseParam,
      );
      if (!started) {
        _isPurchasePending = false;
        _lastPurchaseError = 'Could not start purchase. Please try again.';
        purchaseStateNotifier.value = !purchaseStateNotifier.value;
      }
      return started;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[InAppPurchaseService] buyNonConsumable exception: $e');
      }
      _isPurchasePending = false;
      _lastPurchaseError = 'Purchase failed. Please try again.';
      purchaseStateNotifier.value = !purchaseStateNotifier.value;
      return false;
    }
  }

  /// Restores previous non-consumable purchases made on this store account.
  Future<void> restorePurchases() async {
    if (!_isAvailable) return;
    _lastPurchaseError = null;
    _isPurchasePending = true;
    purchaseStateNotifier.value = !purchaseStateNotifier.value;

    try {
      await _iap.restorePurchases();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[InAppPurchaseService] restorePurchases exception: $e');
      }
      _isPurchasePending = false;
      _lastPurchaseError = 'Could not restore purchases. Please try again.';
      purchaseStateNotifier.value = !purchaseStateNotifier.value;
    }
  }

  /// Handles stream updates for purchases.
  Future<void> _onPurchaseDetailsUpdated(
    List<PurchaseDetails> purchaseDetailsList,
  ) async {
    if (purchaseDetailsList.isEmpty) {
      _isPurchasePending = false;
      purchaseStateNotifier.value = !purchaseStateNotifier.value;
      return;
    }

    for (final purchaseDetails in purchaseDetailsList) {
      if (purchaseDetails.productID == removeAdsProductId) {
        if (purchaseDetails.status == PurchaseStatus.pending) {
          _isPurchasePending = true;
        } else {
          _isPurchasePending = false;

          if (purchaseDetails.status == PurchaseStatus.purchased ||
              purchaseDetails.status == PurchaseStatus.restored) {
            // Unlock ad-free & unlimited undos
            _lastPurchaseError = null;
            await _unlockAdFree();
          } else if (purchaseDetails.status == PurchaseStatus.error) {
            if (kDebugMode) {
              debugPrint(
                '[InAppPurchaseService] Purchase error: ${purchaseDetails.error}',
              );
            }
            final detailMsg = purchaseDetails.error?.message.trim();
            _lastPurchaseError = (detailMsg != null && detailMsg.isNotEmpty)
                ? 'Purchase failed: $detailMsg'
                : 'Purchase failed. Please try again.';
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
                debugPrint(
                  '[InAppPurchaseService] completePurchase exception: $e',
                );
              }
            }
          }
        }
      }
    }
    purchaseStateNotifier.value = !purchaseStateNotifier.value;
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

  void dispose() {
    _subscription?.cancel();
    _subscription = null;
    purchaseStateNotifier.dispose();
  }
}
