import 'dart:math' as math;

import 'package:chess/model/app_themes.dart';
import 'package:chess/model/piece_color_themes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

double _contrastRatio(Color a, Color b) {
  final l1 = a.computeLuminance();
  final l2 = b.computeLuminance();
  final lighter = l1 > l2 ? l1 : l2;
  final darker = l1 > l2 ? l2 : l1;
  return (lighter + 0.05) / (darker + 0.05);
}

double _srgbToLinear(double channel) {
  return channel <= 0.04045
      ? channel / 12.92
      : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
}

(double, double, double) _rgbToLab(Color color) {
  final r = _srgbToLinear(color.r);
  final g = _srgbToLinear(color.g);
  final b = _srgbToLinear(color.b);

  final x = (0.4124564 * r + 0.3575761 * g + 0.1804375 * b) / 0.95047;
  final y = (0.2126729 * r + 0.7151522 * g + 0.0721750 * b) / 1.00000;
  final z = (0.0193339 * r + 0.1191920 * g + 0.9503041 * b) / 1.08883;

  double labF(double t) => t > 0.008856
      ? math.pow(t, 1.0 / 3.0).toDouble()
      : 7.787 * t + 16.0 / 116.0;

  final fx = labF(x);
  final fy = labF(y);
  final fz = labF(z);

  return (116.0 * fy - 16.0, 500.0 * (fx - fy), 200.0 * (fy - fz));
}

double _deltaE(Color c1, Color c2) {
  final (l1, a1, b1) = _rgbToLab(c1);
  final (l2, a2, b2) = _rgbToLab(c2);
  final dl = l1 - l2;
  final da = a1 - a2;
  final db = b1 - b2;
  return math.sqrt(dl * dl + da * da + db * db);
}

