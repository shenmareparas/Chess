import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../lib/logic/monetization.dart';
import '../lib/model/app_model.dart';
import '../lib/views/components/chess_view/game_info_and_controls/moves_undo_redo_row/undo_redo_buttons.dart';
import '../lib/views/components/shared/glass_panel.dart';

class _OfferModel extends AppModel {
  int purchases = 0;
  @override
  bool get canUndo => true;
  @override
  int get availableUndos => 0;
  @override
  bool tryExecuteUndo() => false;
  @override
  String get removeAdsPriceLabel => '₹99';
  @override
  Future<bool> buyRemoveAds() async {
    purchases++;
    return true;
  }
}

void main() {
  test('analytics requires an explicit opt-in even on a returning install',
      () async {
    SharedPreferences.setMockInitialValues({'started_chess': true});
    final metrics = Monetization();
    await metrics.load();
    expect(metrics.analyticsEnabled, isFalse);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('analytics_opt_in_v1', true);
    expect(metrics.analyticsEnabled, Monetization.analyticsAvailable);
    await prefs.setBool('analytics_opt_in_v1', false);
    expect(metrics.analyticsEnabled, isFalse);
  });

  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('standard rewards require both assignment and a configured unit', () {
    expect(Monetization.useStandard(49, 50, true), isTrue);
    expect(Monetization.useStandard(50, 50, true), isFalse);
    expect(Monetization.useStandard(0, 100, false), isFalse);
    expect(Monetization.useStandard(0, 0, true), isFalse);
  });

  test('first match and short games are exempt across launches', () async {
    final a = Monetization();
    await a.load();
    expect(a.beginGame(), isTrue);
    final b = Monetization();
    await b.load();
    expect(b.beginGame(), isFalse);
    bool eligible(bool first, int moves, int seconds) => b.eligible(
        first: first, moves: moves, elapsed: Duration(seconds: seconds));
    expect(eligible(true, 20, 200), isFalse);
    expect(eligible(false, 5, 200), isFalse);
    expect(eligible(false, 6, 29), isFalse);
    expect(eligible(false, 6, 30), isTrue);
  });

  test('undo and exit impressions share a persistent cooldown', () async {
    for (final placement in ['undo', 'exit']) {
      final a = Monetization();
      await a.load();
      a.impression(placement);
      final prefs = await SharedPreferences.getInstance();
      final last = prefs.getInt('last_fullscreen_ms')!;
      final b = Monetization();
      await b.load();
      bool eligible(int ms) => b.eligible(
          first: false,
          moves: 20,
          elapsed: const Duration(minutes: 2),
          nowMs: last + ms);
      expect(eligible(119999), isFalse);
      expect(eligible(120000), isTrue);
    }
  });

  testWidgets(
      'undo offer supports cancel and localized purchase on narrow screens',
      (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final model = _OfferModel();
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('org.lichess/sound_effect'),
      (_) async => null,
    );
    await tester.pumpWidget(ChangeNotifierProvider<AppModel>(
        create: (_) => model,
        child: MaterialApp(home: Scaffold(body: UndoRedoButtons(model)))));
    Future<void> open() async {
      await tester.tap(find.byIcon(CupertinoIcons.arrow_counterclockwise));
      await tester.pumpAndSettle();
      final surface = tester.widget<Container>(find
          .descendant(
            of: find.byType(DialogPanel),
            matching: find.byType(Container),
          )
          .first);
      expect((surface.decoration as BoxDecoration).color?.a, 1.0);
      final watch = tester.getCenter(find.text('Watch ad for 1 undo'));
      final buy = tester.getCenter(find.text('Unlimited undos · ₹99'));
      expect(watch.dy, lessThan(buy.dy));
      expect(buy.dy, lessThan(tester.getCenter(find.text('Cancel')).dy));
    }

    await open();
    await tester.ensureVisible(find.text('Cancel'));
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(model.purchases, 0);
    await open();
    await tester.tap(find.text('Unlimited undos · ₹99'));
    await tester.pumpAndSettle();
    expect(model.purchases, 1);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
