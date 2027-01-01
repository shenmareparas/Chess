import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../logic/ad_service.dart';
import '../logic/audio_service.dart';
import '../logic/chess_notation_service.dart';
import '../logic/chess_piece.dart';
import '../logic/chessground_adapter.dart';
import '../logic/game_controller.dart';
import '../logic/game_state_storage.dart';
import '../logic/haptic_service.dart';
import '../logic/in_app_purchase_service.dart';
import '../logic/in_app_update_service.dart';
import '../logic/monetization.dart';
import '../logic/move_calculation/move_classes/move.dart';
import '../logic/move_calculation/move_classes/move_meta.dart';
import '../logic/move_calculation/move_classes/move_record.dart';
import '../logic/notification_service.dart';
import '../logic/play_games_service.dart';
import '../logic/rating_service.dart';
import '../logic/stockfish_service.dart';
import '../logic/timer_service.dart';
import '../view_models/match_history_view_model.dart';
import '../view_models/settings_view_model.dart';
import 'app_themes.dart';
import 'game_state.dart';
import 'match_snapshot.dart';
import 'piece_color_themes.dart';
import 'player.dart';
import 'user_preferences.dart';

export '../view_models/settings_view_model.dart' show TwoPlayerOrientationMode;

part 'app_model_debug.dart';

class AppModel extends ChangeNotifier implements MatchHost, BoardPresentation {
  // ── Game Settings ──
  int playerCount = 1;
  int aiDifficulty = 1;
  int? customAiElo;
  Player selectedSide = Player.player1;
  Player playerSide = Player.player1;

  /// The side Player 1 chooses to start on in a 2-player game.
  Player selectedSideP1 = Player.player1;
  bool _isDisposed = false;
  Timer? _deferredServicesTimer;

  // ── Services ──
  final UserPreferences prefs;
  late final SettingsViewModel settings;
  final AudioService audio = AudioService();
  final TimerService timerService = TimerService();
  final HapticService haptic = HapticService();

  // ── Delegated Accessors (backward compatibility) ──
  bool get isCustomDifficulty => customAiElo != null;
  int get effectiveAiElo => customAiElo ?? getDifficultyElo(aiDifficulty);
  String get aiDifficultyLabel =>
      isCustomDifficulty ? 'Stockfish Custom' : 'Stockfish L$aiDifficulty';
  bool get hasActiveGame => gameController != null;
  Object? get gameSessionKey => gameController;
  int get timeLimit => timerService.timeLimit;

  void pauseTimer() => timerService.pause();
  void resumeTimer() => timerService.resume();

  String formatMoveHistoryText() {
    return ChessNotationService.instance.formatMoveHistory(
      moveMetaList,
      gameOver: gameOver,
      stalemate: stalemate,
      turn: turn,
    );
  }

  String formatMove(MoveMeta meta) =>
      ChessNotationService.instance.formatMoveMeta(meta);

  String get pieceStyle => prefs.pieceStyle;
  bool get matchAppThemePieceColor => prefs.matchAppThemePieceColor;
  PieceColorTheme get pieceColorTheme => prefs.pieceColorTheme;
  String get pieceColorThemeName => pieceColorTheme.name;
  String get themeName => theme.name ?? prefs.themeName;
  bool get showMoveHistory => prefs.showMoveHistory;
  bool get allowUndoRedo => prefs.allowUndoRedo;
  bool get soundEnabled => prefs.soundEnabled;
  bool get showHints => prefs.showHints;
  bool get showNotation => prefs.showNotation;
  bool get enableRotation => prefs.enableRotation;
  bool get enablePieceRotation => prefs.enablePieceRotation;
  bool get flipOpponentPieces => prefs.flipOpponentPieces;
  bool get enableRotationAnimation => prefs.enableRotationAnimation;
  bool get hapticEnabled => prefs.hapticEnabled;
  bool get showCapturedPieces => prefs.showCapturedPieces;
  bool get isAdFree => prefs.isAdFree;
  bool get dailyPracticeNotification => prefs.dailyPracticeNotification;
  int get timerIncrement => prefs.timerIncrement;
  String get timerMode => prefs.timerMode;
  AppTheme get theme => prefs.theme;
  int get themeIndex => prefs.themeIndex;
  int get pieceStyleIndex => prefs.pieceStyleIndex;
  List<String> get pieceStyles => prefs.pieceStyles;

  bool get hasRatedApp => prefs.hasRatedApp;

  ValueNotifier<Duration> get player1TimeLeft => timerService.player1TimeLeft;
  ValueNotifier<Duration> get player2TimeLeft => timerService.player2TimeLeft;
  ValueNotifier<int> get player1DelayLeft => timerService.player1DelayLeft;
  ValueNotifier<int> get player2DelayLeft => timerService.player2DelayLeft;

