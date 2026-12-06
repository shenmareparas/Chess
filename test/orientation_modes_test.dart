import 'package:chessground/chessground.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartchess/dartchess.dart' as dc;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../lib/logic/ad_service.dart';
import '../lib/logic/chess_piece.dart';
import '../lib/logic/move_calculation/move_classes/move.dart';
import '../lib/logic/move_calculation/move_classes/move_meta.dart';
import '../lib/model/app_model.dart';
import '../lib/model/player.dart';
import '../lib/model/user_preferences.dart';
import '../lib/views/chess_view.dart';
import '../lib/views/components/chess_view/captured_pieces_row.dart';
import '../lib/views/components/chess_view/promotion_dialog.dart';
import '../lib/views/components/settings_view/orientation_mode_picker.dart';
import '../lib/views/components/settings_view/toggle.dart';

Future<AppModel> _createModel({
  required int playerCount,
  required Player side,
  bool enableRotation = false,
  bool enablePieceRotation = false,
  bool flipOpponentPieces = false,
}) async {
  final prefs = UserPreferences();
  await prefs.load();
  await prefs.setEnableRotation(enableRotation);
  await prefs.setEnablePieceRotation(enablePieceRotation);
  await prefs.setFlipOpponentPieces(flipOpponentPieces);

  final appModel = AppModel(prefs: prefs);
  appModel.setPlayerCount(playerCount);
  if (playerCount == 1) {
    appModel.setPlayerSide(side);
  } else {
    appModel.setPlayerSideP1(side);
  }
  return appModel;
}

Future<void> _pumpChessView(WidgetTester tester, AppModel appModel) async {
  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: appModel,
      child: CupertinoApp(
        home: MediaQuery(
          data: const MediaQueryData(size: Size(390, 844)),
          child: Scaffold(body: ChessView(appModel)),
        ),
      ),
    ),
  );
  // Drain post-frame newGame() and its 50ms animateBoardRotation timer.
  await tester.pump(const Duration(milliseconds: 100));
}

