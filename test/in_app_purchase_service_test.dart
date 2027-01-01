import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../lib/logic/ad_service.dart';
import '../lib/logic/in_app_purchase_service.dart';
import '../lib/model/app_model.dart';
import '../lib/model/user_preferences.dart';
import '../lib/views/components/main_menu_view/remove_ads_button.dart';

class _FakeInAppPurchase implements InAppPurchase {
  final StreamController<List<PurchaseDetails>> controller =
      StreamController<List<PurchaseDetails>>.broadcast();

  bool available = true;
  bool startPurchaseResult = true;
  int queryCount = 0;
  int restoreCount = 0;
  int completeCount = 0;
  List<PurchaseDetails> restoreResponse = const [];
  ProductDetails? product = ProductDetails(
    id: InAppPurchaseService.removeAdsProductId,
    title: 'Chess Offline Pro',
    description: 'Remove all ads and unlock unlimited undos',
    price: '₹99.00',
    rawPrice: 99.0,
    currencyCode: 'INR',
  );

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => controller.stream;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<ProductDetailsResponse> queryProductDetails(
    Set<String> identifiers,
  ) async {
    queryCount++;
    return ProductDetailsResponse(
      productDetails: product != null ? [product!] : const [],
      notFoundIDs: product == null ? identifiers.toList() : const [],
    );
  }

  @override
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam}) async =>
      startPurchaseResult;

  @override
  Future<void> restorePurchases({String? applicationUserName}) async {
    restoreCount++;
    controller.add(restoreResponse);
  }

  @override
  Future<void> completePurchase(PurchaseDetails purchase) async {
    completeCount++;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  Future<void> dispose() => controller.close();
}

