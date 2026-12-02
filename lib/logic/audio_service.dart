import 'package:sound_effect/sound_effect.dart';

import 'move_calculation/move_classes/move_meta.dart';

/// Centralized audio playback service.
/// Extracted from AppModel to follow single-responsibility principle.
class AudioService {
  final SoundEffect _soundEffect = SoundEffect();
  bool _enabled;
  bool _isInitialized = false;

  AudioService({bool enabled = true}) : _enabled = enabled;

  static const List<String> soundKeys = [
    'move',
    'capture',
    'castle',
    'check',
    'promote',
    'win',
    'lose',
    'tie',
  ];

  Future<void> initialize() async {
    if (_isInitialized) return;
    try {
      await _soundEffect.initialize(maxStreams: 4);
      for (final key in soundKeys) {
        await _soundEffect.load(key, 'assets/audio/$key.wav');
      }
      _isInitialized = true;
    } catch (_) {}
  }

  void dispose() {
    _soundEffect.release();
    _isInitialized = false;
  }

  bool get enabled => _enabled;
  set enabled(bool value) => _enabled = value;

  /// Plays a loaded sound effect by [key] (for debug/testing).
  void playSoundByKey(String key) {
    if (!_enabled) return;
    _soundEffect.play(key, volume: 1.0);
  }

  /// Plays the appropriate sound effect for a chess move based on [meta].
  /// Falls back to the standard move sound when [meta] is null.
  void playMoveSound({MoveMeta? meta}) {
    if (!_enabled) return;
    _soundEffect.play(soundKeyForMove(meta), volume: 1.0);
  }

  /// Resolves the sound effect key for a given [MoveMeta].
  static String soundKeyForMove(MoveMeta? meta) {
    if (meta == null) return 'move';
    if (meta.isCheck || meta.isCheckmate) return 'check';
    if (meta.promotion) return 'promote';
    if (meta.kingCastle || meta.queenCastle) return 'castle';
    if (meta.took) return 'capture';
    return 'move';
  }

  void _playWin() {
    _soundEffect.play('win', volume: 1.0);
  }

  void _playLose() {
    _soundEffect.play('lose', volume: 1.0);
  }

  void _playTie() {
    _soundEffect.play('tie', volume: 1.0);
  }

  void playGameEndSound({
    required bool userWon,
    required bool stalemate,
    required bool playingWithAI,
  }) {
    if (!_enabled) return;

    if (stalemate) {
      _playTie();
      return;
    }

    if (playingWithAI) {
      if (userWon) {
        _playWin();
      } else {
        _playLose();
      }
    } else {
      _playWin();
    }
  }
}
