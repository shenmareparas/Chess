import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:games_services/games_services.dart';

/// Wraps Google Play Games Services (Android).
///
/// All public methods are fire-and-forget — errors are swallowed silently so
/// a GPGS outage or unavailable service never crashes or blocks the game.
class PlayGamesService {
  PlayGamesService._();
  static final PlayGamesService instance = PlayGamesService._();

  bool get _isEnabled => !kIsWeb && Platform.isAndroid;

  // ── Achievement IDs ─────────────────────────────────────────────────────────
  static const String firstGame = 'CgkIsqidh_MPEAIQAQ';
  static const String firstWin = 'CgkIsqidh_MPEAIQAg';
  static const String beatLevel5 = 'CgkIsqidh_MPEAIQAw';
  static const String timedWin = 'CgkIsqidh_MPEAIQBA';
  static const String pawnPromotion = 'CgkIsqidh_MPEAIQBQ';
  static const String putInCheck = 'CgkIsqidh_MPEAIQBg';
  static const String play10Games = 'CgkIsqidh_MPEAIQBw';
  static const String play50Games = 'CgkIsqidh_MPEAIQCA';

  bool _signedIn = false;

  // ── Sign-in ─────────────────────────────────────────────────────────────────

  /// Call once after [runApp]. Non-blocking; silently skips if unavailable.
  Future<void> signIn() async {
    if (!_isEnabled) return;
    try {
      await GamesServices.signIn();
      _signedIn = true;
    } catch (_) {
      // Not signed in — Play Games unavailable or user declined. Continue.
    }
  }

  /// Attempts sign-in without prompting the user if they are not already signed in.
  Future<void> signInSilently() async {
    if (!_isEnabled) return;
    try {
      if (await GamesServices.isSignedIn) {
        await signIn();
      }
    } catch (_) {
      // Ignore
    }
  }

  /// Opens the native achievements UI screen. Prompts the user to sign in
  /// interactively if not currently signed in.
  Future<void> showAchievements() async {
    if (!_isEnabled) return;
    try {
      if (!_signedIn) {
        await signIn();
      }
      if (_signedIn) {
        await GamesServices.showAchievements();
      }
    } catch (_) {
      // Swallowed
    }
  }

  // ── Achievement helpers ─────────────────────────────────────────────────────

  /// Unlocks a single achievement by Android ID. Silent no-op if not signed in.
  void unlock(String androidId) {
    if (!_isEnabled || !_signedIn) return;
    GamesServices.unlock(achievement: Achievement(androidID: androidId))
        .catchError((_) => null);
  }

  // ── Game-event hooks ────────────────────────────────────────────────────────

  /// Call when a new game starts (from [AppModel.newGame]).
  Future<void> onGameStarted() async {
    unlock(firstGame);
    _incrementGamesPlayed();
  }

  /// Call when the human player wins (from [AppModel.endGame]).
  /// Passes [aiElo] and [timeLimit] to decide extra achievements.
  void onPlayerWon({required int aiElo, required int timeLimit}) {
    unlock(firstWin);
    if (aiElo >= 2000) unlock(beatLevel5);
    if (timeLimit > 0) unlock(timedWin);
  }

  /// Call when the human player promotes a pawn (from [GameController.promote]).
  void onPawnPromotion() => unlock(pawnPromotion);

  /// Call when the human player puts the opponent in check.
  void onCheckDelivered() => unlock(putInCheck);

  // ── Game counter ────────────────────────────────────────────────────────────
  // play10Games and play50Games are Incremental achievements in Play Console.
  // We increment by 1 each game using GamesServices.increment() rather than
  // unlock() — Play Games tracks the step count and auto-unlocks at 10 / 50.

  void _incrementGamesPlayed() {
    if (!_isEnabled || !_signedIn) return;
    GamesServices.increment(
      achievement: Achievement(androidID: play10Games, steps: 1),
    ).catchError((_) => null);
    GamesServices.increment(
      achievement: Achievement(androidID: play50Games, steps: 1),
    ).catchError((_) => null);
  }
}
