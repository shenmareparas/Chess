import 'package:material_ui/material_ui.dart';

class AppTheme {
  String? name;
  LinearGradient? background;
  Color lightTile;
  Color darkTile;
  Color moveHint;
  Color checkHint;
  Color latestMove;
  Color notation;

  AppTheme({
    this.name,
    this.background,
    this.lightTile = const Color(0xFFC9B28F),
    this.darkTile = const Color(0xFF69493b),
    this.moveHint = const Color(0xdd5c81c4),
    this.latestMove = const Color(0xccc47937),
    this.checkHint = const Color(0x88ff0000),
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

  /// Vibrant, opaque confetti colors derived from this theme's palette.
  List<Color> get confettiColors {
    final candidates = <Color>[
      moveHint.withValues(alpha: 1.0),
      latestMove.withValues(alpha: 1.0),
      uiAccentColor,
      lightTile,
      uiPrimaryColor,
    ];
    final result = <Color>[];
    for (final color in candidates) {
      final hsv = HSVColor.fromColor(color);
      final saturation = hsv.saturation < 0.12
          ? hsv.saturation
          : hsv.saturation.clamp(0.65, 0.92);
      final value = hsv.value.clamp(0.88, 1.0);
      final boosted = hsv.withSaturation(saturation).withValue(value).toColor();
      if (!result.contains(boosted)) {
        result.add(boosted);
      }
    }
    const celebrationGold = Color(0xFFFFD166);
    if (!result.contains(celebrationGold)) {
      result.add(celebrationGold);
    }
    return result;
  }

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
      moveHint: const Color(0xCCC99A10),
      checkHint: const Color(0xCCFF5555),
      latestMove: const Color(0xAAFFDF7A),
      notation: const Color(0xFFC2D9C8),
    ),
    AppTheme(
      name: 'Midnight Slate',
      background: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF0E131D), Color(0xFF06080D)],
      ),
      lightTile: const Color(0xFFC2CBD6),
      darkTile: const Color(0xFF394659),
      moveHint: const Color(0xCC5B7FA6),
      checkHint: const Color(0xCCEF4444),
      latestMove: const Color(0x8894A3B8),
      notation: const Color(0xFFC2CBD6),
    ),
    AppTheme(
      name: 'Amoled Carbon',
      background: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF000000), Color(0xFF000000)],
      ),
      lightTile: const Color(0xFFCFD6DE),
      darkTile: const Color(0xFF3B434F),
      moveHint: const Color(0xCC6B7280),
      checkHint: const Color(0xCCEF4444),
      latestMove: const Color(0x8894A3B8),
      notation: const Color(0xFFFFFFFF),
    ),
    AppTheme(
      name: 'Royal Velvet',
      background: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF1A080A), Color(0xFF0B0304)],
      ),
      lightTile: const Color(0xFFCBBBA8),
      darkTile: const Color(0xFF6E1E26),
      moveHint: const Color(0xCCDC2626),
      checkHint: const Color(0xCCEF4444),
      latestMove: const Color(0x88F59E0B),
      notation: const Color(0xFFCBBBA8),
    ),
    AppTheme(
      name: 'Warm Walnut',
      background: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF23150E), Color(0xFF120A06)],
      ),
      lightTile: const Color(0xFFE6CCA9),
      darkTile: const Color(0xFF845339),
      moveHint: const Color(0xCCD97706),
      checkHint: const Color(0xCCEF4444),
      latestMove: const Color(0x88FB923C),
      notation: const Color(0xFFE6CCA9),
    ),
    AppTheme(
      name: 'Jargon Jade',
      background: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF051B1E), Color(0xFF020C0E)],
      ),
      lightTile: const Color(0xFFA7D7CE),
      darkTile: const Color(0xFF246168),
      moveHint: const Color(0xCC16A34A),
      checkHint: const Color(0xCCEF4444),
      latestMove: const Color(0x882DD4BF),
      notation: const Color(0xFFA7D7CE),
    ),
    AppTheme(
      name: 'Winter Glacier',
      background: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF121E2A), Color(0xFF091017)],
      ),
      lightTile: const Color(0xFFD2E3EE),
      darkTile: const Color(0xFF4F7894),
      moveHint: const Color(0xCC0EA5E9),
      checkHint: const Color(0xCCEF4444),
      latestMove: const Color(0x8822D3EE),
      notation: const Color(0xFFD2E3EE),
    ),
    AppTheme(
      name: 'Oceanic Breeze',
      background: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF061B22), Color(0xFF030D11)],
      ),
      lightTile: const Color(0xFFA8D8D4),
      darkTile: const Color(0xFF1F6A73),
      moveHint: const Color(0xCC0D9488),
      checkHint: const Color(0xCCEF4444),
      latestMove: const Color(0x8838BDF8),
      notation: const Color(0xFFA8D8D4),
    ),
    AppTheme(
      name: 'Lavender Dusk',
      background: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF161126), Color(0xFF0A0713)],
      ),
      lightTile: const Color(0xFFDDD4F2),
      darkTile: const Color(0xFF5E4B8B),
      moveHint: const Color(0xCCA855F7),
      checkHint: const Color(0xCCEF4444),
      latestMove: const Color(0x88F472B6),
      notation: const Color(0xFFDDD4F2),
    ),
  ];
  list.sort((a, b) => a.name?.compareTo(b.name ?? "") ?? 0);
  return list;
}
