import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../lib/logic/ad_service.dart';
import '../lib/logic/chess_piece.dart';
import '../lib/logic/game_state_storage.dart';
import '../lib/model/app_model.dart';
import '../lib/model/user_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'dailyPracticeNotification': false,
    });
    AdService.instance.setAdFree(true);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('org.lichess/sound_effect'),
          (MethodCall methodCall) async => null,
        );
  });

  Future<AppModel> createModel() async {
    final prefs = UserPreferences();
    await prefs.load();
    final model = AppModel(prefs: prefs)..playerCount = 2;
    addTearDown(model.dispose);
    return model;
  }

  for (final index in [-1, 0]) {
    test(
      'lifecycle save preserves live moves at review index $index',
      () async {
        final model = await createModel();
        model.newGame();
        model.executeBoardMove(52, 36);
        model.executeBoardMove(12, 28);
        model.setHistoryViewIndex(index);
        model.saveGameStateImmediate();
        await Future<void>.delayed(Duration.zero);
        final restored = await createModel();
        await restored.restoreGameState();
        expect(restored.moveMetaList.length, 2);
        expect(model.historyViewIndex, index);
      },
    );
  }

  test('undo to zero removes an older save', () async {
    final model = await createModel();
    model.newGame();
    model.executeBoardMove(52, 36);
    await model.saveGameStateImmediate();
    model.gameController!.undoMove();
    await model.saveAndExitChessView();
    expect(await GameStateStorage.hasSavedGame(), isFalse);
  });

  test('clearing a match preserves clock defaults', () async {
    final model = await createModel();
    await model.prefs.setTimerIncrement(5);
    await model.prefs.setTimerMode('delay');
    await GameStateStorage.clearGameState();
    final fresh = await createModel();
    expect(fresh.timerIncrement, 5);
    expect(fresh.timerMode, 'delay');
  });

  test('restore preserves exact clock time and independent defaults', () async {
    final model = await createModel();
    await model.prefs.setTimerMode('delay');
    model.timerService.configure(5);
    model.newGame();
    model.executeBoardMove(52, 36);
    model.pauseTimer();
    model.player1TimeLeft.value = const Duration(seconds: 37);
    await model.saveAndExitChessView();
    await model.prefs.setTimerMode('increment');
    final fresh = await createModel();
    await fresh.restoreGameState();
    expect(fresh.player1TimeLeft.value.inSeconds, 37);
    expect(fresh.timerService.timerMode, 'delay');
    expect(fresh.prefs.timerMode, 'increment');
  });

  test('queued clear wins over a pending lifecycle write', () async {
    final model = await createModel();
    model.newGame();
    model.executeBoardMove(52, 36);
    await Future.wait([model.saveGameStateImmediate(), model.exitChessView()]);
    expect(await GameStateStorage.hasSavedGame(), isFalse);
  });

  test('invalid saved data leaves the live session intact', () async {
    final model = await createModel();
    model.newGame();
    model.executeBoardMove(52, 36);
    await model.saveGameStateImmediate();
    final prefs = await SharedPreferences.getInstance();
    const key = 'chess_game_state';
    final data = jsonDecode(prefs.getString(key)!) as Map<String, dynamic>;
    final session = model.gameSessionKey;
    for (final invalid in [
      {
        ...data,
        'moves': ['52-99'],
      },
      {
        ...data,
        'moves': ['52-20'],
      },
      {
        ...data,
        'moves': ['oops'],
      },
      {...data, 'playerSide': 10},
      {...data, 'timeLimit': null},
      {...data, 'version': 999},
    ]) {
      await prefs.setString(key, jsonEncode(invalid));
      expect(await GameStateStorage.hasSavedGame(), isFalse);
      await model.restoreGameState();
      expect(model.gameSessionKey, same(session));
    }
  });

  test(
    'debounced save during review preserves castling and live pieces',
    () async {
      final model = await createModel();
      model.newGame();
      for (final move in [
        (52, 36),
        (12, 28),
        (62, 45),
        (1, 18),
        (61, 34),
        (6, 21),
        (60, 62),
      ]) {
        model.executeBoardMove(move.$1, move.$2);
      }
      final live = model.gameController!.liveBoard;
      model.setHistoryViewIndex(0);
      expect(live.moveStack.length, 7);
      expect(model.boardMoveCount, 1);
      await Future<void>.delayed(const Duration(milliseconds: 450));
      final restored = await createModel();
      await restored.restoreGameState();
      expect(restored.boardMoveCount, 7);
      expect(
        restored.gameController!.board.tiles[62]?.type,
        ChessPieceType.king,
      );
      expect(
        restored.gameController!.board.tiles[61]?.type,
        ChessPieceType.rook,
      );
      model.setHistoryViewIndex(null);
      expect(model.gameController!.board, same(live));
    },
  );

  test('review saves underpromotion, ignores undone continuation', () async {
    final model = await createModel();
    model.newGame();
    for (final move in [
      (48, 32),
      (15, 31),
      (32, 24),
      (31, 39),
      (24, 16),
      (39, 47),
      (16, 9),
      (47, 54),
    ]) {
      model.executeBoardMove(move.$1, move.$2);
    }
    model.gameController!.executeMove(
      9,
      0,
      promotionType: ChessPieceType.knight,
    );
    model.executeBoardMove(12, 28);
    model.undo();
    model.setHistoryViewIndex(-1);
    await model.saveAndExitChessView();
    final restored = await createModel();
    await restored.restoreGameState();
    expect(restored.boardMoveCount, 9);
    expect(
      restored.gameController!.board.tiles[0]?.type,
      ChessPieceType.knight,
    );
  });

  test('legacy match migrates without overwriting timer defaults', () async {
    SharedPreferences.setMockInitialValues({
      'chess_game_state': true,
      'playerCount': 2,
      'aiDifficulty': 3,
      'playerSide': 0,
      'selectedSide': 0,
      'timeLimit': 3,
      'timerIncrement': 5,
      'timerMode': 'delay',
      'player1TimeLeftMs': 95490,
      'player2TimeLeftMs': 90000,
      'moves': ['52-36'],
    });
    expect(await GameStateStorage.hasSavedGame(), isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.containsKey('moves'), isFalse);
    expect(prefs.getInt('timerIncrement'), 5);
    await prefs.setString('timerMode', 'increment');
    final model = await createModel();
    await model.restoreGameState();
    expect(model.timerService.timerMode, 'delay');
    expect(model.timerMode, 'increment');
    expect(model.player1TimeLeft.value.inMilliseconds, 95490);
    expect(model.boardMoveCount, 1);
  });

  test('exiting during turn playback cancels the next animation', () async {
    final model = await createModel();
    model.newGame();
    model.executeBoardMove(52, 36);
    model.executeBoardMove(12, 28);
    model.selectHistoryTurn(0);
    expect(model.boardMoveCount, 0);
    await model.saveAndExitChessView();
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(model.boardMoveCount, 0);
    final fresh = await createModel();
    await fresh.restoreGameState();
    expect(fresh.boardMoveCount, 2);
  });

  test(
    'replaying a different branch after undo writes only the active line',
    () async {
      final model = await createModel();
      model.newGame();
      model.executeBoardMove(52, 36);
      model.executeBoardMove(12, 28);
      await model.saveGameStateImmediate();
      model.undo();
      model.executeBoardMove(10, 26);
      await model.saveGameStateImmediate();
      final saved = await GameStateStorage.loadGameState();
      expect(saved?.moves, ['52-36', '10-26']);
      expect(model.canRedo, isFalse);
    },
  );
}
