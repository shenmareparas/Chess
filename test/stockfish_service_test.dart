import 'package:flutter_test/flutter_test.dart';

import '../lib/logic/chess_board.dart';
import '../lib/logic/chess_piece.dart';
import '../lib/logic/move_calculation/move_classes/move.dart';
import '../lib/logic/move_calculation/move_classes/move_record.dart';
import '../lib/logic/stockfish_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('StockfishService UCI Translation Tests', () {
    test('Standard pawn move converts to UCI', () {
      // e2 (row 6, col 4 => tile 6*8+4 = 52) to e4 (row 4, col 4 => tile 4*8+4 = 36)
      final record = MoveRecord(Move(52, 36), null, null, null);
      expect(StockfishService.moveRecordToUci(record), 'e2e4');
    });

    test('Knight move converts to UCI', () {
      // g1 (row 7, col 6 => tile 7*8+6 = 62) to f3 (row 5, col 5 => tile 5*8+5 = 45)
      final record = MoveRecord(Move(62, 45), null, null, null);
      expect(StockfishService.moveRecordToUci(record), 'g1f3');
    });

    test('White kingside castling converts to e1g1', () {
      final record = MoveRecord(Move(60, 63), null, null, null)..castled = true;
      expect(StockfishService.moveRecordToUci(record), 'e1g1');
    });

    test('White queenside castling converts to e1c1', () {
      final record = MoveRecord(Move(60, 56), null, null, null)..castled = true;
      expect(StockfishService.moveRecordToUci(record), 'e1c1');
    });

    test('Black kingside castling converts to e8g8', () {
      final record = MoveRecord(Move(4, 7), null, null, null)..castled = true;
      expect(StockfishService.moveRecordToUci(record), 'e8g8');
    });

    test('Black queenside castling converts to e8c8', () {
      final record = MoveRecord(Move(4, 0), null, null, null)..castled = true;
      expect(StockfishService.moveRecordToUci(record), 'e8c8');
    });

    test('Pawn promotion to queen converts to UCI with q suffix', () {
      // a7 (row 1, col 0 => tile 1*8+0 = 8) to a8 (row 0, col 0 => tile 0)
      final record = MoveRecord(Move(8, 0), null, null, null)
        ..promotion = true
        ..promotionType = ChessPieceType.queen;
      expect(StockfishService.moveRecordToUci(record), 'a7a8q');
    });

    test('Pawn promotion to knight converts to UCI with n suffix', () {
      final record = MoveRecord(Move(8, 0), null, null, null)
        ..promotion = true
        ..promotionType = ChessPieceType.knight;
      expect(StockfishService.moveRecordToUci(record), 'a7a8n');
    });

    test(
      'StockfishService.instance dispose does not throw when idle',
      () async {
        await expectLater(StockfishService.instance.dispose(), completes);
      },
    );

    test(
      'isLegalMoveSequence accepts valid promotion and rejects illegal moves',
      () {
        // Quick promotion line: 1. a4 b5 2. axb5 a6 3. bxa6 Nc6 4. a7 Rb8 5. axb8=N
        expect(
          StockfishService.isLegalMoveSequence(
            'a2a4 b7b5 a4b5 a7a6 b5a6 b8c6 a6a7 a8b8 a7b8n',
          ),
          isTrue,
        );
        expect(StockfishService.isLegalMoveSequence('e2e4 e7e5 e1e8'), isFalse);
        expect(StockfishService.isLegalMoveSequence('e2e4 invalid'), isFalse);
      },
    );

    test(
      'ChessBoard.push with explicit promotionType preserves promoted type',
      () {
        final board = ChessBoard();
        // Play 1. a4 b5 2. axb5 a6 3. bxa6 Nc6 4. a7 Rb8 5. axb8=N
        for (final (from, to) in [
          (48, 32), // a2 -> a4
          (9, 25), // b7 -> b5
          (32, 25), // a4xb5
          (8, 16), // a7 -> a6
          (25, 16), // b5xa6
          (1, 18), // b8 -> c6
          (16, 8), // a6 -> a7
          (0, 1), // a8 -> b8
        ]) {
          board.push(Move(from, to), getMeta: true);
        }

        final promoMove = Move(8, 1, promotionType: ChessPieceType.knight);
        final meta = board.push(
          promoMove,
          getMeta: true,
          promotionType: promoMove.promotionType,
        );

        expect(meta.promotion, isTrue);
        expect(board.moveStack.last.movedPiece?.type, ChessPieceType.knight);
        expect(StockfishService.moveRecordToUci(board.moveStack.last), 'a7b8n');
      },
    );

    test('isLegalMoveSequence incremental prefix cache validates extending and reset sequences', () {
      expect(StockfishService.isLegalMoveSequence('e2e4'), isTrue);
      expect(StockfishService.isLegalMoveSequence('e2e4 e7e5'), isTrue);
      expect(StockfishService.isLegalMoveSequence('e2e4 e7e5 g1f3'), isTrue);
      // Same string hits fast path
      expect(StockfishService.isLegalMoveSequence('e2e4 e7e5 g1f3'), isTrue);
      // Illegal extension must fail without corrupting valid prefix
      expect(
        StockfishService.isLegalMoveSequence('e2e4 e7e5 g1f3 e1e8'),
        isFalse,
      );
      // Different opening line resets cache cleanly
      expect(StockfishService.isLegalMoveSequence('d2d4 d7d5'), isTrue);
      expect(StockfishService.isLegalMoveSequence(''), isTrue);
    });
  });
}
