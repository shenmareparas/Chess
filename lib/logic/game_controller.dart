import 'dart:async' as async;
import 'dart:math' as math;

import 'package:async/async.dart';

import '../model/app_model.dart';
import '../model/player.dart';

import 'ad_service.dart';
import 'chess_board.dart';
import 'chess_notation_service.dart';
import 'chess_piece.dart';
import 'move_calculation/move_classes/move.dart';
import 'move_calculation/move_classes/move_meta.dart';
import 'play_games_service.dart';
import 'shared_functions.dart';
import 'stockfish_service.dart';

/// Handles game logic orchestration: move execution, AI, undo/redo, promotion.
/// Separated from ChessGame (the view/rendering layer) for clean MVVM.
class GameController {
  final AppModel appModel;
  final ChessBoard board = ChessBoard();
  // Single shared Random instance — avoids seeding a new PRNG per AI move.
  static final _random = math.Random();

  CancelableOperation<Move>? aiOperation;
  async.Timer? _aiDelayTimer;
  async.Completer<void>? _aiDelayCompleter;
  int? checkHintTile;
  int? warningTile;
  Move? latestMove;
  bool _isDisposed = false;

  GameController(this.appModel);

  // ── Board Input & Move Execution ──

  /// Executes a move initiated from the `chessground` board widget.
  ///
  /// Normalizes standard UCI castling coordinates (`e1g1` -> king-captures-rook
  /// `60 -> 63`) so [ChessBoard.push] recognizes castling moves.
  /// When [promotionType] is provided (inline selector), promotion completes
  /// immediately without triggering the modal dialog. When `null` on a pawn
  /// promotion, [appModel.requestPromotion] is triggered for the GlassPanel UI.
  void executeMove(int fromTile, int toTile, {ChessPieceType? promotionType}) {
    if (!appModel.gameOver && appModel.isAIsTurn) return;
    if (appModel.historyViewIndex != null) return;

    int normalizedToTile = toTile;
    final movingPiece = board.tiles[fromTile];
    if (movingPiece != null && movingPiece.type == ChessPieceType.king) {
      if (fromTile == 60) {
        if (toTile == 62) normalizedToTile = 63; // White O-O
        if (toTile == 58) normalizedToTile = 56; // White O-O-O
      } else if (fromTile == 4) {
        if (toTile == 6) normalizedToTile = 7; // Black O-O
        if (toTile == 2) normalizedToTile = 0; // Black O-O-O
      }
    }

    final move = Move(
      fromTile,
      normalizedToTile,
      promotionType: promotionType ?? ChessPieceType.promotion,
    );
    final meta = board.push(
      move,
      getMeta: true,
      promotionType: promotionType ?? ChessPieceType.promotion,
    );

    if (meta.promotion && promotionType != null) {
      PlayGamesService.instance.onPawnPromotion();
      _moveCompletion(meta, changeTurn: false);
      appModel.moveMetaList.last.promotionType = promotionType;
      _moveCompletion(appModel.moveMetaList.last, updateMetaList: false);
    } else {
      if (meta.promotion) {
        appModel.requestPromotion();
      }
      _moveCompletion(meta, changeTurn: !meta.promotion);
    }
  }

  /// Handles touching a board square: triggers selection haptic if the piece
  /// has legal moves, or flashes the red warning tile if it has none.
  void handleTouchedSquare(int tile) {
    final piece = board.tiles[tile];
    if (piece != null && piece.player == appModel.turn) {
      final moves = board.movesForPiece(piece);
      if (moves.isEmpty) {
        triggerWarningTile(tile);
      } else {
        appModel.haptic.selection();
      }
    }
  }

  /// Flashes the red warning tile for 500ms when tapping a piece with no legal moves.
  void triggerWarningTile(int tile) {
    warningTile = tile;
    appModel.haptic.warning();
    appModel.update();
    Future.delayed(const Duration(milliseconds: 500), () {
      if (_isDisposed) return;
      if (warningTile == tile) {
        warningTile = null;
        appModel.update();
      }
    });
  }

  // ── AI ──

  Future<void> _waitCancellableDelay(int delayMs) {
    _aiDelayTimer?.cancel();
    if (_aiDelayCompleter != null && !_aiDelayCompleter!.isCompleted) {
      _aiDelayCompleter!.complete();
    }
    final completer = async.Completer<void>();
    _aiDelayCompleter = completer;
    _aiDelayTimer = async.Timer(Duration(milliseconds: delayMs), () {
      _aiDelayTimer = null;
      if (!completer.isCompleted) {
        completer.complete();
      }
    });
    return completer.future;
  }

  bool get _canProceedWithAIMove =>
      !_isDisposed &&
      !appModel.gameOver &&
      appModel.isAIsTurn &&
      appModel.historyViewIndex == null;

  void _applyAIMove(Move move) {
    final meta = board.push(
      move,
      getMeta: true,
      promotionType: move.promotionType,
    );
    _moveCompletion(meta, changeTurn: !meta.promotion);
    if (meta.promotion) {
      appModel.moveMetaList.last.promotionType = move.promotionType;
      _moveCompletion(appModel.moveMetaList.last, updateMetaList: false);
    }
  }