  // ── Game State (Model) ──
  /// Pure game-outcome data, separated from ViewModel concerns.
  /// Access via the proxy getters below; do not reach into [_gameState] directly
  /// from outside this class.
  final GameState _gameState = GameState();

  // Proxy getters/setters — all external code reads appModel.gameOver etc.
  // as before; we just delegate to the model layer now.
  bool get gameOver => _gameState.gameOver;
  set gameOver(bool v) => _gameState.gameOver = v;
  bool get stalemate => _gameState.stalemate;
  set stalemate(bool v) => _gameState.stalemate = v;
  FideDrawReason? get drawReason => _gameState.drawReason;
  set drawReason(FideDrawReason? v) => _gameState.drawReason = v;
  bool get userWon => _gameState.userWon;
  set userWon(bool v) => _gameState.userWon = v;
  Player get turn => _gameState.turn;
  set turn(Player v) => _gameState.turn = v;
  List<MoveMeta> get moveMetaList => _gameState.moveMetaList;
  set moveMetaList(List<MoveMeta> v) => _gameState.moveMetaList = v;

  // ── ViewModel-layer game state ──
  GameController? gameController;
  bool promotionRequested = false;
  bool snapNextBoardUpdate = false;
  late final history = MatchHistoryViewModel(() => gameController, (snap) {
    snapNextBoardUpdate = snap;
    notifyListeners();
  });
  int? get historyViewIndex => history.index;

  /// Set to true once the essential piece-image assets have finished decoding
  /// after runApp(). Until then, navigation to ChessView is disabled.
  bool imagesReady = false;

  /// Set to true when exiting the match view to prevent lifecycle events
  /// or debounce timers from saving state after an explicit exit.
  bool isExiting = false;

  /// Whether the match is in fullscreen mode (hiding system bars and exit/restart controls).
  bool _isFullscreen = false;
  bool get isFullscreen => _isFullscreen;

  /// In fullscreen mode, whether captured pieces are positioned on the left/right
  /// sides instead of top/bottom to maximize vertical board size.
  bool _sideCapturedPieces = false;
  bool get sideCapturedPieces => _sideCapturedPieces;

  /// In fullscreen mode with side captured pieces, whether the left and right sides are flipped.
  bool _flipSideCapturedPieces = false;
  bool get flipSideCapturedPieces => _flipSideCapturedPieces;

  void toggleFullscreen() {
    _isFullscreen = !_isFullscreen;
    if (!_isFullscreen) {
      _sideCapturedPieces = false;
      _flipSideCapturedPieces = false;
    }
    notifyListeners();
  }

  void setFullscreen(bool value) {
    if (_isFullscreen != value) {
      _isFullscreen = value;
      if (!_isFullscreen) {
        _sideCapturedPieces = false;
        _flipSideCapturedPieces = false;
      }
      notifyListeners();
    }
  }

  void toggleSideCapturedPieces() {
    _sideCapturedPieces = !_sideCapturedPieces;
    notifyListeners();
  }

  void setSideCapturedPieces(bool value) {
    if (_sideCapturedPieces != value) {
      _sideCapturedPieces = value;
      notifyListeners();
    }
  }

  void toggleFlipSideCapturedPieces() {
    _flipSideCapturedPieces = !_flipSideCapturedPieces;
    notifyListeners();
  }

  // ── Computed Properties ──
  Player get aiTurn => oppositePlayer(playerSide);
  bool get isAIsTurn =>
      playingWithAI && (turn == aiTurn) && (historyViewIndex == null);
  bool get playingWithAI => playerCount == 1;

  /// Pieces captured from [player]'s side (i.e. pieces that player lost).
  /// Returns an empty list if no game or board is active.
  List<ChessPieceType> capturedPiecesFor(Player player) =>
      gameController?.board.capturedPiecesFor(player) ?? const [];

  int capturedPiecesCount(Player player) => capturedPiecesFor(player).length;

  int? get warningTile => gameController?.warningTile;
  int? get checkHintTile => gameController?.checkHintTile;
  int get boardMoveCount => gameController?.board.moveStack.length ?? 0;
  List<MoveRecord>? get displayedMoves => gameController?.board.moveStack;
  Move? get latestMove => gameController?.latestMove;

  bool consumePromotionRequest() {
    final requested = promotionRequested;
    promotionRequested = false;
    return requested;
  }

  bool consumeSnapNextBoardUpdate() {
    final snap = snapNextBoardUpdate;
    snapNextBoardUpdate = false;
    return snap;
  }

  void executeBoardMove(int fromTile, int toTile) {
    gameController?.executeMove(fromTile, toTile, promotionType: null);
  }

  void onBoardSquareTouched(int tile) {
    if (gameOver || isAIsTurn || historyViewIndex != null) return;
    gameController?.handleTouchedSquare(tile);
  }

