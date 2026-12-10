import 'package:shared_preferences/shared_preferences.dart';

import '../logic/timer_service.dart';
import 'app_themes.dart';
import 'piece_color_themes.dart';

const List<String> sortedPieceStyles = [
  '8-Bit',
  'Angular',
  'Classic',
  'Fairy Tale',
  'Letters',
  'Old School',
];

/// Manages user preferences backed by SharedPreferences.
/// Extracted from AppModel to follow single-responsibility principle.
class UserPreferences {
  SharedPreferences? _prefs;

  String pieceStyle = 'Classic';
  bool matchAppThemePieceColor = false;
  String themeName = 'Forest Mint';
  bool showMoveHistory = true;
  bool allowUndoRedo = true;
  bool soundEnabled = true;
  bool showHints = true;
  bool showNotation = false;
  bool enableRotation = false;
  bool enablePieceRotation = false;
  bool flipOpponentPieces = true;
  bool enableRotationAnimation = false;
  bool hapticEnabled = true;
  bool showCapturedPieces = true;
  bool isAdFree = false;
  bool hasRatedApp = false;
  bool dailyPracticeNotification = true;
  int timerIncrement = 0;
  String timerMode = TimerModes.increment;

  List<String> get pieceStyles => sortedPieceStyles;

  PieceColorTheme get pieceColorTheme => matchAppThemePieceColor
      ? PieceColorTheme.fromAppTheme(theme)
      : PieceColorTheme.classic;

  AppTheme get theme {
    return themeList[themeIndex];
  }

  int get themeIndex {
    var idx = themeList.indexWhere((theme) => theme.name == themeName);
    return idx >= 0 ? idx : 0;
  }

  int get pieceStyleIndex {
    var idx = pieceStyles.indexWhere((style) => style == pieceStyle);
    return idx >= 0 ? idx : 0;
  }

