import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../lib/logic/ad_service.dart';
import '../lib/model/app_model.dart';

class _DisplayError extends AdError {
  _DisplayError() : super(1, 'test', 'failed to show');
}

class _Reward extends Fake implements RewardedAd {
  _Reward(this.outcome);
  final String outcome;
  int disposals = 0;

  @override
  FullScreenContentCallback<RewardedAd>? fullScreenContentCallback;

  @override
  Future<void> dispose() async {
    disposals++;
  }

  @override
  Future<void> show({
    required OnUserEarnedRewardCallback onUserEarnedReward,
  }) async {
    final events = fullScreenContentCallback!;
    if (outcome == 'exception') throw StateError('display unavailable');
    if (outcome == 'failed') {
      events.onAdFailedToShowFullScreenContent!(this, _DisplayError());
    }
    if (outcome == 'earned') onUserEarnedReward(this, RewardItem(1, 'Undo'));
    events.onAdDismissedFullScreenContent!(this);
    events.onAdDismissedFullScreenContent!(this);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final bonus in Bonus.values) {
    for (final outcome in ['skipped', 'failed', 'earned']) {
      test('$bonus grants access only after completion ($outcome)', () async {
        final ad = _Reward(outcome);
        final service = AdService.withLoadedBonus(bonus, ad);
        final result = await service.showBonus(bonus);
        expect(
            result,
            switch (outcome) {
              'earned' => BonusResult.earned,
              'skipped' => BonusResult.skipped,
              _ => BonusResult.unavailable,
            });
        expect(ad.disposals, 1);
      });
    }
  }
  for (final outcome in ['skipped', 'failed', 'exception', 'earned']) {
    test('rewarded display $outcome resolves at most once', () async {
      final ad = _Reward(outcome);
      final service = AdService.withLoadedReward(ad);
      int earned = 0, fallback = 0;
      service.showRewardedUndoAd(
        onRewardEarned: () => earned++,
        onAdNotAvailable: () => fallback++,
      );
      await Future<void>.delayed(Duration.zero);
      expect(earned, outcome == 'earned' ? 1 : 0);
      expect(fallback, ['failed', 'exception'].contains(outcome) ? 1 : 0);
      expect(ad.disposals, 1);
      expect(service.isAdLoaded, isFalse);
    });
  }

  test(
    'unavailable inventory gives exactly one playable offline credit',
    () async {
      SharedPreferences.setMockInitialValues({});
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        const MethodChannel('org.lichess/sound_effect'),
        (_) async => null,
      );
      final model = AppModel();
      model.decrementUndo();
      expect(model.availableUndos, 0);
      int fallback = 0;
      model.requestRewardedUndo(
        onRewardEarned: () => fail('no impression'),
        onAdNotAvailable: () => fallback++,
      );
      expect(fallback, 1);
      expect(model.availableUndos, 1);
      model.decrementUndo();
      expect(model.availableUndos, 0);
      model.dispose();
      await Future<void>.delayed(Duration.zero);
    },
  );

  test('premium discards a loaded reward and exits without waiting', () {
    final ad = _Reward('earned');
    final service = AdService.withLoadedReward(ad);
    service.setAdFree(true);
    expect(ad.disposals, 1);
    expect(service.isAdLoaded, isFalse);
    int exits = 0;
    service.showExitInterstitialAd(onAdDismissed: () => exits++);
    expect(exits, 1);
  });
}
