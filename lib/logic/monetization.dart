import 'dart:math';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Monetization {
  static final instance = Monetization();
  static const standardId = String.fromEnvironment('UNDO_REWARDED_ANDROID');
  static const defaultPercent = int.fromEnvironment('UNDO_STANDARD_PERCENT');
  static const defaults = {
    'undo_standard_percent': defaultPercent,
    'exit_cooldown_seconds': 120,
    'exit_min_seconds': 30,
    'exit_min_moves': 6,
  };
  final _values = Map.of(defaults);
  static const analyticsAvailable = bool.fromEnvironment('ENABLE_FIREBASE') &&
      bool.fromEnvironment('ENABLE_ANALYTICS');
  static const _optInKey = 'analytics_opt_in_v1';
  bool get analyticsEnabled =>
      analyticsAvailable && (_prefs?.getBool(_optInKey) ?? false);
  FirebaseAnalytics? _analytics;
  Future<void>? _initialization;

  Future<void> _applyAnalytics(bool enabled) async {
    _analytics = null;
    final sdk = FirebaseAnalytics.instance;
    await sdk.setAnalyticsCollectionEnabled(false);
    await sdk.setConsent(
      analyticsStorageConsentGranted: enabled,
      adStorageConsentGranted: false,
      adUserDataConsentGranted: false,
      adPersonalizationSignalsConsentGranted: false,
    );
    if (enabled) {
      await sdk.setAnalyticsCollectionEnabled(true);
      _analytics = sdk;
    }
  }

  Future<void> setAnalyticsEnabled(bool enabled) async {
    if (!analyticsAvailable) return;
    await _initialize();
    if (!enabled) _analytics = null;
    if (await _prefs?.setBool(_optInKey, enabled) != true) {
      throw StateError('Unable to save analytics preference');
    }
    try {
      await _applyAnalytics(enabled);
    } catch (_) {
      await _prefs?.setBool(_optInKey, false);
      await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(false);
      rethrow;
    }
  }

  SharedPreferences? _prefs;
  int _bucket = 100;
  int _lastAd = 0;
  bool get standard => useStandard(
      _bucket,
      _values['undo_standard_percent']!,
      !kReleaseMode ||
          (defaultTargetPlatform == TargetPlatform.android &&
              RegExp(r'^ca-app-pub-1620835257397609/\d{10}$')
                  .hasMatch(standardId) &&
              !standardId.endsWith('/5968714376') &&
              !standardId.endsWith('/9337114716')));
  static bool useStandard(int bucket, int percent, bool available) =>
      available && bucket >= 0 && bucket < percent.clamp(0, 100);
  String get variant => standard ? 'standard' : 'interstitial';

  Future<void> load() async {
    final prefs = _prefs = await SharedPreferences.getInstance();
    _bucket = prefs.getInt('undo_bucket') ?? Random().nextInt(100);
    await prefs.setInt('undo_bucket', _bucket);
    _lastAd = prefs.getInt('last_fullscreen_ms') ?? 0;
    for (final key in defaults.keys) {
      _values[key] = prefs.getInt('rc_$key') ?? defaults[key]!;
    }
  }

  Future<void> _initialize() => _initialization ??= _initializeSdk();

  Future<void> _initializeSdk() async {
    try {
      await Firebase.initializeApp(
          options: const FirebaseOptions(
        apiKey: String.fromEnvironment('FIREBASE_API_KEY'),
        appId: String.fromEnvironment('FIREBASE_APP_ID'),
        messagingSenderId: String.fromEnvironment('FIREBASE_SENDER_ID'),
        projectId: String.fromEnvironment('FIREBASE_PROJECT_ID'),
      ));
      await _applyAnalytics(analyticsEnabled);
    } catch (_) {
      _initialization = null;
      rethrow;
    }
  }

  // Keep the current session stable even when a fetch finishes during play.
  Future<void> startFirebase() async {
    if (!const bool.fromEnvironment('ENABLE_FIREBASE')) return;
    try {
      await _initialize();
      final config = FirebaseRemoteConfig.instance;
      await config.setDefaults(defaults);
      await config.fetchAndActivate();
      for (final key in defaults.keys) {
        await _prefs?.setInt('rc_$key', config.getInt(key));
      }
    } catch (e) {
      debugPrint('Firebase unavailable: $e');
    }
  }

  Future<void> event(String name, [Map<String, Object> data = const {}]) async {
    try {
      await _analytics?.logEvent(
          name: name, parameters: {'undo_variant': variant, ...data});
    } catch (e) {
      debugPrint('Analytics unavailable: $e');
    }
  }

  void impression(String placement) {
    _lastAd = DateTime.now().millisecondsSinceEpoch;
    _prefs?.setInt('last_fullscreen_ms', _lastAd);
    event('chess_ad_shown', {'placement': placement});
  }

  bool beginGame() {
    final first = _prefs?.getBool('started_chess') != true;
    _prefs?.setBool('started_chess', true);
    event('game_started');
    return first;
  }

  bool eligible(
      {required bool first,
      required int moves,
      required Duration elapsed,
      int? nowMs}) {
    final since = (nowMs ?? DateTime.now().millisecondsSinceEpoch) - _lastAd;
    return !first &&
        moves >= _values['exit_min_moves']!.clamp(2, 200) &&
        elapsed.inSeconds >= _values['exit_min_seconds']!.clamp(10, 3600) &&
        (_lastAd == 0 ||
            since >= _values['exit_cooldown_seconds']!.clamp(60, 86400) * 1000);
  }
}
