import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoActivityIndicator;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../lib/logic/move_calculation/move_classes/move.dart';
import '../lib/model/app_model.dart';
import '../lib/views/components/chess_view/game_info_and_controls/game_status.dart';
import '../lib/views/components/chess_view/hint_button.dart';
import '../lib/views/components/main_menu_view/main_menu_buttons.dart';
import '../lib/views/components/main_menu_view/remove_ads_button.dart';

class _LoadingModel extends AppModel {
  final hint = Completer<Move?>();
  @override
  bool get isPurchasePending => true;
  @override
  bool get isAIsTurn => !isAdFree;
  @override
  bool get canSuggest => isAdFree;
  @override
  Future<Move?> calculateHint() => hint.future;
}

void main() {
  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    testWidgets('All loading states use Material on $platform', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('org.lichess/sound_effect'),
        (_) async => null,
      );
      final model = _LoadingModel();
      Future<void> render(Widget child) => tester.pumpWidget(
        ChangeNotifierProvider<AppModel>.value(
          value: model,
          child: MaterialApp(
            theme: ThemeData(platform: platform),
            home: Scaffold(body: child),
          ),
        ),
      );
      final spinner = find.byType(CircularProgressIndicator);
      for (final control in [
        MainMenuButtons(model),
        RemoveAdsButton(model),
        GameStatus(),
      ]) {
        await render(control);
        expect(spinner, findsOneWidget, reason: control.runtimeType.toString());
        expect(find.byType(CupertinoActivityIndicator), findsNothing);
      }
      await model.prefs.setIsAdFree(true);
      await render(const HintButton());
      await tester.tap(find.byType(HintButton));
      await tester.pump();
      expect(spinner, findsOneWidget);
      expect(find.byType(CupertinoActivityIndicator), findsNothing);
      model.hint.complete(Move(52, 36));
      await tester.pumpAndSettle();
      expect(spinner, findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
      model.dispose();
      await tester.pump();
    });
  }
}