  void _aiMove() async {
    if (!_canProceedWithAIMove) return;
    final int delayMs =
        !appModel.isCustomDifficulty && appModel.aiDifficulty == 1
        ? 400
        : !appModel.isCustomDifficulty && appModel.aiDifficulty == 2
        ? 450
        : 500;
    await _waitCancellableDelay(delayMs);
    if (!_canProceedWithAIMove) return;

    final nonRepeatingUci = ChessNotationService.instance
        .nonRepeatingLegalUciMoves(board.moveStack);

    final int difficulty = appModel.aiDifficulty;
    bool playRandomMove = false;
    if (nonRepeatingUci == null && !appModel.isCustomDifficulty) {
      if (difficulty == 1) {
        playRandomMove = _random.nextDouble() < 0.60;
      } else if (difficulty == 2) {
        playRandomMove = _random.nextDouble() < 0.25;
      }
    }

    if (playRandomMove) {
      final List<Move> allLegalMoves = [];
      final activePieces = appModel.turn == Player.player1
          ? board.player1Pieces
          : board.player2Pieces;
      for (var piece in activePieces) {
        final destinations = board.movesForPiece(piece);
        for (var dest in destinations) {
          allLegalMoves.add(Move(piece.tile, dest));
        }
      }

      if (allLegalMoves.isNotEmpty) {
        final randomMove = allLegalMoves[_random.nextInt(allLegalMoves.length)];
        final movingPiece = board.tiles[randomMove.from];
        if (movingPiece != null && movingPiece.type == ChessPieceType.pawn) {
          if ((movingPiece.player == Player.player1 &&
                  randomMove.to ~/ 8 == 0) ||
              (movingPiece.player == Player.player2 &&
                  randomMove.to ~/ 8 == 7)) {
            randomMove.promotionType = ChessPieceType.queen;
          }
        }

        final int moveTime = difficulty == 1 ? 100 : 200;
        await _waitCancellableDelay(moveTime);
        if (!_canProceedWithAIMove) return;

        _applyAIMove(randomMove);
        return;
      }
    }

    final movesStr = board.moveStack
        .map((mso) => StockfishService.msoToUCI(mso))
        .join(' ');
    final op = CancelableOperation<Move>.fromFuture(
      StockfishService.instance.getBestMove(
        movesStr,
        difficulty,
        customElo: appModel.customAiElo,
        searchMoves: nonRepeatingUci,
      ),
    );
    aiOperation = op;
    op.value.then((move) {
      if (!_canProceedWithAIMove || op.isCanceled) return;
      if (move.from == 0 && move.to == 0) {
        appModel.endGame();
      } else {
        _applyAIMove(move);
      }
    });
  }

  void cancelAIMove() {
    _aiDelayTimer?.cancel();
    _aiDelayTimer = null;
    if (_aiDelayCompleter != null && !_aiDelayCompleter!.isCompleted) {
      _aiDelayCompleter!.complete();
    }
    _aiDelayCompleter = null;
    aiOperation?.cancel();
    aiOperation = null;
    StockfishService.instance.stop();
  }

  void triggerAIMove() {
    _aiMove();
  }

  // ── Undo / Redo ──

  void undoMove() {
    cancelAIMove();
    appModel.haptic.light();
    board.redoStack.add(board.pop());
    if (appModel.moveMetaList.length > 1) {
      var meta = appModel.moveMetaList[appModel.moveMetaList.length - 2];
      _moveCompletion(meta, clearRedo: false, undoing: true);
    } else {
      _undoOpeningMove();
      appModel.changeTurn();
      if (appModel.isAIsTurn && !appModel.gameOver) {
        _aiMove();
      }
    }
  }

  void undoTwoMoves() {
    cancelAIMove();
    appModel.haptic.light();
    board.redoStack.add(board.pop());
    board.redoStack.add(board.pop());
    appModel.popMoveMeta();
    if (appModel.moveMetaList.length > 1) {
      _moveCompletion(
        appModel.moveMetaList[appModel.moveMetaList.length - 2],
        clearRedo: false,
        undoing: true,
        changeTurn: false,
      );
    } else {
      _undoOpeningMove();
      appModel.update();
      if (appModel.isAIsTurn && !appModel.gameOver) {
        _aiMove();
      }
    }
  }

  void _undoOpeningMove() {
    latestMove = null;
    checkHintTile = null;
    warningTile = null;
    appModel.popMoveMeta(silent: true);
    appModel.undoEndGame(silent: true);
  }

  void redoMove() {
    appModel.haptic.light();
    _moveCompletion(
      board.pushMSO(board.redoStack.removeLast()),
      clearRedo: false,
    );
  }