  // ── Save Debounce ──
  Timer? _saveDebounceTimer;

  // ── Undo Bank ──
  /// Number of free undos remaining for the current game.
  /// Starts at 1 for each new game. Players can earn 1 more by watching an ad.
  int _availableUndos = 1;
  int get availableUndos => isAdFree ? 999 : _availableUndos;

  void decrementUndo() {
    if (isAdFree) return;

    if (_availableUndos > 0) {
      _availableUndos--;
      Monetization.instance.event('undo_used');
      // Preload rewarded ad lazily as soon as the user exhausts their free undo,
      // so it is prepared ahead of time if they request an extra undo later.
      if (_availableUndos == 0) {
        AdService.instance.preloadRewardedAd();
      }
      notifyListeners();
    }
  }

  void grantUndoFromAd() {
    _availableUndos++;
    notifyListeners();
  }

  /// Executes an undo if the user is ad-free or has available undos in the bank.
  /// Returns `true` if the undo was executed, or `false` if the undo bank is empty.
  bool tryExecuteUndo() {
    if (isAdFree) {
      undo();
      return true;
    }
    if (_availableUndos > 0) {
      undo();
      decrementUndo();
      return true;
    }
    return false;
  }

  // ── Undo / Redo (ViewModel commands & queries) ──

  bool get canUndo {
    final controller = gameController;
    if (historyViewIndex != null || controller == null) return false;
    final moveStack = controller.board.moveStack;
    if (moveStack.isEmpty) return false;

    if (playingWithAI) {
      final lastMovePlayer = moveStack.last.movedPiece?.player;
      if (lastMovePlayer == playerSide) {
        return true;
      }
      return moveStack.length >= 2;
    }
    return true;
  }

  bool get canRedo {
    final controller = gameController;
    if (historyViewIndex != null || controller == null) return false;
    return controller.board.redoStack.isNotEmpty;
  }

  /// Performs the correct undo (1 move in 2P, 2 moves in AI mode).
  void undo() {
    if (!canUndo) return;
    final controller = gameController;
    if (controller == null) return;
    controller.cancelAIMove();
    if (playingWithAI) {
      final moveStack = controller.board.moveStack;
      if (moveStack.isEmpty) return;

      final lastMovePlayer = moveStack.last.movedPiece?.player;
      if (lastMovePlayer == playerSide) {
        controller.undoMove();
      } else if (moveStack.length >= 2) {
        controller.undoTwoMoves();
      } else {
        controller.undoMove();
      }
    } else {
      controller.undoMove();
    }
  }

  /// Redoes 1 move in 2P, 2 moves in AI mode (when two redos are queued).
  void redo() {
    if (!canRedo) return;
    final controller = gameController;
    if (controller == null) return;
    final redoStack = controller.board.redoStack;
    if (redoStack.isEmpty) return;
    if (playingWithAI && redoStack.length >= 2) {
      controller.redoTwoMoves();
    } else {
      controller.redoMove();
    }
  }

  // Used to prevent AnimatedRotation from sweeping across the screen when first loading the board.
  bool animateBoardRotation = false;
  bool? _gameOverInvertedState;

  bool get isBoardInverted {
    if (_gameOverInvertedState != null && gameOver) {
      return _gameOverInvertedState!;
    }
    if (playingWithAI || historyViewIndex != null || !enableRotation) {
      return playerSide == Player.player2;
    } else {
      return turn == Player.player2;
    }
  }

  /// Whether pieces should be visually rotated 180 degrees (in 2P mode on the top player's turn).
  bool get isPieceRotated {
    return (enablePieceRotation || flipOpponentPieces) &&
        !enableRotation &&
        !playingWithAI &&
        historyViewIndex == null &&
        playerCount == 2 &&
        turn != playerSide;
  }

  // ── Saved Game Availability (Reactive) ──
  bool _hasSavedGame = false;
  bool get hasSavedGame => _hasSavedGame;

  Future<void> refreshHasSavedGame() async {
    final has = await GameStateStorage.hasSavedGame();
    if (!_isDisposed && _hasSavedGame != has) {
      _hasSavedGame = has;
      notifyListeners();
    }
  }

  final NotificationService _notifications;

  AppModel({UserPreferences? prefs, NotificationService? notifications})
    : _notifications = notifications ?? NotificationService.instance,
      prefs = prefs ?? UserPreferences() {
    // Wire up service callbacks
    settings = SettingsViewModel(this.prefs, audio, haptic, _notifications)
      ..addListener(notifyListeners);
    timerService.onExpired = () => endGame();
    audio.enabled = this.prefs.soundEnabled;
    audio.initialize();
    haptic.enabled = this.prefs.hapticEnabled;
    InAppPurchaseService.instance.purchaseStateNotifier.addListener(
      _onPurchaseStateChanged,
    );

    // Check saved game availability asynchronously on start
    refreshHasSavedGame();

    // Note: prefs.load() is intentionally NOT called here. The caller
    // (main.dart) awaits prefs.load() before constructing AppModel so that
    // all preferences are available from the very first frame.
  }

