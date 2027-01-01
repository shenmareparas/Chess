import 'package:flutter/foundation.dart';

import '../logic/audio_service.dart';
import '../logic/haptic_service.dart';
import '../logic/notification_service.dart';
import '../model/user_preferences.dart';

enum TwoPlayerOrientationMode { fixed, rotateBoard, flipPieces, flipOpponent }

class SettingsViewModel extends ChangeNotifier {
  final UserPreferences prefs;
  final AudioService audio;
  final HapticService haptic;

  final NotificationService _notifications;

  SettingsViewModel(this.prefs, this.audio, this.haptic, this._notifications) {
    prefs.onChanged = notifyListeners;
  }

  @override
  void dispose() {
    prefs.onChanged = null;
    super.dispose();
  }

  // ── Preference Delegation ──

  void setTheme(int index) {
    haptic.light();
    prefs.setTheme(index);
  }

  void setPieceStyle(int index) {
    haptic.light();
    prefs.setPieceStyle(index);
  }

  void setMatchAppThemePieceColor(bool value) {
    haptic.light();
    prefs.setMatchAppThemePieceColor(value);
  }

  void setShowMoveHistory(bool show) {
    haptic.light();
    prefs.setShowMoveHistory(show);
  }

  void setSoundEnabled(bool enabled) {
    haptic.light();
    prefs.setSoundEnabled(enabled);
    audio.enabled = enabled;
  }

  void setShowHints(bool show) {
    haptic.light();
    prefs.setShowHints(show);
  }

  void setShowNotation(bool show) {
    haptic.light();
    prefs.setShowNotation(show);
  }

  void setTwoPlayerOrientationMode(TwoPlayerOrientationMode mode) {
    haptic.selection();
    prefs.setOrientationModes(
      enableRotation: mode == TwoPlayerOrientationMode.rotateBoard,
      enablePieceRotation: mode == TwoPlayerOrientationMode.flipPieces,
      flipOpponentPieces: mode == TwoPlayerOrientationMode.flipOpponent,
    );
  }

  void setEnableRotation(bool enable) {
    haptic.light();
    prefs.setEnableRotation(enable);
  }

  void setEnablePieceRotation(bool enable) {
    haptic.light();
    prefs.setEnablePieceRotation(enable);
  }

  void setFlipOpponentPieces(bool flip) {
    haptic.light();
    prefs.setFlipOpponentPieces(flip);
  }

  void setEnableRotationAnimation(bool enable) {
    haptic.light();
    prefs.setEnableRotationAnimation(enable);
  }

  void setShowCapturedPieces(bool show) {
    haptic.light();
    prefs.setShowCapturedPieces(show);
  }

  void setDailyPracticeNotification(bool enabled) {
    haptic.light();
    prefs.setDailyPracticeNotification(enabled);
    if (enabled) {
      _notifications.scheduleAdaptiveDailyReminder();
    } else {
      _notifications.cancelDailyReminder();
    }
  }

  void setAllowUndoRedo(bool allow) {
    haptic.light();
    prefs.setAllowUndoRedo(allow);
  }

  void setHapticEnabled(bool enabled) {
    prefs.setHapticEnabled(enabled);
    haptic.enabled = enabled;
    haptic.light();
  }

  void setTimerIncrement(int increment) {
    haptic.light();
    prefs.setTimerIncrement(increment);
  }

  void setTimerMode(String mode) {
    haptic.light();
    prefs.setTimerMode(mode);
  }

  Future<void> resetSettingsToDefaults() async {
    await prefs.resetToDefaults();
    audio.enabled = prefs.soundEnabled;
    haptic.enabled = prefs.hapticEnabled;
    _notifications.scheduleAdaptiveDailyReminder();
  }
}
