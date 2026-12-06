import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../lib/logic/ad_service.dart';
import '../lib/logic/timer_service.dart';
import '../lib/model/app_model.dart';
import '../lib/model/player.dart';
import '../lib/model/user_preferences.dart';
import '../lib/views/chess_view.dart';
import '../lib/views/components/chess_view/promotion_dialog.dart';
import '../lib/views/main_menu_view.dart';
import '../lib/views/piece_guide_view.dart';
import '../lib/views/settings_view.dart';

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

  Future<AppModel> createAppModel({
    int timeLimit = 5,
    int timerIncrement = 5,
    String timerMode = TimerModes.increment,
  }) async {
    final prefs = UserPreferences();
    await prefs.load();
    prefs.timerIncrement = timerIncrement;
    prefs.timerMode = timerMode;
    final appModel = AppModel(prefs: prefs);
    appModel.setTimeLimit(timeLimit);
    return appModel;
  }

  for (final width in [300.0, 320.0]) {
    testWidgets('MainMenuView renders without overflow at width $width', (
      tester,
    ) async {
      final appModel = await createAppModel();
      await tester.binding.setSurfaceSize(Size(width, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: appModel,
          child: CupertinoApp(home: MainMenuView()),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      appModel.dispose();
    });

    testWidgets('ChessView renders without overflow at width $width', (
      tester,
    ) async {
      final appModel = await createAppModel();
      appModel.newGame();
      await tester.binding.setSurfaceSize(Size(width, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: appModel,
          child: CupertinoApp(home: Scaffold(body: ChessView(appModel))),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      appModel.dispose();
    });

    testWidgets('PromotionDialog renders without overflow at width $width', (
      tester,
    ) async {
      final appModel = await createAppModel(timeLimit: 0);
      appModel.newGame();
      appModel.turn = Player.player2;
      await tester.binding.setSurfaceSize(Size(width, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: appModel,
          child: CupertinoApp(home: Scaffold(body: PromotionDialog(appModel))),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      appModel.dispose();
    });

    testWidgets('SettingsView renders without overflow at width $width', (
      tester,
    ) async {
      final appModel = await createAppModel();
      await tester.binding.setSurfaceSize(Size(width, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: appModel,
          child: CupertinoApp(home: const SettingsView()),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));

      await tester.tap(find.text('Gameplay'));
      await tester.pump(const Duration(milliseconds: 200));
      appModel.dispose();
    });

    testWidgets('PieceGuideView renders without overflow at width $width', (
      tester,
    ) async {
      final appModel = await createAppModel();
      await tester.binding.setSurfaceSize(Size(width, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: appModel,
          child: CupertinoApp(home: const PieceGuideView()),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      appModel.dispose();
    });
  }
}
