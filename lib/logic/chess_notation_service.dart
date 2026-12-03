import 'package:dartchess/dartchess.dart' as dc;

import '../model/player.dart';
import 'chess_piece.dart';
import 'move_calculation/move_classes/move_meta.dart';
import 'move_calculation/move_classes/move_stack_object.dart';
import 'shared_functions.dart';
import 'stockfish_service.dart';

/// Classification of FIDE draw outcomes.
enum FideDrawReason {
  stalemate,
  threefoldRepetition,
  fiftyMoveRule,
  insufficientMaterial;

  String get description {
    switch (this) {
      case FideDrawReason.stalemate:
        return 'Stalemate';
      case FideDrawReason.threefoldRepetition:
        return 'Threefold Repetition';
      case FideDrawReason.fiftyMoveRule:
        return '50-Move Rule';
      case FideDrawReason.insufficientMaterial:
        return 'Insufficient Material';
    }
  }
}

/// Structured outcome of a position evaluation.
class PositionOutcome {
  final bool isCheckmate;
  final FideDrawReason? drawReason;

  const PositionOutcome({this.isCheckmate = false, this.drawReason});

  bool get isStalemate => drawReason == FideDrawReason.stalemate;
  bool get isDraw => drawReason != null;
  bool get isGameOver => isCheckmate || isDraw;
}

/// Service that leverages dartchess for standard FEN generation,
/// PGN export with SAN formatting, and FIDE-compliant draw evaluation.
class ChessNotationService {
  ChessNotationService._();

  static final ChessNotationService instance = ChessNotationService._();

  final List<({int key, dc.Position pos, int zobrist})> _prefixCache = [];

  int _msoKey(MoveStackObject mso) =>
      Object.hash(mso.move.from, mso.move.to, mso.promotionType);

  /// Updates [_prefixCache] to match [moveStack] from the first diverging index
  /// and returns the resulting [dc.Position].
  dc.Position _syncCache(List<MoveStackObject> moveStack) {
    int matchLen = 0;
    final minLen = moveStack.length < _prefixCache.length
        ? moveStack.length
        : _prefixCache.length;
    while (matchLen < minLen &&
        _prefixCache[matchLen].key == _msoKey(moveStack[matchLen])) {
      matchLen++;
    }

    if (matchLen < _prefixCache.length) {
      _prefixCache.removeRange(matchLen, _prefixCache.length);
    }

    dc.Position position =
        matchLen == 0 ? dc.Chess.initial : _prefixCache[matchLen - 1].pos;

    for (int i = matchLen; i < moveStack.length; i++) {
      final mso = moveStack[i];
      final uci = StockfishService.msoToUCI(mso);
      final move = parseUciMove(position, uci);
      if (move != null) {
        position = position.play(move);
      }
      _prefixCache.add((
        key: _msoKey(mso),
        pos: position,
        zobrist: position.zobristHash(),
      ));
    }

    return position;
  }

  /// Converts a UCI string to a legal [dc.Move] in the given [pos],
  /// supporting standard e1g1/e8g8 castling and normalized formats.
  dc.Move? parseUciMove(dc.Position pos, String uci) {
    try {
      final normal = dc.NormalMove.fromUci(uci);
      if (pos.isLegal(normal)) return normal;

      final normalized = pos.normalizeMove(normal);
      if (pos.isLegal(normalized)) return normalized;
    } catch (_) {}
    return null;
  }

  /// Replays a list of [MoveStackObject]s from the standard starting position
  /// and returns the resulting immutable [dc.Position].
  dc.Position replayMoves(List<MoveStackObject> moveStack) {
    return _syncCache(moveStack);
  }

