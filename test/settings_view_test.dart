import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../lib/logic/ad_service.dart';
import '../lib/model/app_model.dart';
import '../lib/model/user_preferences.dart';
import '../lib/views/settings_view.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AdService.instance.setAdFree(true);
  });

  testWidgets('SettingsView switches between General and Gameplay', (
    tester,
  ) async {
    final prefs = UserPreferences();
    await prefs.load();
    final appModel = AppModel(prefs: prefs);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: appModel,
        child: const CupertinoApp(home: SettingsView()),
      ),
    );
    await tester.pumpAndSettle();

    // Default tab: General (includes Appearance + Audio/Haptics + Reminders)
    expect(find.text('App Theme'), findsOneWidget);
    expect(find.text('Piece Style'), findsOneWidget);
    expect(find.text('Piece Color'), findsOneWidget);
    expect(find.text('Black & White'), findsOneWidget);
    expect(find.text('Match App Theme'), findsOneWidget);

    await tester.ensureVisible(find.text('Match App Theme'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Match App Theme'));
    await tester.pumpAndSettle();
    expect(appModel.matchAppThemePieceColor, isTrue);

    await tester.scrollUntilVisible(
      find.text('AUDIO & HAPTICS'),
      200.0,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('AUDIO & HAPTICS'), findsOneWidget);
    expect(find.text('BOARD & MATCH'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('Restore Purchases'),
      200.0,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Restore Purchases'), findsOneWidget);

    // Switch to Gameplay
    await tester.tap(find.text('Gameplay'));
    await tester.pumpAndSettle();
    expect(find.text('2-PLAYER ORIENTATION'), findsOneWidget);
    expect(find.text('BOARD & MATCH'), findsOneWidget);
    expect(find.text('Move Hints & Highlights'), findsOneWidget);

    // Switch back to General
    await tester.tap(find.text('General'));
    await tester.pumpAndSettle();
    expect(find.text('App Theme'), findsOneWidget);
    expect(find.text('Piece Color'), findsOneWidget);

    // Switch to Dev (available in debug mode)
    await tester.tap(find.text('Dev'));
    await tester.pumpAndSettle();
    expect(find.text('MATCH & PREVIEWS'), findsOneWidget);

    // Scroll to Ads & Undo Bank and test +5 Undos action
    await tester.scrollUntilVisible(
      find.text('ADS & UNDO BANK'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('ADS & UNDO BANK'), findsOneWidget);

    // Test +5 Undos action
    final initialUndos = appModel.availableUndos;
    await tester.scrollUntilVisible(
      find.text('+5 Undos'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text('+5 Undos'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('+5 Undos'));
    await tester.pump();
    expect(appModel.availableUndos, initialUndos + 5);
    expect(find.text('Added +5 free undos'), findsOneWidget);

    // Drain toast timer cleanly
    await tester.pump(const Duration(milliseconds: 2500));

    // Scroll to Match & Previews
    await tester.scrollUntilVisible(
      find.text('MATCH & PREVIEWS'),
      -200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('MATCH & PREVIEWS'), findsOneWidget);
  });
}
