import 'package:chess/model/app_themes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

double _contrastRatio(Color a, Color b) {
  final l1 = a.computeLuminance();
  final l2 = b.computeLuminance();
  final lighter = l1 > l2 ? l1 : l2;
  final darker = l1 > l2 ? l2 : l1;
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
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
    }
  });
}
