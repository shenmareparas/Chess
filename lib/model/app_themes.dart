import 'package:material_ui/material_ui.dart';

class AppTheme {
  String? name;
  LinearGradient? background;
  Color lightTile;
  Color darkTile;
  Color moveHint;
  Color checkHint;
  Color latestMove;
  Color border;
  Color notation;

  AppTheme({
    this.name,
    this.background,
    this.lightTile = const Color(0xFFC9B28F),
    this.darkTile = const Color(0xFF69493b),
    this.moveHint = const Color(0xdd5c81c4),
    this.latestMove = const Color(0xccc47937),
    this.checkHint = const Color(0x88ff0000),
    this.border = const Color(0xffffffff),
    this.notation = const Color(0xFFE0E0E0),
  });

  Color get _bgBase => background?.colors.first ?? const Color(0xFF0A0F0C);

  /// High-contrast primary text/icon color derived from [lightTile] against
  /// the theme background. Preserves the theme's hue while guaranteeing >= 8.5:1
  /// contrast so dimmed labels remain legible.
  Color get uiPrimaryColor => _ensureContrast(lightTile, _bgBase, 8.5);

  /// High-contrast opaque accent color derived from [moveHint] against the
  /// theme background (minimum 5.5:1 contrast).
  Color get uiAccentColor =>
      _ensureContrast(moveHint.withValues(alpha: 1.0), _bgBase, 5.5);

  /// Visible active-pill background for segmented controls and pickers,
  /// blending [darkTile] toward [uiPrimaryColor] so dark themes stay distinct
  /// from dark track backgrounds.
  Color get uiActiveBgColor =>
      Color.lerp(darkTile, uiPrimaryColor, 0.35)!.withValues(alpha: 0.45);

  /// High-contrast text color derived from [darkTile] for placement on
  /// [lightTile] surfaces (minimum 5.5:1 contrast).
  Color get onLightTileColor => _ensureContrast(darkTile, lightTile, 5.5);

  /// High-contrast text color derived from [lightTile] for placement on
  /// [darkTile] surfaces (minimum 4.5:1 contrast, e.g. board notation).
  Color get onDarkTileColor => _ensureContrast(lightTile, darkTile, 4.5);

  /// Returns either white or black ink for [surface] (which may be translucent),
  /// compositing it over the theme background first so alpha-blended surfaces
  /// are measured accurately.
  Color contrastTextOn(Color surface) {
    final composited =
        surface.a < 1.0 ? Color.alphaBlend(surface, _bgBase) : surface;
    const lightText = Colors.white;
    const darkText = Colors.black;
    return _contrastRatio(lightText, composited) >=
            _contrastRatio(darkText, composited)
        ? lightText
        : darkText;
  }

  static double _contrastRatio(Color a, Color b) {
    final l1 = a.computeLuminance();
    final l2 = b.computeLuminance();
    final lighter = l1 > l2 ? l1 : l2;
    final darker = l1 > l2 ? l2 : l1;
    return (lighter + 0.05) / (darker + 0.05);
  }

  static Color _ensureContrast(Color fg, Color bg, double minRatio) {
    final opaqueFg = fg.withValues(alpha: 1.0);
    if (_contrastRatio(opaqueFg, bg) >= minRatio) {
      return opaqueFg;
    }
    final target =
        _contrastRatio(Colors.white, bg) >= _contrastRatio(Colors.black, bg)
            ? Colors.white
            : Colors.black;
    for (var step = 1; step <= 20; step++) {
      final candidate = Color.lerp(opaqueFg, target, step / 20.0)!;
      if (_contrastRatio(candidate, bg) >= minRatio) {
        return candidate;
      }
    }
    return target;
  }
}

final List<AppTheme> themeList = _buildThemeList();

