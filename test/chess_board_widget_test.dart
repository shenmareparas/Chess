import 'package:chess/logic/move_calculation/move_classes/move.dart' as chess;
import 'package:chess/model/app_model.dart';
import 'package:chess/model/app_themes.dart';
import 'package:chess/model/user_preferences.dart';
import 'package:chess/views/components/chess_view/chess_board_widget.dart';
import 'package:chessground/chessground.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('visible hint follows board theme changes', (tester) async {
    final prefs = UserPreferences();
    await prefs.load();
    final model = AppModel(prefs: prefs);
    model.playerCount = 1;
    model.newGame(notify: false);
    model.revealHint(chess.Move(52, 36));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox.square(dimension: 360, child: ChessBoardWidget(model)),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    final arrow = find.byKey(const ValueKey('suggestion-arrow'));
    CustomPainter? previous;
    for (final (index, theme) in themeList.indexed) {
      await prefs.setTheme(index);
      await tester.pump();
      final painter = tester.widget<CustomPaint>(arrow).painter!;
      if (previous != null) expect(painter.shouldRepaint(previous), isTrue);
      expect(
        arrow,
        paints
          ..path(color: theme.suggestionOutlineColor)
          ..path(color: theme.suggestionColor),
      );
      previous = painter;
    }
    await tester.pumpWidget(const SizedBox.shrink());
    model.dispose();
  });

  testWidgets(
    'selectHistoryTurn syncs beforeWhite, whiteMove, and blackMove individually on ChessBoardWidget',
    (tester) async {
      final prefs = UserPreferences();
      await prefs.load();
      final appModel = AppModel(prefs: prefs);
      appModel.playerCount = 2;
      appModel.newGame(notify: false);

      // Play 1. e4 e5
      appModel.executeBoardMove(52, 36); // e2 -> e4
      appModel.executeBoardMove(12, 28); // e7 -> e5
      expect(appModel.boardMoveCount, 2);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 360,
              height: 360,
              child: ChessBoardWidget(appModel),
            ),
          ),
        ),
      );
      await tester.pump();

      // Trigger history turn 0 (1. e4 e5)
      appModel.selectHistoryTurn(0);
      await tester.pump();

      // Step 1: snapped to position before White's move (moveCount == 0)
      expect(appModel.boardMoveCount, 0);
      expect(appModel.historyViewIndex, 0);
      Chessboard board = tester.widget<Chessboard>(find.byType(Chessboard));
      expect(
        board.controller.game.fen,
        'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1',
      );

      // Step 2 (after 250ms): White's move e4 must sync even though historyViewIndex stays 0
      await tester.pump(const Duration(milliseconds: 250));
      expect(appModel.boardMoveCount, 1);
      expect(appModel.historyViewIndex, 0);
      board = tester.widget<Chessboard>(find.byType(Chessboard));
      expect(
        board.controller.game.fen,
        contains('rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq'),
      );

      // Step 3 (after 600ms): Black's move e5 syncs
      await tester.pump(const Duration(milliseconds: 600));
      expect(appModel.boardMoveCount, 2);
      board = tester.widget<Chessboard>(find.byType(Chessboard));
      expect(
        board.controller.game.fen,
        contains('rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq'),
      );
    },
  );
}
