import 'dart:async' as async;

import 'package:flutter/foundation.dart';

import '../model/player.dart';

const _tickInterval = Duration(milliseconds: 100);

/// Standard timer mode identifiers.
class TimerModes {
  static const String increment = 'increment';
  static const String delay = 'delay';
}

/// [ValueNotifier] for remaining clock [Duration] that keeps exact millisecond
/// state in [value] while only emitting listener notifications when the
/// displayed clock format changes (1 Hz for `>= 20s`, 10 Hz tenths below 20s,
/// or immediately on expiry / larger resets).
class _DisplayThrottledDurationNotifier extends ValueNotifier<Duration> {
  _DisplayThrottledDurationNotifier(super.value) : _currentValue = value;

  Duration _currentValue;

  @override
  Duration get value => _currentValue;

  @override
  set value(Duration newValue) {
    if (_currentValue == newValue) return;
    final previous = _currentValue;
    _currentValue = newValue;
    if (_shouldNotify(previous, newValue)) {
      notifyListeners();
    }
  }

  static bool _shouldNotify(Duration prev, Duration next) {
    if (next <= Duration.zero || prev <= Duration.zero) return true;
    if (next.inSeconds < 20 || prev.inSeconds < 20) {
      return (prev.inMilliseconds ~/ 100) != (next.inMilliseconds ~/ 100);
    }
    return prev.inSeconds != next.inSeconds;
  }
}

/// Isolated timer management for chess game clocks.
/// Extracted from AppModel to follow single-responsibility principle.
class TimerService {
  TimerService({int Function()? elapsedMilliseconds}) {
    final stopwatch = Stopwatch()..start();
    _now = elapsedMilliseconds ?? () => stopwatch.elapsedMilliseconds;
  }

  late final int Function() _now;
  int _baseline = 0;
  async.Timer? _timer;
  final _DisplayThrottledDurationNotifier player1TimeLeft =
      _DisplayThrottledDurationNotifier(Duration.zero);
  final _DisplayThrottledDurationNotifier player2TimeLeft =
      _DisplayThrottledDurationNotifier(Duration.zero);
  ValueNotifier<int> player1DelayLeft = ValueNotifier(0);
  ValueNotifier<int> player2DelayLeft = ValueNotifier(0);
  int _timeLimit = 0;
  String timerMode = TimerModes.increment; // 'increment' or 'delay'
  int _incrementSeconds = 0;
  Player? _lastTurn;

  /// Called when a player's time runs out.
  VoidCallback? onExpired;

  int get timeLimit => _timeLimit;
  int get incrementSeconds => _incrementSeconds;

  void configure(
    int timeLimitMinutes, {
    int incrementSeconds = 0,
    String mode = TimerModes.increment,
  }) {
    _timeLimit = timeLimitMinutes;
    _incrementSeconds = incrementSeconds;
    timerMode = mode;

    int initialExtra = (mode == TimerModes.increment) ? incrementSeconds : 0;
    player1TimeLeft.value =
        Duration(minutes: timeLimitMinutes) + Duration(seconds: initialExtra);
    player2TimeLeft.value =
        Duration(minutes: timeLimitMinutes) + Duration(seconds: initialExtra);

    player1DelayLeft.value = (mode == TimerModes.delay)
        ? incrementSeconds * 1000
        : 0;
    player2DelayLeft.value = 0;
    _lastTurn = null;
  }

  Player Function()? _getCurrentTurn;
  bool Function()? _isGameOver;

  void start(Player Function() getCurrentTurn, bool Function() isGameOver) {
    _getCurrentTurn = getCurrentTurn;
    _isGameOver = isGameOver;
    if (_timeLimit == 0) return;
    _startPeriodicTimer();
  }

  void _startPeriodicTimer() {
    _timer?.cancel();
    _baseline = _now();
    _lastTurn = _getCurrentTurn!();
    _timer = async.Timer.periodic(_tickInterval, (_) => settle());
  }

  /// The periodic callback is only a display refresh. Charge elapsed time,
  /// including late callbacks and any fraction left after a delay runs out.
  bool settle() {
    if (_timer == null) return true;
    if (_isGameOver!()) {
      stop();
      return false;
    }
    final now = _now();
    var elapsed = now - _baseline;
    _baseline = now;
    final white = _lastTurn == Player.player1;
    final time = white ? player1TimeLeft : player2TimeLeft;
    final delay = white ? player1DelayLeft : player2DelayLeft;
    if (timerMode == TimerModes.delay && delay.value > 0) {
      final consumed = elapsed.clamp(0, delay.value);
      delay.value -= consumed;
      elapsed -= consumed;
    }
    final remaining = time.value.inMilliseconds - elapsed;
    time.value = remaining <= 0
        ? Duration.zero
        : Duration(milliseconds: remaining);
    if (remaining <= 0) {
      stop();
      onExpired?.call();
      return false;
    }
    return true;
  }

  void beginTurn(Player next) {
    _lastTurn = next;
    _baseline = _now();
    if (timerMode == TimerModes.delay) {
      final delay = next == Player.player1
          ? player1DelayLeft
          : player2DelayLeft;
      delay.value = _incrementSeconds * 1000;
    }
  }

  void pause() {
    settle();
    _timer?.cancel();
    _timer = null;
  }

  void resume() {
    if (_timeLimit > 0 &&
        _timer == null &&
        _getCurrentTurn != null &&
        _isGameOver != null) {
      _startPeriodicTimer();
    }
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    _getCurrentTurn = null;
    _isGameOver = null;
    _lastTurn = null;
  }

  void addIncrement(Player player, int incrementSeconds) {
    if (incrementSeconds <= 0 || _timeLimit == 0) return;
    if (player == Player.player1) {
      player1TimeLeft.value += Duration(seconds: incrementSeconds);
    } else {
      player2TimeLeft.value += Duration(seconds: incrementSeconds);
    }
  }

  /// Stops any active clock timer and disposes all [ValueNotifier]s.
  void dispose() {
    stop();
    player1TimeLeft.dispose();
    player2TimeLeft.dispose();
    player1DelayLeft.dispose();
    player2DelayLeft.dispose();
  }
}