  void redoTwoMoves() {
    appModel.haptic.light();
    _moveCompletion(
      board.pushMSO(board.redoStack.removeLast()),
      clearRedo: false,
      updateMetaList: true,
      triggerAI: false,
    );
    _moveCompletion(
      board.pushMSO(board.redoStack.removeLast()),
      clearRedo: false,
      updateMetaList: true,
    );
  }

  // ── Promotion ──

  void promote(ChessPieceType type) {
    if (board.moveStack.isEmpty || appModel.moveMetaList.isEmpty) return;
    board.moveStack.last.movedPiece?.type = type;
    board.moveStack.last.promotionType = type;
    board.addPromotedPiece(board.moveStack.last);
    appModel.moveMetaList.last.promotionType = type;
    // Play Games: pawn promotion achievement (human player only)
    if (!appModel.isAIsTurn) {
      PlayGamesService.instance.onPawnPromotion();
    }
    _moveCompletion(appModel.moveMetaList.last, updateMetaList: false);
  }

  // ── Move Completion ──

  void _moveCompletion(
    MoveMeta meta, {
    bool clearRedo = true,
    bool undoing = false,
    bool changeTurn = true,
    bool updateMetaList = true,
    bool triggerAI = true,
  }) {
    if (clearRedo) {
      board.redoStack = [];
    }
    latestMove = meta.move;
    checkHintTile = null;
    warningTile = null;
    final nextTurn = changeTurn ? oppositePlayer(appModel.turn) : appModel.turn;

    // kingInCheck is lightweight (no push/pop), keep synchronous.
    if (board.kingInCheck(nextTurn)) {
      meta.isCheck = true;
      checkHintTile = board.kingForPlayer(nextTurn)?.tile;
      // Play Games: put opponent in check (human player's move only)
      if (!undoing && !appModel.isAIsTurn) {
        PlayGamesService.instance.onCheckDelivered();
      }
    } else {
      meta.isCheck = false;
    }

    // Capture the mover's player BEFORE changeTurn() so endGame() can
    // determine the winner correctly even after the turn has been flipped.
    // (Bug fix: endGame() uses `turn` to decide win/lose audio — if we call
    // it after changeTurn() the wrong player is reported as the winner.)
    final Player moverTurn = appModel.turn;

    // Apply all non-checkmate state changes and trigger a rebuild immediately
    // so the move animation plays without waiting for the isolate.
    if (undoing) {
      appModel.popMoveMeta(silent: true);
      appModel.undoEndGame(silent: true);
    } else if (updateMetaList) {
      appModel.pushMoveMeta(meta, silent: true);
      // Preload exit interstitial ad on the first move so it is ready if the user exits later,
      // without firing an ad request immediately on app startup.
      if (appModel.moveMetaList.length == 1) {
        AdService.instance.preloadExitInterstitialAd();
      }
    }
    if (changeTurn) {
      if (!undoing && appModel.timerMode == 'increment') {
        appModel.timerService.addIncrement(
          appModel.turn,
          appModel.timerIncrement,
        );
      }
      appModel.changeTurn(silent: true);
    }

    if (!undoing && changeTurn) {
      final isAIMove =
          appModel.playingWithAI && moverTurn != appModel.playerSide;
      final outcome = ChessNotationService.instance.evaluateOutcome(
        board.moveStack,
        allowThreefoldRepetition: !isAIMove,
      );

      if (outcome.isCheckmate) {
        meta.isCheck = false;
        meta.isCheckmate = true;
        // Pass moverTurn so endGame() sees the winner, not the post-changeTurn
        // loser. endGame() compares this against playerSide to play win/lose audio.
        appModel.endGame(silent: true, winner: moverTurn);
      } else if (outcome.isDraw) {
        meta.isCheck = false;
        meta.isStalemate = true;
        appModel.endGame(
          silent: true,
          stalemate: true,
          drawReason: outcome.drawReason,
        );
      }
    }

    appModel.update();

    // Trigger audio and haptic feedback based on move outcome
    if (!undoing) {
      if (changeTurn) {
        appModel.audio.playMoveSound(meta: meta);
      }

      final isOpponentMove =
          appModel.playingWithAI && (meta.player != appModel.playerSide);

      if (meta.isCheckmate) {
        appModel.haptic.vibrate();
      } else if (meta.isStalemate) {
        appModel.haptic.heavy();
      } else if (isOpponentMove) {
        if (meta.isCheck) {
          appModel.haptic.medium();
        } else {
          appModel.haptic.light();
        }
      } else {
        // Human move
        if (meta.isCheck) {
          appModel.haptic.heavy();
        } else if (meta.took) {
          appModel.haptic.medium();
        } else if (meta.kingCastle || meta.queenCastle) {
          appModel.haptic.doubleLight();
        } else {
          appModel.haptic.light();
        }
      }
    }

    // Trigger AI if it's now the AI's turn and the game is active.
    if (appModel.isAIsTurn && !appModel.gameOver && triggerAI) {
      _aiMove();
    }
  }

  /// Cleans up in-flight operations when discarding this controller.
  void dispose() {
    _isDisposed = true;
    cancelAIMove();
  }
}
