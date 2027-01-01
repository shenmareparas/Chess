import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../lib/logic/ad_service.dart';
import '../lib/logic/chess_piece.dart';
import '../lib/logic/move_calculation/move_classes/move.dart';
import '../lib/model/app_model.dart';
import '../lib/model/app_themes.dart';
import '../lib/model/player.dart';
import '../lib/model/user_preferences.dart';
import '../lib/views/chess_view.dart';
import '../lib/views/components/chess_view/hint_button.dart';
import '../lib/views/components/chess_view/match_result.dart';

class _HintModel extends AppModel {
  int searches = 0;
  _HintModel(UserPreferences prefs) : super(prefs: prefs);
  @override
  Future<Move?> calculateHint() async {
    searches++;
    return Move(52, 36);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AdService.instance.setAdFree(true);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('org.lichess/sound_effect'), (_) async => null);
  });

  test('previous palette selection falls back to the saved free theme',
      () async {
    SharedPreferences.setMockInitialValues(
        {'collection_index': 1, 'themeName': 'Warm Walnut', 'isAdFree': true});
    final prefs = UserPreferences();
    await prefs.load();
    expect(prefs.theme.name, 'Warm Walnut');
    expect(themeList.length, 9);
    expect(prefs.pieceStyles.length, 6);
  });

  test('hint coordinates preserve promotions and castling', () {
    expect(AppModel.hintUci(Move(8, 0, promotionType: ChessPieceType.knight)),
        'a7a8n');
    expect(AppModel.hintUci(Move(60, 62)), 'e1g1');
  });

  testWidgets(
      'canceling a hint leaves the board unchanged and skips engine work',
      (tester) async {
    final prefs = UserPreferences();
    await prefs.load();
    final m = _HintModel(prefs)..newGame();
    await tester.pumpWidget(ChangeNotifierProvider<AppModel>(
        create: (_) => m,
        child: const MaterialApp(home: Scaffold(body: HintButton()))));
    await tester.tap(find.byTooltip('Hint'));
    await tester.pumpAndSettle();
    expect(find.text('Get a hint'), findsOneWidget);
    final watch = tester.getCenter(find.text('Watch ad for 1 hint'));
    final buy = tester.getCenter(find.textContaining('Unlimited hints ·'));
    expect(watch.dy, lessThan(buy.dy));
    expect(buy.dy, lessThan(tester.getCenter(find.text('Cancel')).dy));
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(m.hintBusy, false);
    expect(m.suggestedMove, isNull);
    expect(m.searches, 0);
    expect(m.boardMoveCount, 0);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets(
      'Pro suggestion leaves the position untouched and clears on restart',
      (tester) async {
    final prefs = UserPreferences();
    await prefs.load();
    await prefs.setIsAdFree(true);
    final m = _HintModel(prefs);
    m.newGame();
    await tester.pumpWidget(ChangeNotifierProvider<AppModel>(
        create: (_) => m,
        child: const MaterialApp(home: Scaffold(body: HintButton()))));
    await tester.tap(find.byType(HintButton));
    await tester.pump(const Duration(milliseconds: 300));
    expect(m.suggestedMove, Move(52, 36));
    expect(m.boardMoveCount, 0);
    expect(find.byTooltip('Hide hint · e2 → e4'), findsOneWidget);
    await tester.tap(find.byType(HintButton));
    await tester.pumpAndSettle();
    expect(m.suggestedMove, isNull);
    await tester.tap(find.byTooltip('Hint'));
    await tester.pumpAndSettle();
    expect(m.suggestedMove, Move(52, 36));
    expect(m.searches, 1);
    m.newGame();
    expect(m.suggestedMove, isNull);
    m.playerCount = 2;
    expect(m.canSuggest, isFalse);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('narrow match results allow review and replay', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final prefs = UserPreferences();
    await prefs.load();
    final m = AppModel(prefs: prefs)..playerCount = 2;
    await tester.pumpWidget(ChangeNotifierProvider<AppModel>(
        create: (_) => m,
        child: CupertinoApp(home: Scaffold(body: ChessView(m)))));
    await tester.pump(const Duration(milliseconds: 300));
    m.endGame(winner: Player.player1);
    await tester.pump();
    expect(find.byType(MatchResult), findsOneWidget);
    await tester.tap(find.text('Review board'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(MatchResult), findsNothing);
    m.newGame();
    await tester.pump();
    m.endGame(stalemate: true);
    await tester.pump();
    await tester.tap(find.text('Play again'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(m.gameOver, false);
    expect(find.byType(MatchResult), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 2));
  });
}