  /// Evaluates checkmate and FIDE draw conditions across the entire move history.
  PositionOutcome evaluateOutcome(
    List<MoveStackObject> moveStack, {
    bool allowThreefoldRepetition = true,
  }) {
    final dc.Position position = _syncCache(moveStack);

    if (position.isCheckmate) {
      return const PositionOutcome(isCheckmate: true);
    }

    if (position.isStalemate) {
      return const PositionOutcome(drawReason: FideDrawReason.stalemate);
    }

    if (position.isInsufficientMaterial) {
      return const PositionOutcome(
        drawReason: FideDrawReason.insufficientMaterial,
      );
    }

    // 50-move rule: 100 half-moves without a pawn move or capture
    if (position.halfmoves >= 100) {
      return const PositionOutcome(drawReason: FideDrawReason.fiftyMoveRule);
    }

    // Threefold repetition: exact same position occurs >= 3 times
    if (allowThreefoldRepetition) {
      final currentHash = position.zobristHash();
      int occurrences = currentHash == dc.Chess.initial.zobristHash() ? 1 : 0;
      for (final entry in _prefixCache) {
        if (entry.zobrist == currentHash) {
          occurrences++;
          if (occurrences >= 3) {
            return const PositionOutcome(
              drawReason: FideDrawReason.threefoldRepetition,
            );
          }
        }
      }
    }

    return const PositionOutcome();
  }

  /// Returns standard UCI strings for all legal moves that do not cause a
  /// threefold repetition, or `null` if no legal move can repeat or if all
  /// legal moves repeat.
  List<String>? nonRepeatingLegalUciMoves(List<MoveStackObject> moveStack) {
    final dc.Position position = _syncCache(moveStack);
    final Map<int, int> counts = {dc.Chess.initial.zobristHash(): 1};
    bool anyTwice = false;
    for (final entry in _prefixCache) {
      final nextCount = (counts[entry.zobrist] ?? 0) + 1;
      counts[entry.zobrist] = nextCount;
      if (nextCount >= 2) {
        anyTwice = true;
      }
    }
    if (!anyTwice) return null;

    final List<String> nonRepeating = [];
    bool foundRepeating = false;

    for (final entry in position.legalMoves.entries) {
      final from = entry.key;
      final piece = position.board.pieceAt(from);
      final isPawn = piece?.role == dc.Role.pawn;

      for (final to in entry.value.squares) {
        final isPromotion =
            isPawn && (to.rank == dc.Rank.first || to.rank == dc.Rank.eighth);
        final promos = isPromotion
            ? const [
                dc.Role.queen,
                dc.Role.rook,
                dc.Role.bishop,
                dc.Role.knight,
              ]
            : const <dc.Role?>[null];

        for (final promo in promos) {
          final move = dc.NormalMove(from: from, to: to, promotion: promo);
          final nextHash = position.playUnchecked(move).zobristHash();
          if ((counts[nextHash] ?? 0) >= 2) {
            foundRepeating = true;
          } else {
            nonRepeating.add(_toStandardUci(position, move));
          }
        }
      }
    }

    if (!foundRepeating || nonRepeating.isEmpty) return null;
    return nonRepeating;
  }

  String _toStandardUci(dc.Position pos, dc.NormalMove move) {
    final piece = pos.board.pieceAt(move.from);
    if (piece != null && piece.role == dc.Role.king) {
      final targetPiece = pos.board.pieceAt(move.to);
      if (targetPiece != null &&
          targetPiece.role == dc.Role.rook &&
          targetPiece.color == piece.color) {
        if (move.from == dc.Square.e1) {
          return move.to == dc.Square.h1 ? 'e1g1' : 'e1c1';
        }
        if (move.from == dc.Square.e8) {
          return move.to == dc.Square.h8 ? 'e8g8' : 'e8c8';
        }
      }
    }
    return move.uci;
  }

  /// Checks if the current board state represents a checkmate.
  bool isCheckmate(List<MoveStackObject> moveStack) {
    return evaluateOutcome(moveStack).isCheckmate;
  }

  /// Exports the current board position as standard FEN notation.
  String exportFen(List<MoveStackObject> moveStack) {
    return replayMoves(moveStack).fen;
  }

