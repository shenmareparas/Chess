import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'monetization.dart';

enum Bonus { hint }

enum BonusResult { earned, skipped, unavailable }

class AdService {
  AdService._();

  @visibleForTesting
  AdService.withLoadedReward(RewardedAd ad) {
    _undo.ad = ad;
  }

  @visibleForTesting
  AdService.withLoadedBonus(Bonus bonus, RewardedAd ad) {
    _bonuses[bonus]!.ad = ad;
  }

  static final instance = AdService._();
  final _metrics = Monetization.instance;
  static const _test = 'ca-app-pub-3940256099942544/';
  bool get _standard =>
      _metrics.standard && (!kReleaseMode || Platform.isAndroid);
  String get _undoId {
    if (_standard) {
      return kReleaseMode
          ? Monetization.standardId
          : '${_test}${Platform.isAndroid ? '5224354917' : '1712485313'}';
    }
    if (Platform.isIOS) return '${_test}6978759866';
    return kReleaseMode
        ? 'ca-app-pub-1620835257397609/5968714376'
        : '${_test}5354046379';
  }

  String get _exitId => Platform.isIOS
      ? '${_test}4411468910'
      : kReleaseMode
          ? 'ca-app-pub-1620835257397609/9337114716'
          : '${_test}1033173712';

  bool _isInitialized = false;
  bool _isAdFree = false;
  bool _showing = false;
  bool _changingPrivacy = false;
  int _generation = 0;
  final _undo = _Slot('undo');
  final _exit = _Slot('exit');
  final _completed = _Slot('completed');
  final _bonuses = {for (final bonus in Bonus.values) bonus: _Slot(bonus.name)};
  static const _bonusIds = {
    Bonus.hint: String.fromEnvironment('HINT_REWARDED_ANDROID'),
  };
  static const _completedId =
      String.fromEnvironment('COMPLETED_INTERSTITIAL_ANDROID');

  bool _configured(String id) =>
      Platform.isAndroid &&
      RegExp(r'^ca-app-pub-1620835257397609/\d{10}$').hasMatch(id) &&
      id != _exitId &&
      id != Monetization.standardId &&
      !id.endsWith('/5186316714') &&
      !id.endsWith('/5968714376') &&
      [..._bonusIds.values, _completedId]
              .where((value) => value == id)
              .length ==
          1;

  bool supportsBonus(Bonus bonus) =>
      !kReleaseMode || _configured(_bonusIds[bonus]!);
  void preloadBonus(Bonus bonus) {
    if (supportsBonus(bonus)) _load(_bonuses[bonus]!);
  }

  Future<BonusResult> showBonus(Bonus bonus) {
    if (_isAdFree) return Future.value(BonusResult.earned);
    if (!supportsBonus(bonus)) return Future.value(BonusResult.unavailable);
    final result = Completer<BonusResult>();
    _metrics.event('bonus_accepted', {'placement': bonus.name});
    _show(_bonuses[bonus]!, () => result.complete(BonusResult.earned),
        () => result.complete(BonusResult.unavailable),
        skipped: () => result.complete(BonusResult.skipped));
    return result.future;
  }

  bool get _separateCompleted => !kReleaseMode || _configured(_completedId);
  void preloadCompleted() => _load(_separateCompleted ? _completed : _exit);
  void showCompleted(VoidCallback next) =>
      _show(_separateCompleted ? _completed : _exit, next, next);
  bool _interstitial(_Slot slot) => slot == _exit || slot == _completed;

  bool get isAdLoaded => _undo.ready;
  bool get isExitAdLoaded => _exit.ready;

  Future<void>? _initFuture;

  /// Initializes the User Messaging Platform (UMP) consent flow and Mobile Ads SDK.
  /// Must be called once in [main()] after [WidgetsFlutterBinding.ensureInitialized()].
  /// Ads are loaded lazily on demand when gameplay begins or free undos run low,
  /// avoiding thousands of wasted ad requests on app launch.
  Future<void> initialize() {
    if (_isInitialized || _isAdFree) return Future.value();
    return _initFuture ??= _doInitialize();
  }

