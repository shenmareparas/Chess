import 'package:shared_preferences/shared_preferences.dart';

import '../model/app_model.dart';

import 'chess_piece.dart';
import 'move_calculation/move_classes/move.dart';

// Constants for SharedPreferences keys
const String _playerCountKey = 'playerCount';
const String _aiDifficultyKey = 'aiDifficulty';
const String _customAiEloKey = 'customAiElo';
const String _playerSideKey = 'playerSide';
const String _selectedSideKey = 'selectedSide';
const String _selectedSideP1Key = 'selectedSideP1';
const String _timeLimitKey = 'timeLimit';
const String _player1TimeLeftMsKey = 'player1TimeLeftMs';
const String _player2TimeLeftMsKey = 'player2TimeLeftMs';
const String _gameOverKey = 'gameOver';
const String _stalemateKey = 'stalemate';
const String _movesKey = 'moves';
const String _gameStateKey = 'chess_game_state';
const String _availableUndosKey = 'availableUndos';
const String _timerIncrementKey = 'timerIncrement';
const String _timerModeKey = 'timerMode';

class GameStateStorage {
  static Future<SharedPreferences> _getPrefs() =>
      SharedPreferences.getInstance();

  static Future<void> saveGameState(AppModel appModel) async {
    if (appModel.gameOver || appModel.isExiting) return;
    final gameController = appModel.gameController;
    if (gameController == null || gameController.board.moveStack.isEmpty) {
      return;
    }

    final prefs = await _getPrefs();

    // Save move history
    var moveList = gameController.board.moveStack.map((mso) {
      if (mso.promotion) {
        return '${mso.move.from}-${mso.move.to}-${_promotionChar(mso.promotionType!)}';
      }
      return '${mso.move.from}-${mso.move.to}';
    }).toList();

    await Future.wait([
      prefs.setBool(_gameStateKey, true),
      // Save game metadata
      prefs.setInt(_playerCountKey, appModel.playerCount),
      prefs.setInt(_aiDifficultyKey, appModel.aiDifficulty),
      if (appModel.customAiElo != null)
        prefs.setInt(_customAiEloKey, appModel.customAiElo!)
      else
        prefs.remove(_customAiEloKey),
      prefs.setInt(_playerSideKey, appModel.playerSide.index),
      prefs.setInt(_selectedSideKey, appModel.selectedSide.index),
      prefs.setInt(_selectedSideP1Key, appModel.selectedSideP1.index),
      prefs.setInt(_timeLimitKey, appModel.timeLimit),
      prefs.setInt(
        _player1TimeLeftMsKey,
        appModel.player1TimeLeft.value.inMilliseconds,
      ),
      prefs.setInt(
        _player2TimeLeftMsKey,
        appModel.player2TimeLeft.value.inMilliseconds,
      ),
      prefs.setBool(_gameOverKey, appModel.gameOver),
      prefs.setBool(_stalemateKey, appModel.stalemate),
      prefs.setInt(_timerIncrementKey, appModel.timerIncrement),
      prefs.setString(_timerModeKey, appModel.timerMode),
      prefs.setStringList(_movesKey, moveList),
      // Save undo bank
      prefs.setInt(_availableUndosKey, appModel.availableUndos),
    ]);
  }

  static Future<Map<String, dynamic>?> loadGameState() async {
    final prefs = await _getPrefs();

    // Check if any game state exists or if the saved game was already over
    if (!prefs.containsKey(_gameStateKey) ||
        prefs.getBool(_gameOverKey) == true) {
      if (prefs.containsKey(_gameStateKey)) {
        await clearGameState();
      }
      return null;
    }

    try {
      final Map<String, dynamic> state = {
        'playerCount': prefs.getInt(_playerCountKey),
        'aiDifficulty': prefs.getInt(_aiDifficultyKey),
        'customAiElo': prefs.getInt(_customAiEloKey),
        'playerSide': prefs.getInt(_playerSideKey),
        'selectedSide': prefs.getInt(_selectedSideKey),
        'selectedSideP1': prefs.getInt(_selectedSideP1Key),
        'timeLimit': prefs.getInt(_timeLimitKey),
        'player1TimeLeftMs': prefs.getInt(_player1TimeLeftMsKey),
        'player2TimeLeftMs': prefs.getInt(_player2TimeLeftMsKey),
        'gameOver': prefs.getBool(_gameOverKey),
        'stalemate': prefs.getBool(_stalemateKey),
        'moves': prefs.getStringList(_movesKey),
        'availableUndos': prefs.getInt(_availableUndosKey),
        'timerIncrement': prefs.getInt(_timerIncrementKey),
        'timerMode': prefs.getString(_timerModeKey),
      };
      return state;
    } catch (_) {
      await clearGameState();
      return null;
    }
  }

  static Future<void> clearGameState() async {
    final prefs = await _getPrefs();
    await Future.wait([
      prefs.remove(_gameStateKey),
      prefs.remove(_playerCountKey),
      prefs.remove(_aiDifficultyKey),
      prefs.remove(_customAiEloKey),
      prefs.remove(_playerSideKey),
      prefs.remove(_selectedSideKey),
      prefs.remove(_selectedSideP1Key),
      prefs.remove(_timeLimitKey),
      prefs.remove(_player1TimeLeftMsKey),
      prefs.remove(_player2TimeLeftMsKey),
      prefs.remove(_gameOverKey),
      prefs.remove(_stalemateKey),
      prefs.remove(_movesKey),
      prefs.remove(_availableUndosKey),
      prefs.remove(_timerIncrementKey),
      prefs.remove(_timerModeKey),
    ]);
  }

  static Future<bool> hasSavedGame() async {
    final prefs = await _getPrefs();
    return prefs.containsKey(_gameStateKey) &&
        (prefs.getBool(_gameOverKey) != true);
  }

  /// Parses the saved moves list from the state map.
  static List<Move> parseMoves(Map<String, dynamic> state) {
    final movesJson = state['moves'] as List<dynamic>;
    return movesJson.map((m) {
      final parts = (m as String).split('-');
      final from = int.parse(parts[0]);
      final to = int.parse(parts[1]);
      ChessPieceType? promotionType;
      if (parts.length == 3) {
        promotionType = _parsePromotionChar(parts[2]);
      }
      return Move(
        from,
        to,
        promotionType: promotionType ?? ChessPieceType.promotion,
      );
    }).toList();
  }

  static String _promotionChar(ChessPieceType type) {
    switch (type) {
      case ChessPieceType.queen:
        return 'q';
      case ChessPieceType.rook:
        return 'r';
      case ChessPieceType.knight:
        return 'n';
      case ChessPieceType.bishop:
        return 'b';
      case ChessPieceType.pawn:
        return 'p';
      case ChessPieceType.king:
        return 'k';
      case ChessPieceType.promotion:
        return '';
    }
  }

  static ChessPieceType? _parsePromotionChar(String char) {
    switch (char) {
      case 'q':
        return ChessPieceType.queen;
      case 'r':
        return ChessPieceType.rook;
      case 'n':
        return ChessPieceType.knight;
      case 'b':
        return ChessPieceType.bishop;
      default:
        return null; // Or throw an error if unexpected
    }
  }
}
