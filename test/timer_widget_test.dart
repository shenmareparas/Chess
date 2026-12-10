import 'package:chess/logic/timer_service.dart';
import 'package:chess/model/app_themes.dart';
import 'package:chess/model/player.dart';
import 'package:chess/views/components/chess_view/game_info_and_controls/timer_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget wrapTimer(Widget child, {double width = 360}) {
    return MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: width,
          child: Row(children: [child]),
        ),
      ),
    );
  }

  group('TimerWidget', () {
    testWidgets('displays MM:SS normally and tenths below 20s', (tester) async {
      final timeLeft = ValueNotifier(const Duration(minutes: 5, seconds: 3));

      await tester.pumpWidget(
        wrapTimer(
          TimerWidget(
            timeLeft: timeLeft,
            isActive: true,
            isWhite: true,
            label: 'YOU',
            theme: themeList.first,
          ),
        ),
      );

      expect(find.text('05:03'), findsOneWidget);
      expect(find.text('YOU'), findsOneWidget);

      timeLeft.value = const Duration(seconds: 19, milliseconds: 450);
      await tester.pump();
      expect(find.text('0:19.4'), findsOneWidget);

      timeLeft.value = Duration.zero;
      await tester.pump();
      expect(find.text('00:00'), findsOneWidget);
    });

    testWidgets(
      'shows DELAY pill in USCF delay mode and +Xs in increment mode',
      (tester) async {
        final timeLeft = ValueNotifier(const Duration(minutes: 3));
        final delayLeft = ValueNotifier(2400);

        await tester.pumpWidget(
          wrapTimer(
            TimerWidget(
              timeLeft: timeLeft,
              delayLeft: delayLeft,
              isActive: true,
              isWhite: false,
              label: 'BLACK',
              theme: themeList.first,
              incrementSeconds: 3,
              timerMode: 'delay',
            ),
          ),
        );

        expect(find.text('DELAY 2.4s'), findsOneWidget);

        await tester.pumpWidget(
          wrapTimer(
            TimerWidget(
              timeLeft: timeLeft,
              isActive: true,
              isWhite: true,
              label: 'WHITE',
              theme: themeList.first,
              incrementSeconds: 5,
              timerMode: 'increment',
            ),
          ),
        );

        expect(find.text('+5s'), findsOneWidget);
      },
    );

    testWidgets('renders two timers side-by-side at 320px without overflow', (
      tester,
    ) async {
      final p1Time = ValueNotifier(const Duration(minutes: 10));
      final p2Time = ValueNotifier(
        const Duration(seconds: 15, milliseconds: 800),
      );
      final p1Delay = ValueNotifier(3000);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 320,
              child: Row(
                children: [
                  TimerWidget(
                    timeLeft: p1Time,
                    delayLeft: p1Delay,
                    isActive: true,
                    isWhite: true,
                    label: 'WHITE',
                    theme: themeList.first,
                    incrementSeconds: 3,
                    timerMode: 'delay',
                  ),
                  const SizedBox(width: 12),
                  TimerWidget(
                    timeLeft: p2Time,
                    isActive: false,
                    isWhite: false,
                    label: 'BLACK',
                    theme: themeList.first,
                    incrementSeconds: 3,
                    timerMode: 'delay',
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(TimerWidget).first).height, 44.0);
      expect(find.text('10:00'), findsOneWidget);
      expect(find.text('0:15.8'), findsOneWidget);
    });
  });

  group('TimerService display throttling', () {
    test(
      'notifies listeners once per second above 20s and at tenths below 20s',
      () {
        final service = TimerService();
        service.configure(1); // 60s
        int notifications = 0;
        service.player1TimeLeft.addListener(() => notifications++);

        // Stepping 9 sub-second 100ms ticks (60.0 -> 59.1) crosses whole second once (60 -> 59)
        for (int i = 0; i < 9; i++) {
          service.player1TimeLeft.value = Duration(
            milliseconds: service.player1TimeLeft.value.inMilliseconds - 100,
          );
        }
        expect(notifications, 1);
        expect(service.player1TimeLeft.value.inMilliseconds, 59100);

        // Jumping below 20s notifies on every 100ms tenth tick
        notifications = 0;
        service.player1TimeLeft.value = const Duration(
          seconds: 19,
          milliseconds: 500,
        );
        expect(notifications, 1);
        for (int i = 0; i < 4; i++) {
          service.player1TimeLeft.value = Duration(
            milliseconds: service.player1TimeLeft.value.inMilliseconds - 100,
          );
        }
        expect(notifications, 5);
        expect(service.player1TimeLeft.value.inMilliseconds, 19100);

        service.dispose();
      },
    );

    test('triggers onExpired cleanly when countdown hits zero', () async {
      final service = TimerService();
      service.configure(1);
      service.player1TimeLeft.value = const Duration(milliseconds: 200);
      bool expired = false;
      service.onExpired = () => expired = true;

      service.start(() => Player.player1, () => false);
      await Future<void>.delayed(const Duration(milliseconds: 450));
      expect(expired, isTrue);
      expect(service.player1TimeLeft.value, Duration.zero);
      service.dispose();
    });
  });
}
