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
        child: const CupertinoApp(
          home: SettingsView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Default tab: General (includes Appearance + Audio/Haptics + Reminders)
    expect(find.text('App Theme'), findsOneWidget);
    expect(find.text('Piece Theme'), findsOneWidget);
    expect(find.text('AUDIO & HAPTICS'), findsOneWidget);
    expect(find.text('BOARD & MATCH'), findsNothing);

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
    expect(find.text('AUDIO & HAPTICS'), findsOneWidget);

    // Switch to Dev (available in debug mode)
    await tester.tap(find.text('Dev'));
    await tester.pumpAndSettle();
    expect(find.text('LIVE STATE'), findsOneWidget);
    expect(find.text('ADS & PURCHASES'), findsOneWidget);

    // Test Grant +5 Free Undos
    final initialUndos = appModel.availableUndos;
    await tester.scrollUntilVisible(
      find.text('Grant +5 Free Undos'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text('Grant +5 Free Undos'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Grant +5 Free Undos'));
    await tester.pumpAndSettle();
    expect(appModel.availableUndos, initialUndos + 5);

    // Scroll to Game & UI Previews
    await tester.scrollUntilVisible(
      find.text('GAME & UI PREVIEWS'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('GAME & UI PREVIEWS'), findsOneWidget);

    // Scroll back up to verify inline status banner
    await tester.scrollUntilVisible(
      find.text('Added +5 free undos'),
      -200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Added +5 free undos'), findsOneWidget);
  });
}