  /// Called after any preference changes.
  void Function()? onChanged;

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    themeName = _prefs!.getString('themeName') ?? 'Forest Mint';
    pieceStyle =
        _prefs!.getString('pieceStyle') ??
        _prefs!.getString('pieceTheme') ??
        'Classic';
    matchAppThemePieceColor =
        _prefs!.getBool('matchAppThemePieceColor') ?? false;
    showMoveHistory = _prefs!.getBool('showMoveHistory') ?? true;
    soundEnabled = _prefs!.getBool('soundEnabled') ?? true;
    showHints = _prefs!.getBool('showHints') ?? true;
    showNotation = _prefs!.getBool('showNotation') ?? false;
    enableRotation = _prefs!.getBool('enableRotation') ?? false;
    enablePieceRotation = _prefs!.getBool('enablePieceRotation') ?? false;
    flipOpponentPieces = _prefs!.getBool('flipOpponentPieces') ?? true;
    if (enableRotation) {
      enablePieceRotation = false;
      flipOpponentPieces = false;
    } else if (flipOpponentPieces && enablePieceRotation) {
      enablePieceRotation = false;
    }
    enableRotationAnimation =
        _prefs!.getBool('enableRotationAnimation') ?? false;
    allowUndoRedo = _prefs!.getBool('allowUndoRedo') ?? true;
    hapticEnabled = _prefs!.getBool('hapticEnabled') ?? true;
    showCapturedPieces = _prefs!.getBool('showCapturedPieces') ?? true;
    isAdFree = _prefs!.getBool('isAdFree') ?? false;
    dailyPracticeNotification =
        _prefs!.getBool('dailyPracticeNotification') ?? true;
    hasRatedApp = _prefs!.getBool('hasRatedApp') ?? false;
    timerIncrement = _prefs!.getInt('timerIncrement') ?? 0;
    timerMode = _prefs!.getString('timerMode') ?? TimerModes.increment;
    onChanged?.call();
  }

  Future<void> setIsAdFree(bool value) async {
    isAdFree = value;
    onChanged?.call();
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setBool('isAdFree', value);
  }

  Future<void> setDailyPracticeNotification(bool enabled) async {
    dailyPracticeNotification = enabled;
    onChanged?.call();
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setBool('dailyPracticeNotification', enabled);
  }

  Future<void> setTheme(int index) async {
    themeName = themeList[index].name ?? "";
    onChanged?.call();
    _prefs ??= await SharedPreferences.getInstance();
    _prefs!.setString('themeName', themeName);
  }

  Future<void> setPieceStyle(int index) async {
    pieceStyle = pieceStyles[index];
    onChanged?.call();
    _prefs ??= await SharedPreferences.getInstance();
    _prefs!.setString('pieceStyle', pieceStyle);
  }

  Future<void> setMatchAppThemePieceColor(bool value) async {
    matchAppThemePieceColor = value;
    onChanged?.call();
    _prefs ??= await SharedPreferences.getInstance();
    _prefs!.setBool('matchAppThemePieceColor', value);
  }

  Future<void> setShowMoveHistory(bool show) async {
    showMoveHistory = show;
    onChanged?.call();
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setBool('showMoveHistory', show);
  }

  Future<void> setSoundEnabled(bool enabled) async {
    soundEnabled = enabled;
    onChanged?.call();
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setBool('soundEnabled', enabled);
  }

  Future<void> setShowHints(bool show) async {
    showHints = show;
    onChanged?.call();
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setBool('showHints', show);
  }

  Future<void> setShowNotation(bool show) async {
    showNotation = show;
    onChanged?.call();
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setBool('showNotation', show);
  }

  Future<void> setOrientationModes({
    required bool enableRotation,
    required bool enablePieceRotation,
    required bool flipOpponentPieces,
  }) async {
    this.enableRotation = enableRotation;
    this.enablePieceRotation = enablePieceRotation;
    this.flipOpponentPieces = flipOpponentPieces;
    onChanged?.call();
    _prefs ??= await SharedPreferences.getInstance();
    await Future.wait([
      _prefs!.setBool('enableRotation', enableRotation),
      _prefs!.setBool('enablePieceRotation', enablePieceRotation),
      _prefs!.setBool('flipOpponentPieces', flipOpponentPieces),
    ]);
  }

  Future<void> setEnableRotation(bool enable) async {
    await setOrientationModes(
      enableRotation: enable,
      enablePieceRotation: enable ? false : enablePieceRotation,
      flipOpponentPieces: enable ? false : flipOpponentPieces,
    );
  }

  Future<void> setEnablePieceRotation(bool enable) async {
    await setOrientationModes(
      enableRotation: enable ? false : enableRotation,
      enablePieceRotation: enable,
      flipOpponentPieces: enable ? false : flipOpponentPieces,
    );
  }

  Future<void> setFlipOpponentPieces(bool flip) async {
    await setOrientationModes(
      enableRotation: flip ? false : enableRotation,
      enablePieceRotation: flip ? false : enablePieceRotation,
      flipOpponentPieces: flip,
    );
  }

  Future<void> setEnableRotationAnimation(bool enable) async {
    enableRotationAnimation = enable;
    onChanged?.call();
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setBool('enableRotationAnimation', enable);
  }

  Future<void> setAllowUndoRedo(bool allow) async {
    allowUndoRedo = allow;
    onChanged?.call();
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setBool('allowUndoRedo', allow);
  }

  Future<void> setHapticEnabled(bool enabled) async {
    hapticEnabled = enabled;
    onChanged?.call();
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setBool('hapticEnabled', enabled);
  }

  Future<void> setShowCapturedPieces(bool show) async {
    showCapturedPieces = show;
    onChanged?.call();
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setBool('showCapturedPieces', show);
  }

  Future<void> setHasRatedApp(bool rated) async {
    hasRatedApp = rated;
    onChanged?.call();
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setBool('hasRatedApp', rated);
  }

  Future<void> setTimerIncrement(int increment) async {
    timerIncrement = increment;
    onChanged?.call();
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setInt('timerIncrement', increment);
  }

  Future<void> setTimerMode(String mode) async {
    timerMode = mode;
    onChanged?.call();
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setString('timerMode', mode);
  }

  Future<void> resetToDefaults() async {
    themeName = 'Forest Mint';
    pieceStyle = 'Classic';
    matchAppThemePieceColor = false;
    showMoveHistory = true;
    soundEnabled = true;
    showHints = true;
    showNotation = false;
    enableRotation = false;
    enablePieceRotation = false;
    flipOpponentPieces = true;
    enableRotationAnimation = false;
    allowUndoRedo = true;
    hapticEnabled = true;
    showCapturedPieces = true;
    dailyPracticeNotification = true;
    timerIncrement = 0;
    timerMode = TimerModes.increment;

    _prefs ??= await SharedPreferences.getInstance();
    await Future.wait([
      _prefs!.setString('themeName', themeName),
      _prefs!.setString('pieceStyle', pieceStyle),
      _prefs!.setBool('matchAppThemePieceColor', matchAppThemePieceColor),
      _prefs!.setBool('showMoveHistory', showMoveHistory),
      _prefs!.setBool('soundEnabled', soundEnabled),
      _prefs!.setBool('showHints', showHints),
      _prefs!.setBool('showNotation', showNotation),
      _prefs!.setBool('enableRotation', enableRotation),
      _prefs!.setBool('enablePieceRotation', enablePieceRotation),
      _prefs!.setBool('flipOpponentPieces', flipOpponentPieces),
      _prefs!.setBool('enableRotationAnimation', enableRotationAnimation),
      _prefs!.setBool('allowUndoRedo', allowUndoRedo),
      _prefs!.setBool('hapticEnabled', hapticEnabled),
      _prefs!.setBool('showCapturedPieces', showCapturedPieces),
      _prefs!.setBool('dailyPracticeNotification', dailyPracticeNotification),
      _prefs!.setInt('timerIncrement', timerIncrement),
      _prefs!.setString('timerMode', timerMode),
    ]);
    onChanged?.call();
  }
}