Future<int> _pumpPromotionAndGetTurns(
  WidgetTester tester,
  AppModel appModel,
) async {
  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: appModel,
      child: CupertinoApp(home: Scaffold(body: PromotionDialog(appModel))),
    ),
  );
  await tester.pump(const Duration(milliseconds: 100));
  return tester.widget<RotatedBox>(find.byType(RotatedBox)).quarterTurns;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AdService.instance.setAdFree(true);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('org.lichess/sound_effect'),
          (MethodCall methodCall) async => null,
        );
  });

  group('1P vs AI orientation, captured pieces, and promotion', () {
    testWidgets('Human as White keeps White at bottom and facingUser', (
      tester,
    ) async {
      final appModel = await _createModel(
        playerCount: 1,
        side: Player.player1,
        enablePieceRotation: true,
      );
      await _pumpChessView(tester, appModel);

      final board = tester.widget<Chessboard>(find.byType(Chessboard));
      expect(board.orientation, dc.Side.white);
      expect(
        board.settings.pieceOrientationBehavior,
        PieceOrientationBehavior.facingUser,
      );

      final pills = tester
          .widgetList<CapturedPiecesRow>(find.byType(CapturedPiecesRow))
          .toList();
      expect(pills, hasLength(2));
      expect(
        pills[0].player,
        Player.player1,
      ); // Top: White's captured pieces (captured by Black)
      expect(
        pills[1].player,
        Player.player2,
      ); // Bottom: Black's captured pieces (captured by White)
      expect(pills[0].rotatePieces, isFalse);
      expect(pills[1].rotatePieces, isFalse);

      expect(await _pumpPromotionAndGetTurns(tester, appModel), 0);
    });

    testWidgets('Human as Black puts Black at bottom and facingUser', (
      tester,
    ) async {
      final appModel = await _createModel(
        playerCount: 1,
        side: Player.player2,
        enablePieceRotation: true,
      );
      await _pumpChessView(tester, appModel);

      final board = tester.widget<Chessboard>(find.byType(Chessboard));
      expect(board.orientation, dc.Side.black);
      expect(
        board.settings.pieceOrientationBehavior,
        PieceOrientationBehavior.facingUser,
      );

      final pills = tester
          .widgetList<CapturedPiecesRow>(find.byType(CapturedPiecesRow))
          .toList();
      expect(pills, hasLength(2));
      expect(
        pills[0].player,
        Player.player2,
      ); // Top: Black's captured pieces (captured by White)
      expect(
        pills[1].player,
        Player.player1,
      ); // Bottom: White's captured pieces (captured by Black)
      expect(pills[0].rotatePieces, isFalse);
      expect(pills[1].rotatePieces, isFalse);

      appModel.turn = Player.player2;
      expect(await _pumpPromotionAndGetTurns(tester, appModel), 0);
      appModel.gameController?.cancelAIMove();
      await tester.pump(const Duration(milliseconds: 500));
    });
  });

  group('2P Auto-Rotate Board mode', () {
    testWidgets(
      'Board and captured pieces flip each turn with upright pieces',
      (tester) async {
        final appModel = await _createModel(
          playerCount: 2,
          side: Player.player1,
          enableRotation: true,
        );
        await _pumpChessView(tester, appModel);

        // White's turn
        var board = tester.widget<Chessboard>(find.byType(Chessboard));
        expect(board.orientation, dc.Side.white);
        expect(
          board.settings.pieceOrientationBehavior,
          PieceOrientationBehavior.facingUser,
        );
        var pills = tester
            .widgetList<CapturedPiecesRow>(find.byType(CapturedPiecesRow))
            .toList();
        expect(pills[0].player, Player.player1);
        expect(pills[1].player, Player.player2);
        expect(pills[0].rotatePieces, isFalse);

        // Black's turn
        appModel.turn = Player.player2;
        appModel.update();
        await tester.pump();

        board = tester.widget<Chessboard>(find.byType(Chessboard));
        expect(board.orientation, dc.Side.black);
        expect(
          board.settings.pieceOrientationBehavior,
          PieceOrientationBehavior.facingUser,
        );
        pills = tester
            .widgetList<CapturedPiecesRow>(find.byType(CapturedPiecesRow))
            .toList();
        expect(pills[0].player, Player.player2);
        expect(pills[1].player, Player.player1);
        expect(pills[0].rotatePieces, isFalse);

        expect(await _pumpPromotionAndGetTurns(tester, appModel), 0);
      },
    );
  });

  group('2P Flip Pieces Each Turn mode', () {
    testWidgets(
      'Player 1 = White keeps White at bottom and rotates for Black',
      (tester) async {
        final appModel = await _createModel(
          playerCount: 2,
          side: Player.player1,
          enablePieceRotation: true,
        );
        await _pumpChessView(tester, appModel);

        // White's turn (bottom player)
        var board = tester.widget<Chessboard>(find.byType(Chessboard));
        expect(board.orientation, dc.Side.white);
        expect(
          board.settings.pieceOrientationBehavior,
          PieceOrientationBehavior.sideToPlay,
        );
        var pills = tester
            .widgetList<CapturedPiecesRow>(find.byType(CapturedPiecesRow))
            .toList();
        expect(pills[0].player, Player.player1);
        expect(pills[1].player, Player.player2);
        expect(pills[0].rotatePieces, isFalse);

        // Black's turn (top player)
        appModel.turn = Player.player2;
        appModel.update();
        await tester.pump();

        board = tester.widget<Chessboard>(find.byType(Chessboard));
        expect(board.orientation, dc.Side.white);
        pills = tester
            .widgetList<CapturedPiecesRow>(find.byType(CapturedPiecesRow))
            .toList();
        expect(pills[0].rotatePieces, isTrue);
        expect(pills[1].rotatePieces, isTrue);

        // Top player promotes -> dialog inverted
        expect(await _pumpPromotionAndGetTurns(tester, appModel), 2);
      },
    );

    testWidgets(
      'Player 1 = Black keeps Black at bottom and rotates for White',
      (tester) async {
        final appModel = await _createModel(
          playerCount: 2,
          side: Player.player2,
          enablePieceRotation: true,
        );
        await _pumpChessView(tester, appModel);

        // White's turn (top player)
        var board = tester.widget<Chessboard>(find.byType(Chessboard));
        expect(board.orientation, dc.Side.black);
        expect(
          board.settings.pieceOrientationBehavior,
          PieceOrientationBehavior.sideToPlay,
        );
        var pills = tester
            .widgetList<CapturedPiecesRow>(find.byType(CapturedPiecesRow))
            .toList();
        expect(pills[0].player, Player.player2);
        expect(pills[1].player, Player.player1);
        expect(pills[0].rotatePieces, isTrue);
        expect(pills[1].rotatePieces, isTrue);

        // Black's turn (bottom player)
        appModel.turn = Player.player2;
        appModel.update();
        await tester.pump();

        board = tester.widget<Chessboard>(find.byType(Chessboard));
        expect(board.orientation, dc.Side.black);
        pills = tester
            .widgetList<CapturedPiecesRow>(find.byType(CapturedPiecesRow))
            .toList();
        expect(pills[0].rotatePieces, isFalse);
        expect(pills[1].rotatePieces, isFalse);

        // Bottom player promotes -> dialog upright
        expect(await _pumpPromotionAndGetTurns(tester, appModel), 0);
        // Top player promotes -> dialog inverted
        appModel.turn = Player.player1;
        expect(await _pumpPromotionAndGetTurns(tester, appModel), 2);
      },
    );
  });

  group('2P Flip Opponent Pieces mode', () {
    testWidgets(
      'Player 1 = Black uses opponentUpsideDown and inverts White promotion',
      (tester) async {
        final appModel = await _createModel(
          playerCount: 2,
          side: Player.player2,
          flipOpponentPieces: true,
        );
        await _pumpChessView(tester, appModel);

        final board = tester.widget<Chessboard>(find.byType(Chessboard));
        expect(board.orientation, dc.Side.black);
        expect(
          board.settings.pieceOrientationBehavior,
          PieceOrientationBehavior.opponentUpsideDown,
        );

        final pills = tester
            .widgetList<CapturedPiecesRow>(find.byType(CapturedPiecesRow))
            .toList();
        expect(
          pills[0].player,
          Player.player2,
        ); // Top: Black's captured pieces (captured by White)
        expect(
          pills[1].player,
          Player.player1,
        ); // Bottom: White's captured pieces (captured by Black)
        expect(pills[0].rotatePieces, isTrue);

        // White (top) promotes -> inverted
        expect(await _pumpPromotionAndGetTurns(tester, appModel), 2);

        // Black (bottom) promotes -> upright
        appModel.turn = Player.player2;
        expect(await _pumpPromotionAndGetTurns(tester, appModel), 0);
      },
    );
  });

  group('2P with all rotation disabled and History review', () {
    testWidgets('Player 1 = Black keeps Black at bottom with facingUser', (
      tester,
    ) async {
      final appModel = await _createModel(playerCount: 2, side: Player.player2);
      await _pumpChessView(tester, appModel);

      final board = tester.widget<Chessboard>(find.byType(Chessboard));
      expect(board.orientation, dc.Side.black);
      expect(
        board.settings.pieceOrientationBehavior,
        PieceOrientationBehavior.facingUser,
      );
      final pills = tester
          .widgetList<CapturedPiecesRow>(find.byType(CapturedPiecesRow))
          .toList();
      expect(pills[0].rotatePieces, isFalse);

      expect(await _pumpPromotionAndGetTurns(tester, appModel), 0);
    });

    testWidgets('History review locks orientation to Player 1 and facingUser', (
      tester,
    ) async {
      final appModel = await _createModel(
        playerCount: 2,
        side: Player.player2,
        enablePieceRotation: true,
      );
      await _pumpChessView(tester, appModel);

      final meta1 = MoveMeta(Move(52, 36), Player.player1, ChessPieceType.pawn);
      final meta2 = MoveMeta(Move(12, 28), Player.player2, ChessPieceType.pawn);
      appModel.gameController!.board.push(meta1.move!);
      appModel.gameController!.board.push(meta2.move!);
      appModel.moveMetaList.addAll([meta1, meta2]);
      appModel.setHistoryViewIndex(0);
      await tester.pump();

      final board = tester.widget<Chessboard>(find.byType(Chessboard));
      expect(board.orientation, dc.Side.black);
      expect(
        board.settings.pieceOrientationBehavior,
        PieceOrientationBehavior.facingUser,
      );
      expect(appModel.isPieceRotated, isFalse);
    });
  });

  group('Settings mutual exclusivity', () {
    testWidgets(
      'Enabling any 2P rotation mode clears and disables the other two',
      (tester) async {
        final prefs = UserPreferences();
        await prefs.load();
        final appModel = AppModel(prefs: prefs);

        // Default: Flip Opponent Pieces ON
        expect(prefs.enableRotation, isFalse);
        expect(prefs.enablePieceRotation, isFalse);
        expect(prefs.flipOpponentPieces, isTrue);

        // Switch to Flip Pieces Each Turn
        await prefs.setFlipOpponentPieces(false);
        await prefs.setEnablePieceRotation(true);
        expect(prefs.enableRotation, isFalse);
        expect(prefs.enablePieceRotation, isTrue);
        expect(prefs.flipOpponentPieces, isFalse);

        await tester.pumpWidget(
          ChangeNotifierProvider.value(
            value: appModel,
            child: CupertinoApp(
              home: Scaffold(
                body: SingleChildScrollView(
                  child: OrientationModePicker(appModel),
                ),
              ),
            ),
          ),
        );

        expect(find.text('All face active turn'), findsOneWidget);
        var animToggle = tester.widget<Toggle>(
          find.byWidgetPredicate(
            (w) => w is Toggle && w.label == 'Rotation Animation',
          ),
        );
        expect(animToggle.enabled, isFalse);

        // Tap Rotate Board -> enables enableRotation and Rotation Animation
        await tester.tap(find.text('Rotate Board'));
        await tester.pump();
        expect(prefs.enableRotation, isTrue);
        expect(prefs.enablePieceRotation, isFalse);
        expect(prefs.flipOpponentPieces, isFalse);
        animToggle = tester.widget<Toggle>(
          find.byWidgetPredicate(
            (w) => w is Toggle && w.label == 'Rotation Animation',
          ),
        );
        expect(animToggle.enabled, isTrue);

        // Tap Fixed -> disables all three rotation modes and Rotation Animation
        await tester.tap(find.text('Fixed'));
        await tester.pump();
        expect(prefs.enableRotation, isFalse);
        expect(prefs.enablePieceRotation, isFalse);
        expect(prefs.flipOpponentPieces, isFalse);
        animToggle = tester.widget<Toggle>(
          find.byWidgetPredicate(
            (w) => w is Toggle && w.label == 'Rotation Animation',
          ),
        );
        expect(animToggle.enabled, isFalse);
      },
    );
  });
}
