import 'package:flutter/painting.dart';

import 'app_themes.dart';

/// Represents a color tint theme applied to chess pieces via [ColorFilter].
class PieceColorTheme {
  final String name;
  final Color? whiteColor;
  final Color? blackColor;
  final Color? blackLineColor;

  const PieceColorTheme({
    required this.name,
    this.whiteColor,
    this.blackColor,
    this.blackLineColor,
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
      blackColor: theme.pieceBlackColor,
      blackLineColor: theme.pieceBlackLineColor,
    );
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
