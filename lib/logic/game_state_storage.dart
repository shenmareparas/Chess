import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../model/match_snapshot.dart';

/// Orders writes, deletes and reads even when lifecycle callbacks overlap.
class GameStateStorage {
  static const _key = 'chess_game_state';
  // timerMode and timerIncrement also serve as global preferences in build 18.
  static const _legacyMatchKeys = [
    'playerCount',
    'aiDifficulty',
    'customAiElo',
    'playerSide',
    'selectedSide',
    'selectedSideP1',
    'timeLimit',
    'player1TimeLeftMs',
    'player2TimeLeftMs',
    'gameOver',
    'stalemate',
    'moves',
    'availableUndos',
    'firstMatch',
  ];
  static Future<void> _removeLegacyFields(SharedPreferences prefs) async {
    await Future.wait([
      for (final key in _legacyMatchKeys)
        if (prefs.containsKey(key)) prefs.remove(key),
    ]);
  }

  static Future<void> _pending = Future.value();

  static Future<T> _ordered<T>(Future<T> Function(SharedPreferences) action) {
    final result = _pending.then(
      (_) async => action(await SharedPreferences.getInstance()),
    );
    // A failure is returned to its caller but must not block later operations.
    _pending = result.then<void>(
      (_) {},
      onError: (Object error, StackTrace stack) {},
    );
    return result;
  }

  static Future<void> saveGameState(MatchSnapshot snapshot) =>
      _ordered((prefs) async {
        if (!await prefs.setString(_key, snapshot.encode()))
          throw StateError('Could not save match');
      });

  static Future<MatchSnapshot?> loadGameState() => _ordered((prefs) async {
    final stored = prefs.get(_key);
    if (stored == null) return null;
    try {
      final Map<String, dynamic> data;
      if (stored == true) {
        // Build 18 stored a marker and individual fields. Leave menu preferences intact.
        if (prefs.get('gameOver') == true) return null;
        data = {
          for (final key in [
            ..._legacyMatchKeys,
            'timerMode',
            'timerIncrement',
          ])
            key: prefs.get(key),
        };
      } else {
        data = jsonDecode(stored as String) as Map<String, dynamic>;
        if (data['version'] != 2) return null;
      }
      final snapshot = MatchSnapshot.decode(data);
      if (snapshot.validatedMoves.isEmpty) return null;
      // Freeze the legacy clock settings before a menu edit can overwrite them.
      if (stored == true && await prefs.setString(_key, snapshot.encode())) {
        await _removeLegacyFields(prefs);
      }
      return snapshot;
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  });

  static Future<void> clearGameState() => _ordered((prefs) async {
    if (prefs.containsKey(_key) && !await prefs.remove(_key))
      throw StateError('Could not clear match');
    await _removeLegacyFields(prefs);
  });

  static Future<bool> hasSavedGame() async => await loadGameState() != null;
}