PurchaseDetails _makePurchase({
  required PurchaseStatus status,
  IAPError? error,
  bool pendingCompletePurchase = true,
}) {
  return PurchaseDetails(
      productID: InAppPurchaseService.removeAdsProductId,
      verificationData: PurchaseVerificationData(
        localVerificationData: 'local',
        serverVerificationData: 'server',
        source: 'google_play',
      ),
      transactionDate: '1700000000000',
      status: status,
      purchaseID: 'gpa.1234',
    )
    ..error = error
    ..pendingCompletePurchase = pendingCompletePurchase;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakeInAppPurchase fakeIap;
  late UserPreferences prefs;
  late InAppPurchaseService service;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = UserPreferences();
    await prefs.load();
    AdService.instance.setAdFree(false);
    fakeIap = _FakeInAppPurchase();
    service = InAppPurchaseService.forTesting(
      iap: fakeIap,
      platform: TargetPlatform.android,
    );
  });

  tearDown(() async {
    service.dispose();
    await fakeIap.dispose();
  });

  test('unlocks ad-free and completes purchase on purchased event', () async {
    await service.initialize(prefs);
    expect(service.isAvailable, isTrue);
    expect(service.removeAdsProduct?.price, '₹99.00');
    expect(fakeIap.restoreCount, 1); // silent Android startup sync

    final started = await service.buyRemoveAds();
    expect(started, isTrue);
    expect(service.isPurchasePending, isTrue);

    fakeIap.controller.add([_makePurchase(status: PurchaseStatus.purchased)]);
    await Future<void>.delayed(Duration.zero);

    expect(prefs.isAdFree, isTrue);
    expect(service.isPurchasePending, isFalse);
    expect(service.consumePurchaseSuccess(), isTrue);
    expect(fakeIap.completeCount, 1);
  });

  test(
    'UPI pending purchase sets pending info and unlocks when settled on resume',
    () async {
      await service.initialize(prefs);
      await service.buyRemoveAds();

      fakeIap.controller.add([
        _makePurchase(
          status: PurchaseStatus.pending,
          pendingCompletePurchase: false,
        ),
      ]);
      await Future<void>.delayed(Duration.zero);

      expect(prefs.isAdFree, isFalse);
      expect(service.isPurchasePending, isTrue);
      expect(service.consumePurchaseInfo(), contains('pending confirmation'));
      expect(fakeIap.completeCount, 0);

      // Simulate user completing UPI payment in another app and returning
      fakeIap.restoreResponse = [
        _makePurchase(status: PurchaseStatus.purchased),
      ];
      await service.syncPendingPurchases();
      await Future<void>.delayed(Duration.zero);

      expect(prefs.isAdFree, isTrue);
      expect(service.isPurchasePending, isFalse);
      expect(fakeIap.completeCount, 1);
    },
  );

  test('canceled checkout keeps ads enabled and allows another attempt', () async {
    await service.initialize(prefs);
    await service.buyRemoveAds();
    fakeIap.controller.add([
      _makePurchase(status: PurchaseStatus.canceled, pendingCompletePurchase: false),
    ]);
    await Future<void>.delayed(Duration.zero);
    expect(prefs.isAdFree, isFalse);
    expect(service.isPurchasePending, isFalse);
    expect(service.consumePurchaseSuccess(), isFalse);
    expect(await service.buyRemoveAds(), isTrue);
  });

  test('itemAlreadyOwned error triggers restore and unlocks ad-free', () async {
    await service.initialize(prefs);
    await service.buyRemoveAds();

    fakeIap.restoreResponse = [_makePurchase(status: PurchaseStatus.restored)];
    fakeIap.controller.add([
      _makePurchase(
        status: PurchaseStatus.error,
        error: IAPError(
          source: 'google_play',
          code: 'purchase_error',
          message: 'BillingResponse.itemAlreadyOwned',
        ),
        pendingCompletePurchase: false,
      ),
    ]);
    await Future<void>.delayed(const Duration(milliseconds: 10));

    expect(prefs.isAdFree, isTrue);
    expect(service.consumePurchaseError(), isNull);
    expect(service.consumePurchaseInfo(), 'Chess Offline Pro restored!');
    expect(service.isPurchasePending, isFalse);
  });

  test('recovers when store becomes available after offline launch', () async {
    fakeIap.available = false;
    await service.initialize(prefs);
    expect(service.isAvailable, isFalse);
    expect(service.removeAdsProduct, isNull);

    // Network returns before user taps Buy
    fakeIap.available = true;
    final started = await service.buyRemoveAds();

    expect(started, isTrue);
    expect(service.isAvailable, isTrue);
    expect(service.removeAdsProduct, isNotNull);
  });

  test(
    'manual restore with no purchases clears pending and reports info',
    () async {
      await service.initialize(prefs);
      fakeIap.restoreResponse = const [];

      await service.restorePurchases();
      await Future<void>.delayed(Duration.zero);

      expect(service.isPurchasePending, isFalse);
      expect(service.consumePurchaseError(), isNull);
      expect(service.consumePurchaseInfo(), 'No previous purchases found.');
    },
  );

  test('iOS startup does not silently call restorePurchases', () async {
    final iosService = InAppPurchaseService.forTesting(
      iap: fakeIap,
      platform: TargetPlatform.iOS,
    );
    await iosService.initialize(prefs);
    expect(fakeIap.restoreCount, 0);
    iosService.dispose();
  });

  testWidgets('RemoveAdsButton dialog shows Restore Purchase action', (
    tester,
  ) async {
    final appModel = AppModel(prefs: prefs);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('org.lichess/sound_effect'),
      (_) async => null,
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<AppModel>(
        create: (_) => appModel,
        child: CupertinoApp(home: Center(child: RemoveAdsButton(appModel))),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Remove Ads'), findsOneWidget);
    await tester.tap(find.byType(RemoveAdsButton));
    await tester.pumpAndSettle();

    expect(find.text('Chess Offline Pro'), findsOneWidget);
    expect(find.text('Restore Purchase'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Chess Offline Pro'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