List<AppTheme> _buildThemeList() {
  var list = <AppTheme>[
    AppTheme(
      name: 'Forest Mint',
      background: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF0F1B15), Color(0xFF0A0F0D)],
      ),
      lightTile: const Color(0xFFC2D9C8),
      darkTile: const Color(0xFF43614E),
      moveHint: const Color(0xCCC88A14),
      checkHint: const Color(0xCCFF5555),
      latestMove: const Color(0xAAFFDF7A),
      border: const Color(0xFF0A0F0D),
      notation: const Color(0xFFC2D9C8),
    ),
    AppTheme(
      name: 'Midnight Slate',
      background: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF141923), Color(0xFF0B0E14)],
      ),
      lightTile: const Color(0xFFD2D8E0),
      darkTile: const Color(0xFF4C5E77),
      moveHint: const Color(0xCC4A89F3),
      checkHint: const Color(0xCCFF5555),
      latestMove: const Color(0xAA9EC4FA),
      border: const Color(0xFF0B0E14),
      notation: const Color(0xFFD2D8E0),
    ),
    AppTheme(
      name: 'Amoled Carbon',
      background: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF000000), Color(0xFF000000)],
      ),
      lightTile: const Color(0xFFC4CCD4),
      darkTile: const Color(0xFF3E4652),
      moveHint: const Color(0xCC8B9BB4),
      checkHint: const Color(0xCCFF5555),
      latestMove: const Color(0xAA64748B),
      border: const Color(0xFF1F2937),
      notation: const Color(0xFFFFFFFF),
    ),
    AppTheme(
      name: 'Royal Velvet',
      background: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF1E0E18), Color(0xFF0F070C)],
      ),
      lightTile: const Color(0xFFE5B2B8),
      darkTile: const Color(0xFF8C3E56),
      moveHint: const Color(0xCCB87B0E),
      checkHint: const Color(0xCCFF5555),
      latestMove: const Color(0xAAFFE088),
      border: const Color(0xFF0F070C),
      notation: const Color(0xFFE5B2B8),
    ),
    AppTheme(
      name: 'Warm Walnut',
      background: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF22150E), Color(0xFF130B07)],
      ),
      lightTile: const Color(0xFFE2C4A2),
      darkTile: const Color(0xFF86553B),
      moveHint: const Color(0xCCC67C28),
      checkHint: const Color(0xCCFF5555),
      latestMove: const Color(0xAAFFD15C),
      border: const Color(0xFF130B07),
      notation: const Color(0xFFE2C4A2),
    ),
    AppTheme(
      name: 'Jargon Jade',
      background: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF04191C), Color(0xFF020C0E)],
      ),
      lightTile: const Color(0xFF5C9E92),
      darkTile: const Color(0xFF1B555C),
      moveHint: const Color(0xCC8AE84A),
      checkHint: const Color(0xCCFF5555),
      latestMove: const Color(0xAA79D2FF),
      border: const Color(0xFF020C0E),
      notation: const Color(0xFF5C9E92),
    ),
    AppTheme(
      name: 'Winter Glacier',
      background: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF131E29), Color(0xFF0B1118)],
      ),
      lightTile: const Color(0xFFC9DCE8),
      darkTile: const Color(0xFF557C96),
      moveHint: const Color(0xCC1CB0F6),
      checkHint: const Color(0xCCFF5555),
      latestMove: const Color(0xAA9EC4FA),
      border: const Color(0xFF0B1118),
      notation: const Color(0xFFC9DCE8),
    ),
    AppTheme(
      name: 'Oceanic Breeze',
      background: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF091624), Color(0xFF040A10)],
      ),
      lightTile: const Color(0xFFA5C3E2),
      darkTile: const Color(0xFF335880),
      moveHint: const Color(0xCC0097A7),
      checkHint: const Color(0xCCFF5555),
      latestMove: const Color(0xAAFFE088),
      border: const Color(0xFF040A10),
      notation: const Color(0xFFA5C3E2),
    ),
    AppTheme(
      name: 'Lavender Dusk',
      background: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF161124), Color(0xFF0B0814)],
      ),
      lightTile: const Color(0xFFD8CCF0),
      darkTile: const Color(0xFF5D4B82),
      moveHint: const Color(0xCCA855F7),
      checkHint: const Color(0xCCFF5555),
      latestMove: const Color(0xAAC084FC),
      border: const Color(0xFF0B0814),
      notation: const Color(0xFFD8CCF0),
    ),
  ];
  list.sort((a, b) => a.name?.compareTo(b.name ?? "") ?? 0);
  return list;
}
