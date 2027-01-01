import 'package:flutter/painting.dart';

class AppTheme {
  String? name;
  LinearGradient? background;
  Color lightTile;
  Color darkTile;
  Color moveHint;
  Color checkHint;
  Color latestMove;
  Color pieceWhiteColor;
  Color pieceWhiteLineColor;
  Color pieceBlackColor;
  Color pieceBlackLineColor;

  AppTheme({
    this.name,
    this.background,
    this.lightTile = const Color(0xFFC9B28F),
    this.darkTile = const Color(0xFF69493b),
    this.moveHint = const Color(0xdd5c81c4),
    this.latestMove = const Color(0xccc47937),
    this.checkHint = const Color(0x88ff0000),
    this.pieceWhiteColor = const Color(0xFFFFFBF2),
    this.pieceWhiteLineColor = const Color(0xFF1A1A1E),
    this.pieceBlackColor = const Color(0xFF141414),
    this.pieceBlackLineColor = const Color(0xFFD8D8D8),
  });

  // A 9:1 pair keeps at least one stroke at 3:1 against any square.
  late final Color suggestionColor = _ensureContrast(uiAccentColor, _bgBase, 9);
  Color get suggestionOutlineColor => _bgBase;

  Color get _bgBase => background?.colors.first ?? const Color(0xFF0A0F0C);

  /// High-contrast primary text/icon color derived from [lightTile] against
  /// the theme background. Preserves the theme's hue while guaranteeing >= 8.5:1
  /// contrast so dimmed labels remain legible.
  late final Color uiPrimaryColor = _ensureContrast(lightTile, _bgBase, 8.5);

  /// High-contrast opaque accent color derived from [moveHint] against the
  /// theme background (minimum 5.5:1 contrast).
  late final Color uiAccentColor = _ensureContrast(
    moveHint.withValues(alpha: 1.0),
    _bgBase,
    5.5,
  );

  /// Visible active-pill background for segmented controls and pickers,
  /// blending [darkTile] toward [uiPrimaryColor] so dark themes stay distinct
  /// from dark track backgrounds.
  late final Color uiActiveBgColor = Color.lerp(
    darkTile,
    uiPrimaryColor,
    0.35,
  )!
      .withValues(alpha: 0.45);

  /// High-contrast text color derived from [darkTile] for placement on
  /// [lightTile] surfaces (minimum 5.5:1 contrast).
  late final Color onLightTileColor = _ensureContrast(darkTile, lightTile, 5.5);

  /// Vibrant, opaque confetti colors derived from this theme's palette.
  late final List<Color> confettiColors = _computeConfettiColors();

  List<Color> _computeConfettiColors() {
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
    return List<Color>.unmodifiable(result);
  }

  /// High-contrast text color derived from [lightTile] for placement on
  /// [darkTile] surfaces (minimum 4.5:1 contrast, e.g. board notation).
  late final Color onDarkTileColor = _ensureContrast(lightTile, darkTile, 4.5);

  /// Returns either white or black ink for [surface] (which may be translucent),
  /// compositing it over the theme background first so alpha-blended surfaces
  /// are measured accurately.
  Color contrastTextOn(Color surface) {
    final composited =
        surface.a < 1.0 ? Color.alphaBlend(surface, _bgBase) : surface;
    const lightText = Color(0xFFFFFFFF);
    const darkText = Color(0xFF000000);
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
    const white = Color(0xFFFFFFFF);
    const black = Color(0xFF000000);
    final target =
        _contrastRatio(white, bg) >= _contrastRatio(black, bg) ? white : black;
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
      pieceWhiteColor: const Color(0xFFF0DFC2),
      pieceWhiteLineColor: const Color(0xFF241811),
      pieceBlackColor: const Color(0xFF3D1F16),
      pieceBlackLineColor: const Color(0xFFDFC6A0),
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
      pieceWhiteColor: const Color(0xFFE6C687),
      pieceWhiteLineColor: const Color(0xFF181A20),
      pieceBlackColor: const Color(0xFF2E1C18),
      pieceBlackLineColor: const Color(0xFFD6C29F),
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
      pieceWhiteColor: const Color(0xFFEBD08B),
      pieceWhiteLineColor: const Color(0xFF1B1710),
      pieceBlackColor: const Color(0xFF182234),
      pieceBlackLineColor: const Color(0xFFC9B996),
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
      pieceWhiteColor: const Color(0xFFEDE5D8),
      pieceWhiteLineColor: const Color(0xFF161419),
      pieceBlackColor: const Color(0xFF182033),
      pieceBlackLineColor: const Color(0xFFC7CCD6),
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
      pieceWhiteColor: const Color(0xFFEAEAE6),
      pieceWhiteLineColor: const Color(0xFF171412),
      pieceBlackColor: const Color(0xFF1A262B),
      pieceBlackLineColor: const Color(0xFFC8CDD1),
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
      pieceWhiteColor: const Color(0xFFF2DEC0),
      pieceWhiteLineColor: const Color(0xFF1D1712),
      pieceBlackColor: const Color(0xFF362118),
      pieceBlackLineColor: const Color(0xFFD8C3A5),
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
      pieceWhiteColor: const Color(0xFFF2E4CC),
      pieceWhiteLineColor: const Color(0xFF181C24),
      pieceBlackColor: const Color(0xFF2A1E1B),
      pieceBlackLineColor: const Color(0xFFD6CFC5),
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
      pieceWhiteColor: const Color(0xFFF2DFC4),
      pieceWhiteLineColor: const Color(0xFF121C2B),
      pieceBlackColor: const Color(0xFF15243D),
      pieceBlackLineColor: const Color(0xFFCBD5E1),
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
      pieceWhiteColor: const Color(0xFFF3E6CF),
      pieceWhiteLineColor: const Color(0xFF1D1729),
      pieceBlackColor: const Color(0xFF19223B),
      pieceBlackLineColor: const Color(0xFFC8CEDE),
    ),
  ];
  list.sort((a, b) => a.name?.compareTo(b.name ?? "") ?? 0);
  return list;
}