  // ── Game Lifecycle ──

  Move? _suggestion;
  bool _hidden = false;
  Move? get suggestedMove => _hidden ? null : _suggestion;
  Move? get unlockedHint => _suggestion;
  void toggleHint() {
    _hidden = !_hidden;
    notifyListeners();
  }

  set suggestedMove(Move? move) {
    _suggestion = move;
    _hidden = false;
  }

  bool hintBusy = false;
  bool get canSuggest =>
      playingWithAI &&
      !isAIsTurn &&
      !isExiting &&
      !gameOver &&
      !promotionRequested &&
      historyViewIndex == null &&
      gameController != null;
  String get hintPosition =>
      gameController?.board.moveStack
          .map(StockfishService.moveRecordToUci)
          .join(' ') ??
      '';
  static String square(int tile) =>
      '${String.fromCharCode(97 + tile % 8)}${8 - tile ~/ 8}';
  static String hintUci(Move move) {
    final promotion = switch (move.promotionType) {
      ChessPieceType.queen => 'q',
      ChessPieceType.rook => 'r',
      ChessPieceType.bishop => 'b',
      ChessPieceType.knight => 'n',
      _ => '',
    };
    return '${square(move.from)}${square(move.to)}$promotion';
  }

  bool get canWatchHintAd => AdService.instance.supportsBonus(Bonus.hint);
  void preloadHintAd() => AdService.instance.preloadBonus(Bonus.hint);
  Future<BonusResult> showHintAd() => AdService.instance.showBonus(Bonus.hint);

  Future<Move?> calculateHint() async {
    if (!canSuggest) return null;
    final session = gameSessionKey;
    final position = hintPosition;
    try {
      final move = await StockfishService.instance.getBestMove(
        position,
        6,
        customElo: 3000,
        rawDestination: true,
      );
      if (_isDisposed ||
          session != gameSessionKey ||
          !canSuggest ||
          hintPosition != position)
        return null;
      final notation = ChessNotationService.instance;
      final board = notation.replayMoves(gameController!.board.moveStack);
      return notation.parseUciMove(board, hintUci(move)) == null ? null : move;
    } catch (_) {
      return null;
    }
  }

  void revealHint(Move move) {
    suggestedMove = move;
    Monetization.instance.event('hint_revealed');
    notifyListeners();
  }

  bool get eligibleForAd =>
      !isAdFree &&
      Monetization.instance.eligible(
        first: firstMatch,
        moves: moveMetaList.length,
        elapsed: matchTime.elapsed,
      );
  bool _transitioning = false;
  void playAgain() {
    if (!gameOver || _transitioning || isExiting) return;
    _transitioning = true;
    void next() {
      if (!_isDisposed && !isExiting && gameOver) newGame();
    }

    if (eligibleForAd) {
      AdService.instance.showCompleted(next);
    } else {
      next();
    }
  }

  bool firstMatch = true;
  final matchTime = Stopwatch();

  void preloadMatchAds() {
    if (isAdFree) return;
    if (moveMetaList.length >= 2 || _availableUndos == 0) {
      AdService.instance.preloadRewardedAd();
    }
    if (playingWithAI && moveMetaList.length >= 2) {
      AdService.instance.preloadBonus(Bonus.hint);
    }
    if (!firstMatch && moveMetaList.length >= 2) {
      AdService.instance.preloadExitInterstitialAd();
    }
  }

  void newGame({bool notify = true}) {
    _transitioning = false;
    suggestedMove = null;
    firstMatch = Monetization.instance.beginGame();
    matchTime
      ..reset()
      ..start();
    isExiting = false;
    _saveDebounceTimer?.cancel();
    _saveDebounceTimer = null;
    gameController?.cancelAIMove();
    timerService.stop();
    GameStateStorage.clearGameState();
    refreshHasSavedGame();
    _gameOverInvertedState = null;
    _gameState.reset(); // reset all pure-model game state in one call
    promotionRequested = false;
    history.reset();
    timerService.configure(
      timeLimit,
      incrementSeconds: timerIncrement,
      mode: timerMode,
    );
    audio.enabled = prefs.soundEnabled;
    // Reset undo bank for the new game.
    _availableUndos = 1;
    final chosenSide = playingWithAI ? selectedSide : selectedSideP1;
    if (chosenSide == Player.random) {
      playerSide = math.Random.secure().nextInt(2) == 0
          ? Player.player1
          : Player.player2;
    } else {
      playerSide = chosenSide;
    }
    // Dispose the previous controller's background isolate before replacing it.
    gameController?.dispose();
    gameController = GameController(this);
    timerService.start(() => turn, () => gameOver);

    // Trigger AI move if it's AI's turn natively for standard games
    if (isAIsTurn && !gameOver) {
      gameController!.triggerAIMove();
    }

    // Play Games: track game start and unlock milestone achievements
    PlayGamesService.instance.onGameStarted();

    // Record user play time to adapt daily practice reminder timing
    _notifications.recordGamePlayTime();

    // Disable animation on load, then enable it after the board is rendered.
    animateBoardRotation = false;
    Future.delayed(Duration(milliseconds: 50), () {
      if (_isDisposed) return;
      animateBoardRotation = true;
      notifyListeners();
    });

    if (notify) {
      notifyListeners();
    }
  }