void main() {
  test('hint arrow stands out on both square colors', () {
    for (final theme in themeList) {
      final outline = theme.suggestionOutlineColor;
      final accent = theme.suggestionColor;
      expect(_contrastRatio(outline, accent), greaterThanOrEqualTo(9));
      for (final tile in [theme.lightTile, theme.darkTile]) {
        expect(
          math.max(_contrastRatio(tile, outline), _contrastRatio(tile, accent)),
          greaterThanOrEqualTo(3),
          reason: theme.name,
        );
      }
    }
  });

  group('AppTheme contrast guarantees', () {
    for (final theme in themeList) {
      final name = theme.name ?? 'unnamed';
      final bg = theme.background?.colors.first ?? const Color(0xFF0A0F0C);

      test('$name uiPrimaryColor has >= 8.5:1 contrast on background', () {
        expect(
          _contrastRatio(theme.uiPrimaryColor, bg),
          greaterThanOrEqualTo(8.5),
        );
      });

      test(
        '$name dimmed uiPrimaryColor (0.68 alpha) has >= 4.5:1 contrast',
        () {
          final dimmed = Color.alphaBlend(
            theme.uiPrimaryColor.withValues(alpha: 0.68),
            bg,
          );
          expect(_contrastRatio(dimmed, bg), greaterThanOrEqualTo(4.5));
        },
      );

      test('$name uiAccentColor is opaque and has >= 5.5:1 contrast', () {
        expect(theme.uiAccentColor.a, equals(1.0));
        expect(
          _contrastRatio(theme.uiAccentColor, bg),
          greaterThanOrEqualTo(5.5),
        );
      });

      test('$name onLightTileColor has >= 5.5:1 contrast on lightTile', () {
        expect(
          _contrastRatio(theme.onLightTileColor, theme.lightTile),
          greaterThanOrEqualTo(5.5),
        );
      });

      test('$name onDarkTileColor has >= 4.5:1 contrast on darkTile', () {
        expect(
          _contrastRatio(theme.onDarkTileColor, theme.darkTile),
          greaterThanOrEqualTo(4.5),
        );
      });

      test('$name moveHint is visible on both lightTile and darkTile', () {
        final onLight = Color.alphaBlend(theme.moveHint, theme.lightTile);
        final onDark = Color.alphaBlend(theme.moveHint, theme.darkTile);
        expect(
          _contrastRatio(onLight, theme.lightTile),
          greaterThanOrEqualTo(1.5),
          reason: '$name moveHint on lightTile',
        );
        expect(
          _contrastRatio(onDark, theme.darkTile),
          greaterThanOrEqualTo(1.5),
          reason: '$name moveHint on darkTile',
        );
      });

      test('$name latestMove is visible on both lightTile and darkTile', () {
        final onLight = Color.alphaBlend(theme.latestMove, theme.lightTile);
        final onDark = Color.alphaBlend(theme.latestMove, theme.darkTile);
        expect(
          _contrastRatio(onLight, theme.lightTile),
          greaterThanOrEqualTo(1.08),
          reason: '$name latestMove on lightTile',
        );
        expect(
          _contrastRatio(onDark, theme.darkTile),
          greaterThanOrEqualTo(1.3),
          reason: '$name latestMove on darkTile',
        );
      });

      test(
        '$name contrastTextOn picks readable ink on translucent surfaces',
        () {
          for (final alpha in [0.12, 0.45, 0.72]) {
            final surface = theme.lightTile.withValues(alpha: alpha);
            final composited = Color.alphaBlend(surface, bg);
            final textColor = theme.contrastTextOn(surface);
            expect(
              _contrastRatio(textColor, composited),
              greaterThanOrEqualTo(4.5),
              reason: '$name at alpha=$alpha',
            );
          }
        },
      );

      test('$name piece colors have clear lighter/darker side separation', () {
        final whiteLum = theme.pieceWhiteColor.computeLuminance();
        final blackLum = theme.pieceBlackColor.computeLuminance();
        expect(whiteLum, greaterThan(blackLum));
        expect(
          _contrastRatio(theme.pieceWhiteColor, theme.pieceBlackColor),
          greaterThanOrEqualTo(8.0),
          reason: '$name side contrast ratio',
        );
        final (whiteL, _, _) = _rgbToLab(theme.pieceWhiteColor);
        final (blackL, _, _) = _rgbToLab(theme.pieceBlackColor);
        expect(
          whiteL - blackL,
          greaterThanOrEqualTo(60.0),
          reason: '$name CIELAB L* side separation',
        );
        expect(
          _contrastRatio(theme.pieceWhiteLineColor, theme.pieceWhiteColor),
          greaterThanOrEqualTo(8.0),
          reason: '$name pieceWhiteLineColor contrast on pieceWhiteColor',
        );
        expect(
          theme.pieceWhiteLineColor.computeLuminance(),
          lessThan(0.05),
          reason:
              '$name pieceWhiteLineColor stays dark for light-tile edge contrast',
        );
        expect(
          _contrastRatio(theme.pieceBlackLineColor, theme.pieceBlackColor),
          greaterThanOrEqualTo(7.0),
          reason: '$name pieceBlackLineColor legibility on pieceBlackColor',
        );
        expect(
          theme.pieceBlackLineColor.computeLuminance(),
          greaterThan(0.45),
          reason:
              '$name pieceBlackLineColor stays light for dark-tile edge contrast',
        );
      });

      test(
        '$name piece colors stay distinct from opposing tiles and hints',
        () {
          expect(
            _contrastRatio(theme.pieceWhiteColor, theme.darkTile),
            greaterThanOrEqualTo(3.5),
            reason: '$name pieceWhiteColor vs darkTile',
          );
          expect(
            _contrastRatio(theme.pieceBlackColor, theme.lightTile),
            greaterThanOrEqualTo(8.0),
            reason: '$name pieceBlackColor vs lightTile',
          );

          final rawMoveHint = theme.moveHint.withValues(alpha: 1.0);
          final rawCheckHint = theme.checkHint.withValues(alpha: 1.0);
          expect(
            _deltaE(theme.pieceWhiteColor, rawMoveHint),
            greaterThanOrEqualTo(45.0),
            reason: '$name pieceWhiteColor vs moveHint',
          );
          expect(
            _deltaE(theme.pieceBlackColor, rawMoveHint),
            greaterThanOrEqualTo(30.0),
            reason: '$name pieceBlackColor vs moveHint',
          );
          expect(
            _deltaE(theme.pieceWhiteColor, rawCheckHint),
            greaterThanOrEqualTo(60.0),
            reason: '$name pieceWhiteColor vs checkHint',
          );
          expect(
            _deltaE(theme.pieceBlackColor, rawCheckHint),
            greaterThanOrEqualTo(65.0),
            reason: '$name pieceBlackColor vs checkHint',
          );
        },
      );
    }

    test(
      'silhouette outlines apply only to un-outlined styles in Match App Theme',
      () {
        final themeColor = PieceColorTheme.fromAppTheme(themeList.first);
        for (final style in ['Classic', '8-bit', 'Angular', 'Letters']) {
          expect(themeColor.outlineColorForSide(true, style), isNotNull);
          expect(themeColor.outlineColorForSide(false, style), isNotNull);
          expect(
            PieceColorTheme.classic.outlineColorForSide(true, style),
            isNull,
          );
          expect(
            PieceColorTheme.classic.outlineColorForSide(false, style),
            isNull,
          );
        }
        for (final style in ['Fairytale', 'Oldschool']) {
          expect(themeColor.outlineColorForSide(true, style), isNull);
          expect(themeColor.outlineColorForSide(false, style), isNull);
        }
      },
    );
  });
}