  /// Generates a complete, standard PGN string from the game move history.
  String generatePgn({
    required List<MoveStackObject> moveStack,
    String whiteName = 'White',
    String blackName = 'Black',
    String? result, // "1-0", "0-1", "1/2-1/2", or "*"
    String? event = 'Casual Match',
    DateTime? date,
  }) {
    final matchDate = date ?? DateTime.now();
    final dateStr =
        '${matchDate.year}.${matchDate.month.toString().padLeft(2, '0')}.${matchDate.day.toString().padLeft(2, '0')}';
    final matchResult = result ?? '*';

    final buffer = StringBuffer();
    buffer.writeln('[Event "$event"]');
    buffer.writeln('[Site "Chess Offline"]');
    buffer.writeln('[Date "$dateStr"]');
    buffer.writeln('[Round "-"]');
    buffer.writeln('[White "$whiteName"]');
    buffer.writeln('[Black "$blackName"]');
    buffer.writeln('[Result "$matchResult"]');
    buffer.writeln();

    dc.Position position = dc.Chess.initial;
    int moveNumber = 1;

    for (int i = 0; i < moveStack.length; i++) {
      final mso = moveStack[i];
      final uci = StockfishService.msoToUCI(mso);
      final move = parseUciMove(position, uci);

      if (move != null) {
        final (newPos, san) = position.makeSan(move);
        position = newPos;

        if (i % 2 == 0) {
          buffer.write('$moveNumber. $san ');
        } else {
          buffer.write('$san ');
          moveNumber++;
        }
      } else {
        // Fallback if parsing fails
        if (i % 2 == 0) {
          buffer.write('$moveNumber. $uci ');
        } else {
          buffer.write('$uci ');
          moveNumber++;
        }
      }
    }

    if (matchResult != '*') {
      buffer.write(matchResult);
    }

    return buffer.toString().trim();
  }

  /// Formats [moveMetaList] into a human-readable numbered move list with game result.
  String formatMoveHistory(
    List<MoveMeta> moveMetaList, {
    required bool gameOver,
    required bool stalemate,
    required Player turn,
  }) {
    final buffer = StringBuffer();
    for (int index = 0; index < moveMetaList.length; index++) {
      final move = moveMetaList[index];
      final turnNumber = ((index + 1) / 2).ceil();
      if (index % 2 == 0) {
        buffer.write(index == 0 ? '$turnNumber. ' : '\n$turnNumber. ');
      }
      buffer.write(formatMoveMeta(move));
      if (index % 2 == 0) {
        buffer.write(' ');
      }
    }
    if (gameOver) {
      if (turn == Player.player1) {
        buffer.write(' ');
      }
      if (stalemate) {
        buffer.write('  ½-½');
      } else {
        buffer.write(turn == Player.player2 ? '  1-0' : '  0-1');
      }
    }
    return buffer.toString();
  }

  String formatMoveMeta(MoveMeta meta) {
    final String move;
    if (meta.kingCastle) {
      move = 'O-O';
    } else if (meta.queenCastle) {
      move = 'O-O-O';
    } else {
      final ambiguity = StringBuffer();
      if (meta.rowIsAmbiguous) {
        ambiguity.write(_colToChar(tileToCol(meta.move?.from ?? 0)));
      }
      if (meta.colIsAmbiguous) {
        ambiguity.write('${8 - tileToRow(meta.move?.from ?? 0)}');
      }
      final takeString = meta.took ? 'x' : '';
      final promotion = meta.promotion
          ? '=${_pieceToChar(meta.promotionType ?? ChessPieceType.promotion)}'
          : '';
      final row = '${8 - tileToRow(meta.move?.to ?? 0)}';
      final col = _colToChar(tileToCol(meta.move?.to ?? 0));
      move =
          '${_pieceToChar(meta.type ?? ChessPieceType.promotion)}$ambiguity$takeString$col$row$promotion';
    }
    final check = meta.isCheck ? '+' : '';
    final checkmate = meta.isCheckmate && !meta.isStalemate ? '#' : '';
    return '$move$check$checkmate';
  }

  String _pieceToChar(ChessPieceType type) {
    switch (type) {
      case ChessPieceType.king:
        return 'K';
      case ChessPieceType.queen:
        return 'Q';
      case ChessPieceType.rook:
        return 'R';
      case ChessPieceType.bishop:
        return 'B';
      case ChessPieceType.knight:
        return 'N';
      case ChessPieceType.pawn:
        return '';
      default:
        return '?';
    }
  }

  String _colToChar(int col) => String.fromCharCode(97 + col);
}