  Future<void> exitChessView() async {
    isExiting = true;
    _isFullscreen = false;
    _sideCapturedPieces = false;
    _flipSideCapturedPieces = false;
    _saveDebounceTimer?.cancel();
    _saveDebounceTimer = null;
    gameController?.cancelAIMove();
    timerService.stop();
    await GameStateStorage.clearGameState();
    await refreshHasSavedGame();
    history.reset();
    notifyListeners();
  }

  Future<void> saveAndExitChessView() async {
    history.cancelPlayback();
    gameController?.cancelAIMove();
    timerService.pause();
    final write = saveGameStateImmediate();
    isExiting = true;
    try {
      await write;
      await refreshHasSavedGame();
    } catch (_) {
      isExiting = false;
      _transitioning = false;
      timerService.resume();
      if (isAIsTurn) gameController?.triggerAIMove();
      rethrow;
    }
    _isFullscreen = false;
    _sideCapturedPieces = false;
    _flipSideCapturedPieces = false;
    timerService.stop();
    notifyListeners();
  }

  void _onPurchaseStateChanged() {
    notifyListeners();
  }

  // ── In-App Purchases & Ads Delegation ──

  bool get isPurchasePending => InAppPurchaseService.instance.isPurchasePending;

  String? consumePurchaseError() =>
      InAppPurchaseService.instance.consumePurchaseError();

  String? consumePurchaseInfo() =>
      InAppPurchaseService.instance.consumePurchaseInfo();

  bool consumePurchaseSuccess() =>
      InAppPurchaseService.instance.consumePurchaseSuccess();

  String get removeAdsPriceLabel =>
      InAppPurchaseService.instance.removeAdsProduct?.price ?? 'Buy';

  Future<bool> buyRemoveAds() => InAppPurchaseService.instance.buyRemoveAds();

  Future<void> restorePurchases() =>
      InAppPurchaseService.instance.restorePurchases();

  void clearPendingPurchase() =>
      InAppPurchaseService.instance.clearPendingState();

  void showExitInterstitialAd({required VoidCallback onAdDismissed}) {
    AdService.instance.showExitInterstitialAd(onAdDismissed: onAdDismissed);
  }

  void requestRewardedUndo({
    VoidCallback? onRewardEarned,
    VoidCallback? onAdNotAvailable,
  }) {
    AdService.instance.showRewardedUndoAd(
      onRewardEarned: () {
        grantUndoFromAd();
        onRewardEarned?.call();
      },
      onAdNotAvailable: () {
        // Ad not ready yet (e.g. offline/loading failure) — grant the undo anyway
        // to prevent the user from being stuck.
        grantUndoFromAd();
        onAdNotAvailable?.call();
      },
    );
  }

  Future<bool> isPrivacyOptionsRequired() =>
      AdService.instance.isPrivacyOptionsRequired();

  void showPrivacyOptionsForm() => AdService.instance.showPrivacyOptionsForm();

  // ── Notification Permissions Delegation ──

  Future<bool> areNotificationPermissionsGranted() =>
      _notifications.arePermissionsGranted();

  Future<bool> requestNotificationPermissions() =>
      _notifications.requestPermissions();

  void openNotificationSettings() => _notifications.openNotificationSettings();

  /// Handles the full exit flow: optional save, rating prompt (if applicable), then interstitial ad.
  Future<void> handleGameExit({
    bool save = false,
    required VoidCallback onNavigateBack,
  }) async {
    if (_transitioning || isExiting) return;
    _transitioning = true;
    Future<void> performExit() async {
      if (save) {
        await saveAndExitChessView();
      } else {
        await exitChessView();
      }
      Monetization.instance.event('match_exit', {
        'moves': moveMetaList.length,
        'outcome': gameOver
            ? 'completed'
            : save
            ? 'saved'
            : 'abandoned',
      });
      if (eligibleForAd && gameOver) {
        AdService.instance.showCompleted(onNavigateBack);
      } else if (eligibleForAd) {
        showExitInterstitialAd(onAdDismissed: onNavigateBack);
      } else {
        onNavigateBack();
      }
    }

    if (!save && userWon && !hasRatedApp) {
      RatingService.instance.showRatingPrompt(
        prefs: prefs,
        onComplete: performExit,
      );
    } else {
      await performExit();
    }
  }

