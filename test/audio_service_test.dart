import 'package:flutter_test/flutter_test.dart';

import '../lib/logic/audio_service.dart';
import '../lib/logic/chess_piece.dart';
import '../lib/logic/move_calculation/move_classes/move.dart';
import '../lib/logic/move_calculation/move_classes/move_meta.dart';
import '../lib/model/player.dart';

void main() {
  group('AudioService.soundKeyForMove', () {
    MoveMeta createMeta({
      bool took = false,
      bool kingCastle = false,
      bool queenCastle = false,
      bool promotion = false,
      bool isCheck = false,
      bool isCheckmate = false,
    }) {
      return MoveMeta(Move(0, 1), Player.player1, ChessPieceType.pawn)
        ..took = took
        ..kingCastle = kingCastle
        ..queenCastle = queenCastle
        ..promotion = promotion
        ..isCheck = isCheck
        ..isCheckmate = isCheckmate;
    }

    test('returns move for null or standard move', () {
      expect(AudioService.soundKeyForMove(null), 'move');
      expect(AudioService.soundKeyForMove(createMeta()), 'move');
    });

    test('returns capture when took is true', () {
      expect(AudioService.soundKeyForMove(createMeta(took: true)), 'capture');
    });

    test('returns castle for king or queen castle', () {
      expect(
        AudioService.soundKeyForMove(createMeta(kingCastle: true)),
        'castle',
      );
      expect(
        AudioService.soundKeyForMove(createMeta(queenCastle: true)),
        'castle',
      );
    });

    test('returns promote for promotion, taking precedence over capture', () {
      expect(
        AudioService.soundKeyForMove(createMeta(promotion: true, took: true)),
        'promote',
      );
    });

    test('returns check for check or checkmate, taking highest precedence', () {
      expect(
        AudioService.soundKeyForMove(
          createMeta(isCheck: true, promotion: true, took: true),
        ),
        'check',
      );
      expect(
        AudioService.soundKeyForMove(
          createMeta(isCheckmate: true, kingCastle: true),
        ),
        'check',
      );
    });
  });
}
