import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import '../lib/logic/stockfish_service.dart';
import '../lib/logic/timer_service.dart';
import '../lib/model/player.dart';

void main() {
  test('late callbacks carry delay overshoot and exclude paused time', () {
    int now = 0;
    final clock = TimerService(elapsedMilliseconds: () => now);
    addTearDown(clock.dispose);
    clock.configure(1, incrementSeconds: 1, mode: TimerModes.delay);
    var turn = Player.player1;
    clock.start(() => turn, () => false);
    now = 1350;
    clock.pause();
    expect(clock.player1TimeLeft.value.inMilliseconds, 59650);
    expect(clock.player1DelayLeft.value, 0);
    now = 4000;
    clock.resume();
    now += 35;
    clock.settle();
    clock.beginTurn(turn = Player.player2);
    now += 50;
    clock.settle();
    expect(clock.player1TimeLeft.value.inMilliseconds, 59615);
    expect(clock.player2DelayLeft.value, 950);
  });

  test('a long stall expires once and clamps to zero', () {
    int now = 0, expirations = 0;
    final clock = TimerService(elapsedMilliseconds: () => now);
    addTearDown(clock.dispose);
    clock.configure(1);
    clock.onExpired = () => expirations++;
    clock.start(() => Player.player1, () => false);
    now = 60123;
    expect(clock.settle(), isFalse);
    clock.settle();
    expect(clock.player1TimeLeft.value, Duration.zero);
    expect(expirations, 1);
  });

  test(
    'three overlapping searches never run concurrently, even after errors',
    () async {
      final queue = EngineSearchQueue();
      final gate = Completer<void>();
      final events = <int>[];
      Future<int> submit(int id) => queue.run(() {}, () async {
        events.add(id);
        await gate.future;
        await Future<void>.delayed(Duration.zero);
        events.add(-id);
        if (id == 2) throw StateError('engine failed');
        return id;
      });
      final a = submit(1);
      final b = expectLater(submit(2), throwsStateError);
      final c = submit(3);
      gate.complete();
      expect(await a, 1);
      await b;
      expect(await c, 3);
      expect(events, [1, -1, 2, -2, 3, -3]);
    },
  );
}