  /// Initializes background SDK services (ads, Play Games, IAP, updates, notifications).
  ///
  /// Heavy SDKs that trigger Android WebView/Chromium startup (UMP consent) or
  /// synchronous Binder IPC are deferred briefly after cold start so they do
  /// not contend with first-frame rendering and asset decoding on low-end devices.
  void initializeAppServices() {
    AdService.instance.setAdFree(prefs.isAdFree);
    Future.microtask(() => InAppPurchaseService.instance.initialize(prefs));
    Future.microtask(() async {
      await _notifications.initialize();
      if (_isDisposed) return;
      if (prefs.dailyPracticeNotification) {
        var granted = await _notifications.arePermissionsGranted();
        if (!granted) {
          granted = await _notifications.requestPermissions();
        }
        if (granted) {
          await _notifications.scheduleAdaptiveDailyReminder();
        } else {
          settings.setDailyPracticeNotification(false);
        }
      }
    });

    _deferredServicesTimer?.cancel();
    _deferredServicesTimer = Timer(const Duration(seconds: 2), () {
      if (_isDisposed) return;
      unawaited(AdService.instance.initialize());
      PlayGamesService.instance.signInSilently();
      InAppUpdateService.instance.checkForUpdate();
    });
  }

  /// Preloads essential piece images and native audio, then enables navigation.
  Future<void> loadEssentialAssets() async {
    for (final style in {prefs.pieceStyle, 'Classic'}) {
      try {
        await ChessgroundAdapter.preloadPieceStyle(
          style,
          colorTheme: pieceColorTheme,
        );
      } catch (_) {}
      await Future.delayed(Duration.zero);
    }
    if (_isDisposed) return;
    await audio.initialize();
    if (_isDisposed) return;
    imagesReady = true;
    notifyListeners();
  }

  /// Syncs pending store entitlements when returning from background.
  void onAppResumed() {
    InAppPurchaseService.instance.syncOnAppResume();
    notifyListeners();
  }

  // ── Move State Management ──

  void pushMoveMeta(MoveMeta meta, {bool silent = false}) {
    suggestedMove = null;
    moveMetaList.add(meta);
    if (!silent) notifyListeners();
    saveGameState();
  }

  void popMoveMeta({bool silent = false}) {
    suggestedMove = null;
    moveMetaList.removeLast();
    if (!silent) notifyListeners();
    saveGameState();
  }

  void setHistoryViewIndex(int? index) => history.seek(index);
  void selectHistoryTurn(int turnIndex) => history.selectTurn(turnIndex);
  void stepHistoryBackward() => history.previousTurn();
  void stepHistoryForward() => history.nextTurn();

  void endGame({
    bool silent = false,
    Player? winner,
    bool stalemate = false,
    FideDrawReason? drawReason,
  }) {
    if (gameOver) return;
    _gameOverInvertedState = isBoardInverted;
    suggestedMove = null;
    gameOver = true;
    matchTime.stop();
    if (eligibleForAd) AdService.instance.preloadCompleted();
    Monetization.instance.event('game_completed', {
      'moves': moveMetaList.length,
    });
    if (stalemate || drawReason != null) {
      this.stalemate = true;
      this.drawReason = drawReason ?? FideDrawReason.stalemate;
    }

    final Player actualWinner;
    if (winner != null) {
      actualWinner = winner;
    } else if (player1TimeLeft.value == Duration.zero &&
        player2TimeLeft.value == Duration.zero) {
      actualWinner = turn;
    } else if (player1TimeLeft.value == Duration.zero) {
      actualWinner = Player.player2;
    } else if (player2TimeLeft.value == Duration.zero) {
      actualWinner = Player.player1;
    } else {
      actualWinner = turn;
    }

    userWon = playingWithAI ? (actualWinner == playerSide) : true;

    audio.playGameEndSound(
      userWon: userWon,
      stalemate: this.stalemate,
      playingWithAI: playingWithAI,
    );

    // Play Games: unlock win achievements
    if (userWon && playingWithAI) {
      PlayGamesService.instance.onPlayerWon(
        aiElo: effectiveAiElo,
        timeLimit: timeLimit,
      );
    }

    _saveDebounceTimer?.cancel();
    _saveDebounceTimer = null;
    GameStateStorage.clearGameState();
    if (!silent) notifyListeners();
  }

  void undoEndGame({bool silent = false}) {
    gameOver = false;
    matchTime.start();
    stalemate = false;
    drawReason = null;
    userWon = false;
    _gameOverInvertedState = null;
    if (timeLimit > 0) {
      timerService.start(() => turn, () => gameOver);
    }
    if (!silent) notifyListeners();
  }