  Future<void> _doInitialize() async {
    try {
      final params = ConsentRequestParameters();
      final completer = Completer<void>();

      ConsentInformation.instance.requestConsentInfoUpdate(
        params,
        () async {
          ConsentForm.loadAndShowConsentFormIfRequired((formError) async {
            if (formError != null) {
              if (kDebugMode) {
                debugPrint(
                  '[AdService] Consent form error: ${formError.errorCode}: ${formError.message}',
                );
              }
            }
            await _initMobileAdsIfPermitted();
            if (!completer.isCompleted) completer.complete();
          });
        },
        (formError) async {
          if (kDebugMode) {
            debugPrint(
              '[AdService] Consent info update error: ${formError.errorCode}: ${formError.message}',
            );
          }
          await _initMobileAdsIfPermitted();
          if (!completer.isCompleted) completer.complete();
        },
      );

      await completer.future;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[AdService] Consent/MobileAds initialization error: $e');
      }
    } finally {
      _initFuture = null;
    }
  }

  Future<void> _initMobileAdsIfPermitted() async {
    try {
      if (!_isAdFree && await ConsentInformation.instance.canRequestAds()) {
        await MobileAds.instance.initialize();
        _isInitialized = true;
      }
    } catch (e) {
      debugPrint('Ads unavailable: $e');
    }
  }

  Future<void> showPrivacyOptionsForm() async {
    if (_changingPrivacy) return;
    _changingPrivacy = true;
    _clear();
    try {
      final done = Completer<void>();
      ConsentForm.showPrivacyOptionsForm((_) => done.complete());
      await done.future;
    } finally {
      _changingPrivacy = false;
      _isInitialized = false;
      await _initMobileAdsIfPermitted();
    }
  }

  Future<bool> isPrivacyOptionsRequired() async {
    try {
      final status = await ConsentInformation.instance
          .getPrivacyOptionsRequirementStatus();
      return status == PrivacyOptionsRequirementStatus.required;
    } catch (_) {
      return false;
    }
  }

  void _clear() {
    _generation++;
    _undo.clear();
    _exit.clear();
    _completed.clear();
    for (final slot in _bonuses.values) {
      slot.clear();
    }
  }

  void setAdFree(bool value) {
    _isAdFree = value;
    if (value) _clear();
  }

  void preloadRewardedAd() => _load(_undo);
  void preloadExitInterstitialAd() => _load(_exit);

  Future<void> _load(_Slot slot) async {
    if (_isAdFree ||
        _changingPrivacy ||
        slot.ready ||
        slot.loading ||
        slot.retry != null ||
        (!Platform.isAndroid && !Platform.isIOS)) return;
    final generation = _generation;
    slot.clear();
    slot.loading = true;
    void failed(Object error) {
      if (generation != _generation) return;
      slot.loading = false;
      _metrics.event('chess_ad_load_failed', {
        'placement': slot.name,
        'code': error is LoadAdError ? error.code : -1
      });
      if (slot.attempts < 3) {
        slot.retry = Timer(Duration(seconds: 5 << slot.attempts++), () {
          slot.retry = null;
          _load(slot);
        });
      }
    }

    void loaded(AdWithoutView ad) {
      if (generation != _generation) {
        ad.dispose();
        return;
      }
      slot.loading = false;
      slot.attempts = 0;
      slot.ad = ad;
      slot.age.reset();
      ad.onPaidEvent =
          (_, micros, precision, currency) => _metrics.event('chess_ad_paid', {
                'placement': slot.name,
                'value': micros / 1000000,
                'currency': currency,
                'precision': precision.name,
              });
    }

    try {
      await initialize();
      if (generation != _generation) return;
      if (!_isInitialized ||
          !await ConsentInformation.instance.canRequestAds()) {
        slot.loading = false;
        return;
      }
      if (generation != _generation) return;
      const request = AdRequest();
      if (_interstitial(slot)) {
        await InterstitialAd.load(
            adUnitId:
                slot == _completed && kReleaseMode ? _completedId : _exitId,
            request: request,
            adLoadCallback: InterstitialAdLoadCallback(
                onAdLoaded: loaded, onAdFailedToLoad: failed));
      } else if (slot != _undo || _standard) {
        final id = slot == _undo
            ? _undoId
            : kReleaseMode
                ? _bonusIds[
                    _bonuses.keys.firstWhere((key) => _bonuses[key] == slot)]!
                : '${_test}${Platform.isAndroid ? '5224354917' : '1712485313'}';
        await RewardedAd.load(
            adUnitId: id,
            request: request,
            rewardedAdLoadCallback: RewardedAdLoadCallback(
                onAdLoaded: loaded, onAdFailedToLoad: failed));
      } else {
        await RewardedInterstitialAd.load(
            adUnitId: _undoId,
            request: request,
            rewardedInterstitialAdLoadCallback:
                RewardedInterstitialAdLoadCallback(
                    onAdLoaded: loaded, onAdFailedToLoad: failed));
      }
    } catch (e) {
      failed(e);
    }
  }

  void showRewardedUndoAd(
      {required VoidCallback onRewardEarned, VoidCallback? onAdNotAvailable}) {
    if (_isAdFree) {
      onRewardEarned();
      return;
    }
    _metrics.event('undo_ad_accepted');
    _show(_undo, onRewardEarned, () {
      _metrics.event('undo_fallback');
      onAdNotAvailable?.call();
    });
  }

  void showExitInterstitialAd({required VoidCallback onAdDismissed}) {
    _show(_exit, onAdDismissed, onAdDismissed);
  }

  Future<void> _show(_Slot slot, VoidCallback success, VoidCallback unavailable,
      {VoidCallback? skipped}) async {
    final ad = slot.ad;
    if (_showing || _isAdFree || !slot.ready || ad == null) {
      if (!_showing && !_interstitial(slot)) _load(slot);
      unavailable();
      return;
    }
    slot.ad = null;
    _showing = true;
    bool done = false;
    bool earned = false;
    void finish(bool failed) {
      if (done) return;
      done = true;
      _showing = false;
      ad.dispose();
      if (slot == _undo) _load(slot);
      if (failed) {
        _metrics.event('chess_ad_show_failed', {'placement': slot.name});
        unavailable();
      } else if (_interstitial(slot) || earned) {
        if (earned)
          _metrics.event(
              slot == _undo ? 'undo_reward_completed' : 'bonus_completed',
              {'placement': slot.name});
        success();
      } else {
        _metrics.event(slot == _undo ? 'undo_ad_skipped' : 'bonus_skipped',
            {'placement': slot.name});
        skipped?.call();
      }
    }

    FullScreenContentCallback<T> callbacks<T extends Ad>() =>
        FullScreenContentCallback<T>(
          onAdImpression: (_) => _metrics.impression(slot.name),
          onAdDismissedFullScreenContent: (_) => finish(false),
          onAdFailedToShowFullScreenContent: (_, error) => finish(true),
        );
    void reward(AdWithoutView _, RewardItem item) {
      earned = true;
    }

    try {
      if (ad is RewardedAd) {
        ad.fullScreenContentCallback = callbacks();
        await ad.show(onUserEarnedReward: reward);
      } else if (ad is RewardedInterstitialAd) {
        ad.fullScreenContentCallback = callbacks();
        await ad.show(onUserEarnedReward: reward);
      } else if (ad is InterstitialAd) {
        ad.fullScreenContentCallback = callbacks();
        await ad.show();
      }
    } catch (e) {
      finish(true);
    }
  }
}

class _Slot {
  _Slot(this.name);
  final String name;
  AdWithoutView? ad;
  final age = Stopwatch()..start();
  bool loading = false;
  Timer? retry;
  int attempts = 0;
  bool get ready => ad != null && age.elapsed < const Duration(minutes: 50);
  void clear() {
    retry?.cancel();
    retry = null;
    ad?.dispose();
    ad = null;
    loading = false;
  }
}
