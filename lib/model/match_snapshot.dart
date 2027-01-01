import 'dart:convert';

import 'package:dartchess/dartchess.dart' as dc;

import '../logic/chess_notation_service.dart';
import '../logic/chess_piece.dart';
import '../logic/move_calculation/move_classes/move.dart';
import '../logic/move_calculation/move_classes/move_record.dart';

/// Immutable live game, independent of the board's review cursor.
class MatchSnapshot {
  final int playerCount;
  final int aiDifficulty;
  final int? customAiElo;
  final int playerSide;
  final int selectedSide;
  final int selectedSideP1;
  final int timeLimit;
  final int player1TimeLeftMs;
  final int player2TimeLeftMs;
  final int availableUndos;
  final int timerIncrement;
  final String timerMode;
  final bool firstMatch;
  final int? player1DelayMs;
  final int? player2DelayMs;

  final List<String> moves;
  MatchSnapshot({
    required this.playerCount,
    required this.aiDifficulty,
    required this.customAiElo,
    required this.playerSide,
    required this.selectedSide,
    required this.selectedSideP1,
    required this.timeLimit,
    required this.player1TimeLeftMs,
    required this.player2TimeLeftMs,
    required this.availableUndos,
    required this.timerIncrement,
    required this.timerMode,
    required this.firstMatch,
    required this.player1DelayMs,
    required this.player2DelayMs,

    required Iterable<String> moves,
  }) : moves = List.unmodifiable(moves);

  static String encodeMove(MoveRecord record) {
    final move = record.move;
    final promotion = record.promotionType;
    final suffix = record.promotion && promotion != null
        ? '-${_promotionChar(promotion)}'
        : '';
    return '${move.from}-${move.to}$suffix';
  }

  String encode() => jsonEncode({
    'version': 2,
    'playerCount': playerCount,
    'aiDifficulty': aiDifficulty,
    'customAiElo': customAiElo,
    'playerSide': playerSide,
    'selectedSide': selectedSide,
    'selectedSideP1': selectedSideP1,
    'timeLimit': timeLimit,
    'player1TimeLeftMs': player1TimeLeftMs,
    'player2TimeLeftMs': player2TimeLeftMs,
    'availableUndos': availableUndos,
    'timerIncrement': timerIncrement,
    'timerMode': timerMode,
    'firstMatch': firstMatch,
    'player1DelayMs': player1DelayMs,
    'player2DelayMs': player2DelayMs,

    'moves': moves,
  });

  factory MatchSnapshot.decode(Map<String, dynamic> data) {
    final snapshot = MatchSnapshot(
      playerCount: data['playerCount'] as int,
      aiDifficulty: data['aiDifficulty'] as int,
      customAiElo: data['customAiElo'] as int?,
      playerSide: data['playerSide'] as int,
      selectedSide: data['selectedSide'] as int,
      selectedSideP1: data['selectedSideP1'] as int? ?? 0,
      timeLimit: data['timeLimit'] as int,
      player1TimeLeftMs: data['player1TimeLeftMs'] as int,
      player2TimeLeftMs: data['player2TimeLeftMs'] as int,
      availableUndos: data['availableUndos'] as int? ?? 1,
      timerIncrement: data['timerIncrement'] as int? ?? 0,
      timerMode: data['timerMode'] as String? ?? 'increment',
      firstMatch: data['firstMatch'] as bool? ?? true,
      player1DelayMs: data['player1DelayMs'] as int?,
      player2DelayMs: data['player2DelayMs'] as int?,

      moves: (data['moves'] as List).cast<String>(),
    );
    if (![1, 2].contains(snapshot.playerCount) ||
        ![0, 1].contains(snapshot.playerSide) ||
        ![0, 1, 2].contains(snapshot.selectedSide) ||
        ![0, 1, 2].contains(snapshot.selectedSideP1) ||
        !['increment', 'delay'].contains(snapshot.timerMode) ||
        snapshot.aiDifficulty < 1 ||
        snapshot.aiDifficulty > 6 ||
        snapshot.timeLimit < 0 ||
        snapshot.timerIncrement < 0 ||
        snapshot.player1TimeLeftMs < 0 ||
        snapshot.player2TimeLeftMs < 0 ||
        (snapshot.player1DelayMs ?? 0) < 0 ||
        (snapshot.player2DelayMs ?? 0) < 0 ||
        snapshot.moves.isEmpty) {
      throw const FormatException('Invalid match settings');
    }
    return snapshot;
  }

  late final List<Move> validatedMoves = List.unmodifiable(_parseMoves());

  List<Move> _parseMoves() {
    dc.Position position = dc.Chess.initial;
    String square(int tile) =>
        '${String.fromCharCode(97 + tile % 8)}${8 - tile ~/ 8}';
    final pattern = RegExp(r'^(\d{1,2})-(\d{1,2})(?:-([qrbn]))?$');
    return moves.map((encoded) {
      final match = pattern.firstMatch(encoded);
      if (match == null) throw const FormatException('Invalid move format');
      final from = int.parse(match[1]!);
      final to = int.parse(match[2]!);
      if (from > 63 || to > 63) throw const FormatException('Invalid square');
      final suffix = match[3] ?? '';
      final uci = '${square(from)}${square(to)}$suffix';
      final legal = ChessNotationService.instance.parseUciMove(position, uci);
      if (legal == null) throw const FormatException('Illegal saved move');
      position = position.play(legal);
      return Move(
        from,
        to,
        promotionType: _promotions[suffix] ?? ChessPieceType.promotion,
      );
    }).toList();
  }

  static const _promotions = {
    'q': ChessPieceType.queen,
    'r': ChessPieceType.rook,
    'n': ChessPieceType.knight,
    'b': ChessPieceType.bishop,
  };
  static String _promotionChar(ChessPieceType type) =>
      _promotions.keys.firstWhere((key) => _promotions[key] == type);
}