  /// Exports the complete game as a standard PGN string with tournament headers.
  String exportPgn() {
    final controller = gameController;
    if (controller == null) return '';

    String whiteName;
    String blackName;
    if (playingWithAI) {
      final aiLabel = '$aiDifficultyLabel ($effectiveAiElo ELO)';
      if (playerSide == Player.player1) {
        whiteName = 'Player 1';
        blackName = aiLabel;
      } else {
        whiteName = aiLabel;
        blackName = 'Player 1';
      }
    } else {
      whiteName = 'Player 1';
      blackName = 'Player 2';
    }

    String? result;
    if (gameOver) {
      if (stalemate) {
        result = '1/2-1/2';
      } else if (turn == Player.player2) {
        result = '1-0';
      } else {
        result = '0-1';
      }
    }

    return ChessNotationService.instance.generatePgn(
      moveStack: controller.board.moveStack,
      whiteName: whiteName,
      blackName: blackName,
      result: result,
    );
  }

  /// Exports the current board position as a standard FEN string.
  String exportFen() {
    final controller = gameController;
    if (controller == null) return '';
    return ChessNotationService.instance.exportFen(controller.board.moveStack);
  }

  void changeTurn({bool silent = false}) {
    turn = oppositePlayer(turn);
    timerService.beginTurn(turn);
    if (!silent) notifyListeners();
  }

  void requestPromotion() {
    promotionRequested = true;
    notifyListeners();
  }

  /// Delegates pawn promotion to the active GameController.
  void promote(ChessPieceType type) => gameController?.promote(type);

  // ── Game Options ──

  void setPlayerCount(int? count) {
    if (count != null) {
      haptic.light();
      playerCount = count;
      notifyListeners();
    }
  }

  void setAIDifficulty(int? difficulty) {
    if (difficulty != null) {
      haptic.light();
      aiDifficulty = difficulty;
      customAiElo = null;
      notifyListeners();
    }
  }

  void setCustomAIDifficulty(int elo) {
    haptic.light();
    final clamped = elo.clamp(400, 3000);
    final presetLevel = getPresetLevelForElo(clamped);
    if (presetLevel != null) {
      aiDifficulty = presetLevel;
      customAiElo = null;
    } else {
      customAiElo = clamped;
    }
    notifyListeners();
  }

  static int? getPresetLevelForElo(int elo) {
    for (int level = 1; level <= 6; level++) {
      if (getDifficultyElo(level) == elo) return level;
    }
    return null;
  }

  static String getDifficultyTierLabel(int level, {int? customElo}) {
    if (customElo != null) {
      return 'Custom ($customElo ELO)';
    }
    switch (level) {
      case 1:
        return 'Beginner (400 ELO)';
      case 2:
        return 'Casual (800 ELO)';
      case 3:
        return 'Novice (1000 ELO)';
      case 4:
        return 'Intermediate (1200 ELO)';
      case 5:
        return 'Advanced (1600 ELO)';
      case 6:
        return 'Master (2000 ELO)';
      default:
        return 'Intermediate (1200 ELO)';
    }
  }

  static int getDifficultyElo(int level) {
    switch (level) {
      case 1:
        return 400;
      case 2:
        return 800;
      case 3:
        return 1000;
      case 4:
        return 1200;
      case 5:
        return 1600;
      case 6:
        return 2000;
      default:
        return 1200;
    }
  }

  void setPlayerSide(Player? side) {
    if (side != null) {
      haptic.light();
      selectedSide = side;
      if (side != Player.random) {
        playerSide = side;
      }
      notifyListeners();
    }
  }

  void setPlayerSideP1(Player? side) {
    if (side != null) {
      haptic.light();
      selectedSideP1 = side;
      if (side != Player.random) {
        playerSide = side;
      }
      notifyListeners();
    }
  }

  void setTimeLimit(int? duration) {
    if (duration != null) {
      haptic.light();
      timerService.configure(duration);
      notifyListeners();
    }
  }

  void showAchievements() => PlayGamesService.instance.showAchievements();

  // ── Utilities ──

  void update() {
    notifyListeners();
  }

  /// Schedules a save after a short debounce window (400 ms).
  /// Rapid undo/redo or move bursts collapse into a single write,
  /// preventing SharedPreferences I/O on every single event.
  void saveGameState() {
    _saveDebounceTimer?.cancel();
    if (gameOver || isExiting) return;
    if (moveMetaList.isEmpty) {
      unawaited(flushBackgroundSave());
      return;
    }
    _saveDebounceTimer = Timer(
      const Duration(milliseconds: 400),
      flushBackgroundSave,
    );
  }

  Future<void> flushBackgroundSave() async {
    try {
      await saveGameStateImmediate();
    } catch (error) {
      debugPrint('Background match save failed: $error');
    }
  }

