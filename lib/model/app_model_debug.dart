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
    if (value) {
      InAppPurchaseService.instance.debugMarkPurchaseSuccess();
    }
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

  static const List<
    ({String id, String title, String subtitle, List<String> moves})
  >
  debugPuzzlePresets = [
    (
      id: 'opera_game',
      title: 'Opera Game (Morphy)',
      subtitle: 'Heavy tactical battle — 11 captured pieces',
      moves: [
        'e2e4',
        'e7e5',
        'g1f3',
        'd7d6',
        'd2d4',
        'c8g4',
        'd4e5',
        'g4f3',
        'd1f3',
        'd6e5',
        'f1c4',
        'g8f6',
        'f3b3',
        'd8e7',
        'b1c3',
        'c7c6',
        'c1g5',
        'b7b5',
        'c3b5',
        'c6b5',
        'c4b5',
        'b8d7',
        'e1a1',
        'a8d8',
        'd1d7',
        'd8d7',
        'h1d1',
        'e7e6',
        'b5d7',
        'f6d7',
      ],
    ),
    (
      id: 'immortal_game',
      title: 'Immortal Game (1851)',
      subtitle: 'Wild mutual sacrifices — 10 captured pieces',
      moves: [
        'e2e4',
        'e7e5',
        'f2f4',
        'e5f4',
        'f1c4',
        'd8h4',
        'e1f1',
        'b7b5',
        'c4b5',
        'g8f6',
        'g1f3',
        'h4h6',
        'd2d3',
        'f6h5',
        'f3h4',
        'h6g5',
        'h4f5',
        'c7c6',
        'g2g4',
        'h5f6',
        'h1g1',
        'c6b5',
        'h2h4',
        'g5g6',
        'h4h5',
        'g6g5',
        'd1f3',
        'f6g8',
        'c1f4',
        'g5f6',
        'b1c3',
        'f8c5',
        'c3d5',
        'f6b2',
        'f4d6',
        'c5g1',
        'e4e5',
        'b2a1',
        'f1e2',
        'b8a6',
        'f5g7',
        'e8d8',
        'f3f6',
        'g8f6',
      ],
    ),
    (
      id: 'evergreen_game',
      title: 'Evergreen Game (1852)',
      subtitle: 'Open king hunt — 11 captured pieces',
      moves: [
        'e2e4',
        'e7e5',
        'g1f3',
        'b8c6',
        'f1c4',
        'f8c5',
        'b2b4',
        'c5b4',
        'c2c3',
        'b4a5',
        'd2d4',
        'e5d4',
        'e1h1',
        'd4d3',
        'd1b3',
        'd8f6',
        'e4e5',
        'f6g6',
        'f1e1',
        'g8e7',
        'c1a3',
        'b7b5',
        'b3b5',
        'a8b8',
        'b5a4',
        'a5b6',
        'b1d2',
        'c8b7',
        'd2e4',
        'g6f5',
        'c4d3',
        'f5h5',
        'e4f6',
        'g7f6',
        'e5f6',
        'h8g8',
        'a1d1',
        'h5f3',
        'e1e7',
        'c6e7',
        'a4d7',
        'e8d7',
        'd3f5',
      ],
    ),
    (
      id: 'game_of_century',
      title: 'Game of the Century (Fischer)',
      subtitle: 'Balanced Queen vs pieces — 9 captured pieces',
      moves: [
        'g1f3',
        'g8f6',
        'c2c4',
        'g7g6',
        'b1c3',
        'f8g7',
        'd2d4',
        'e8h8',
        'c1f4',
        'd7d5',
        'd1b3',
        'd5c4',
        'b3c4',
        'c7c6',
        'e2e4',
        'b8d7',
        'a1d1',
        'd7b6',
        'c4c5',
        'c8g4',
        'f4g5',
        'b6a4',
        'c5a3',
        'a4c3',
        'b2c3',
        'f6e4',
        'g5e7',
        'd8b6',
        'f1c4',
        'e4c3',
        'e7c5',
        'f8e8',
        'e1f1',
        'g4e6',
        'c5b6',
        'e6c4',
        'f1g1',
        'c3e2',
        'g1f1',
        'e2d4',
        'f1g1',
        'd4e2',
        'g1f1',
        'e2c3',
        'f1g1',
        'a7b6',
      ],
    ),
    (
      id: 'queens_gambit',
      title: "Queen's Gambit Middlegame",
      subtitle: 'Clean classical structure — 4 captured pieces',
      moves: [
        'd2d4',
        'd7d5',
        'c2c4',
        'e7e6',
        'b1c3',
        'g8f6',
        'c1g5',
        'f8e7',
        'e2e3',
        'e8h8',
        'g1f3',
        'b8d7',
        'a1c1',
        'c7c6',
        'f1d3',
        'd5c4',
        'd3c4',
        'f6d5',
      ],
    ),
  ];

  void debugApplyPuzzlePreset(List<String> uciMoves) {
    if (!kDebugMode) return;
    isExiting = false;
    _saveDebounceTimer?.cancel();
    _saveDebounceTimer = null;
    gameController?.cancelAIMove();
    timerService.stop();

    gameOver = false;
    stalemate = false;
    turn = Player.player1;
    moveMetaList = [];
    historyViewIndex = null;
    historyRedoStack.clear();
    _historyAnimationTimer?.cancel();

    gameController?.dispose();
    gameController = GameController(this);

    for (final uci in uciMoves) {
      final move = _parseDebugUciMove(uci);
      final meta = gameController!.board.push(
        move,
        getMeta: true,
        promotionType: move.promotionType,
      );
      moveMetaList.add(meta);
      turn = oppositePlayer(turn);
    }

    if (moveMetaList.isNotEmpty) {
      gameController!.latestMove = moveMetaList.last.move;
      if (gameController!.board.kingInCheck(turn)) {
        gameController!.checkHintTile = gameController!.board
            .kingForPlayer(turn)
            ?.tile;
      }
    }

    timerService.configure(
      timeLimit,
      incrementSeconds: timerIncrement,
      mode: timerMode,
    );
    timerService.start(() => turn, () => gameOver);

    saveGameStateImmediate();
    refreshHasSavedGame();
    update();
  }

  Move _parseDebugUciMove(String uci) {
    final fromCol = uci.codeUnitAt(0) - 'a'.codeUnitAt(0);
    final fromRow = 8 - int.parse(uci[1]);
    final toCol = uci.codeUnitAt(2) - 'a'.codeUnitAt(0);
    final toRow = 8 - int.parse(uci[3]);
    final from = fromRow * 8 + fromCol;
    final to = toRow * 8 + toCol;
    return Move(from, to);
  }
}
