import 'package:flutter/painting.dart';

import '../logic/shared_functions.dart';
import 'app_themes.dart';

/// Represents a color tint theme applied to chess pieces via [ColorFilter].
class PieceColorTheme {
  final String name;
  final Color? whiteColor;
  final Color? whiteLineColor;
  final Color? blackColor;
  final Color? blackLineColor;
  final bool enableSilhouetteOutline;

  const PieceColorTheme({
    required this.name,
    this.whiteColor,
    this.whiteLineColor,
    this.blackColor,
    this.blackLineColor,
    this.enableSilhouetteOutline = false,
  });

  /// Classic pure white and deep black (#141414 with #D8D8D8 inner lines).
  static const PieceColorTheme classic = PieceColorTheme(
    name: 'Classic',
    blackColor: Color(0xFF141414),
    blackLineColor: Color(0xFFD8D8D8),
  );

  /// Piece colors tailored to the given [AppTheme].
  factory PieceColorTheme.fromAppTheme(AppTheme theme) {
    return PieceColorTheme(
      name: 'theme_${theme.name ?? 'default'}',
      whiteColor: theme.pieceWhiteColor,
      whiteLineColor: theme.pieceWhiteLineColor,
      blackColor: theme.pieceBlackColor,
      blackLineColor: theme.pieceBlackLineColor,
      enableSilhouetteOutline: true,
    );
  }

  /// Unit offsets used to render crisp 8-direction silhouette outlines.
  static const List<(double, double)> outlineDirections = <(double, double)>[
    (1, 0),
    (-1, 0),
    (0, 1),
    (0, -1),
    (0.7071, 0.7071),
    (-0.7071, 0.7071),
    (0.7071, -0.7071),
    (-0.7071, -0.7071),
  ];

  /// Styles whose `.webp` assets already include hand-drawn dark outlines.
  static bool isOutlinedStyle(String pieceStyle) {
    final formatted = formatPieceStyle(pieceStyle);
    return formatted == 'fairytale' || formatted == 'oldschool';
  }

  /// Returns a subtle contrast outline color for silhouette-only piece styles
  /// (`classic`, `8-bit`, `angular`, `letters`), or `null` when disabled.
  Color? outlineColorForSide(bool isWhite, String pieceStyle) {
    if (!enableSilhouetteOutline || isOutlinedStyle(pieceStyle)) {
      return null;
    }
    if (isWhite) {
      return whiteLineColor?.withValues(alpha: 0.90);
    }
    return blackLineColor?.withValues(alpha: 0.85);
  }

  /// Maps white body pixels (`255`) to [bodyColor] and black outline/detail
  /// pixels (`0`) to [lineColor] while preserving alpha.
  static ColorFilter _dualToneFilter(Color bodyColor, Color lineColor) {
    final double rB = bodyColor.r * 255.0;
    final double gB = bodyColor.g * 255.0;
    final double bB = bodyColor.b * 255.0;
    final double rL = lineColor.r * 255.0;
    final double gL = lineColor.g * 255.0;
    final double bL = lineColor.b * 255.0;

    return ColorFilter.matrix(<double>[
      (rB - rL) / 255.0,
      0,
      0,
      0,
      rL,
      0,
      (gB - gL) / 255.0,
      0,
      0,
      gL,
      0,
      0,
      (bB - bL) / 255.0,
      0,
      bL,
      0,
      0,
      0,
      1,
      0,
    ]);
  }

  /// Returns the [ColorFilter] to apply to a `*_white.png` asset for [isWhite].
  ColorFilter? colorFilterForSide(bool isWhite) {
    if (!isWhite && blackColor != null && blackLineColor != null) {
      return _dualToneFilter(blackColor!, blackLineColor!);
    }
    final Color? tint = isWhite ? whiteColor : blackColor;
    if (tint == null) return null;
    return ColorFilter.mode(tint, BlendMode.modulate);
  }
}