  Future<void> saveGameStateImmediate() {
    _saveDebounceTimer?.cancel();
    _saveDebounceTimer = null;
    final controller = gameController;
    if (gameOver ||
        isExiting ||
        controller == null ||
        promotionRequested ||
        !timerService.settle())
      return Future.value();
    if (moveMetaList.isEmpty) return GameStateStorage.clearGameState();
    // The dialog consumes promotionRequested before a piece is chosen.
    // Keep the previous valid save until promote() completes the move.
    final last = controller.liveBoard.moveStack.lastOrNull;
    if (last == null ||
        (last.promotion &&
            (last.promotionType == null ||
                last.promotionType == ChessPieceType.promotion)))
      return Future.value();
    final snapshot = MatchSnapshot(
      playerCount: playerCount,
      aiDifficulty: aiDifficulty,
      customAiElo: customAiElo,
      playerSide: playerSide.index,
      selectedSide: selectedSide.index,
      selectedSideP1: selectedSideP1.index,
      timeLimit: timeLimit,
      player1TimeLeftMs: player1TimeLeft.value.inMilliseconds,
      player2TimeLeftMs: player2TimeLeft.value.inMilliseconds,
      availableUndos: availableUndos,
      timerIncrement: timerService.incrementSeconds,
      timerMode: timerService.timerMode,
      firstMatch: firstMatch,
      player1DelayMs: timerService.player1DelayLeft.value,
      player2DelayMs: timerService.player2DelayLeft.value,

      moves: controller.liveBoard.moveStack.map(MatchSnapshot.encodeMove),
    );
    return GameStateStorage.saveGameState(snapshot);
  }

  Future<void> restoreGameState() async {
    final previousSession = gameSessionKey;
    final state = await GameStateStorage.loadGameState();
    if (_isDisposed || state == null || previousSession != gameSessionKey)
      return;

    isExiting = false;
    _saveDebounceTimer?.cancel();
    _saveDebounceTimer = null;
    gameController?.cancelAIMove();
    timerService.stop();

    playerCount = state.playerCount;
    aiDifficulty = state.aiDifficulty;
    customAiElo = state.customAiElo;
    playerSide = Player.values[state.playerSide];
    selectedSide = Player.values[state.selectedSide];
    selectedSideP1 = Player.values[state.selectedSideP1];
    _gameState.reset();
    promotionRequested = false;
    _gameOverInvertedState = null;
    history.reset();

    // Create a fresh game and replay all moves
    gameController?.dispose();
    gameController = GameController(this);
    final moves = state.validatedMoves;
    for (var move in moves) {
      var meta = gameController!.board.push(
        move,
        getMeta: true,
        promotionType: move.promotionType,
      );
      moveMetaList.add(meta);
      turn = oppositePlayer(turn);
    }

    timerService.configure(
      state.timeLimit,
      incrementSeconds: state.timerIncrement,
      mode: state.timerMode,
    );
    // Restore timer durations
    player1TimeLeft.value = Duration(milliseconds: state.player1TimeLeftMs);
    player2TimeLeft.value = Duration(milliseconds: state.player2TimeLeftMs);

    timerService.beginTurn(turn);
    if (state.player1DelayMs case final delay?) {
      timerService.player1DelayLeft.value = delay;
    }
    if (state.player2DelayMs case final delay?) {
      timerService.player2DelayLeft.value = delay;
    }

    _availableUndos = state.availableUndos;
    _transitioning = false;
    suggestedMove = null;
    firstMatch = state.firstMatch;
    matchTime
      ..reset()
      ..start();
    preloadMatchAds();

    // Update visual state from last move
    if (moveMetaList.isNotEmpty) {
      gameController!.latestMove = moveMetaList.last.move;
      if (gameController!.board.kingInCheck(turn)) {
        gameController!.checkHintTile = gameController!.board
            .kingForPlayer(turn)
            ?.tile;
      }
    }

    timerService.start(() => turn, () => gameOver);

    refreshHasSavedGame();
    notifyListeners();

    // Trigger AI move if it's AI's turn
    if (isAIsTurn && !gameOver) {
      gameController!.triggerAIMove();
    }

    animateBoardRotation = false;
    Future.delayed(Duration(milliseconds: 50), () {
      if (_isDisposed) return;
      animateBoardRotation = true;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _isDisposed = true;
    InAppPurchaseService.instance.purchaseStateNotifier.removeListener(
      _onPurchaseStateChanged,
    );
    _saveDebounceTimer?.cancel();
    history.reset();
    _deferredServicesTimer?.cancel();
    settings.dispose();
    timerService.dispose();
    audio.dispose();
    gameController?.dispose();
    StockfishService.instance.dispose();
    super.dispose();
  }
}
