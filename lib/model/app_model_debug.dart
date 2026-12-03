part of 'app_model.dart';

/// Debug-only dashboard helpers for [AppModel] (used by [DevTab]).
extension AppModelDebug on AppModel {
  bool get isRewardedAdLoaded => kDebugMode && AdService.instance.isAdLoaded;

  bool get isExitAdLoaded => kDebugMode && AdService.instance.isExitAdLoaded;

  bool get isStockfishReady => kDebugMode && StockfishService.instance.isReady;

  Future<void> debugSetAdFree(bool value) async {
    if (!kDebugMode) return;
    await prefs.setIsAdFree(value);
    AdService.instance.setAdFree(value);
    update();
  }

  void debugPreloadRewardedAd() {
    if (!kDebugMode) return;
    AdService.instance.preloadRewardedAd();
    update();
  }

  void debugPreloadExitAd() {
    if (!kDebugMode) return;
    AdService.instance.preloadExitInterstitialAd();
    update();
  }

  void debugAddFreeUndos(int count) {
    if (!kDebugMode) return;
    _availableUndos += count;
    update();
  }

  void debugResetUndos() {
    if (!kDebugMode) return;
    _availableUndos = 0;
    update();
  }

  Future<void> debugClearSavedGame() async {
    if (!kDebugMode) return;
    await GameStateStorage.clearGameState();
    await refreshHasSavedGame();
  }

  void debugForceEndGame({required bool draw, Player? winner}) {
    if (!kDebugMode || gameController == null || gameOver) return;
    endGame(winner: draw ? null : (winner ?? Player.player1), stalemate: draw);
  }

  Future<void> debugTriggerRatingPrompt() async {
    if (!kDebugMode) return;
    await prefs.setHasRatedApp(false);
    await RatingService.instance.showRatingPrompt(
      prefs: prefs,
      onComplete: () {},
    );
  }

  Future<void> debugCheckInAppUpdate() async {
    if (!kDebugMode) return;
    await InAppUpdateService.instance.checkForUpdate();
  }

  Future<int> debugGetRecommendedReminderHour() async {
    if (!kDebugMode) return 0;
    return NotificationService.instance.getRecommendedReminderHour();
  }

  Future<void> debugScheduleDailyReminder() async {
    if (!kDebugMode) return;
    await NotificationService.instance.scheduleAdaptiveDailyReminder();
  }

  Future<bool> debugSendTestNotificationNow() async {
    if (!kDebugMode) return false;
    return NotificationService.instance.showTestNotificationNow();
  }

  Future<void> debugCancelDailyReminder() async {
    if (!kDebugMode) return;
    await NotificationService.instance.cancelDailyReminder();
  }

  void debugPlaySound(String key) {
    if (!kDebugMode) return;
    audio.playSoundByKey(key);
  }
}
