import 'dart:ui' as ui;

import 'package:flutter/services.dart';

import '../model/piece_color_themes.dart';
import 'shared_functions.dart';

/// Bounded LRU cache of pre-tinted (and optionally silhouette-outlined)
/// [ui.Image] handles for UI widgets such as previews, tombstones, and dialogs.
///
/// Callers receive cloned [ui.Image] handles via [acquire] and [getSync] and
/// must dispose their returned handle when no longer displayed.
class PieceImageCache {
  PieceImageCache._();

  static const int maxEntries = 36;
  static final Map<String, ui.Image> _cache = <String, ui.Image>{};
  static final Map<String, Future<ui.Image?>> _inFlight =
      <String, Future<ui.Image?>>{};

  static String buildKey({
    required String pieceStyle,
    required String pieceName,
    required bool isWhite,
    required PieceColorTheme colorTheme,
    required int targetPx,
  }) {
    final formatted = formatPieceStyle(pieceStyle);
    return '${formatted}_${pieceName}_${isWhite ? 'w' : 'b'}_${colorTheme.name}_$targetPx';
  }

  /// Returns a cloned [ui.Image] synchronously if already baked, or `null`.
  static ui.Image? getSync(String key) {
    final existing = _cache.remove(key);
    if (existing == null) return null;
    // Re-insert at tail to mark as most-recently-used.
    _cache[key] = existing;
    return existing.clone();
  }

  /// Loads, tints, and optionally outlines the piece into the cache, returning
  /// a cloned [ui.Image] handle for the caller to own and dispose.
  static Future<ui.Image?> acquire({
    required String pieceStyle,
    required String pieceName,
    required bool isWhite,
    required PieceColorTheme colorTheme,
    required int targetPx,
  }) async {
    final key = buildKey(
      pieceStyle: pieceStyle,
      pieceName: pieceName,
      isWhite: isWhite,
      colorTheme: colorTheme,
      targetPx: targetPx,
    );
    final hit = getSync(key);
    if (hit != null) return hit;

    final pending = _inFlight[key];
    if (pending != null) {
      final result = await pending;
      return result?.clone();
    }

    final future = _bakePiece(
      key: key,
      pieceStyle: pieceStyle,
      pieceName: pieceName,
      isWhite: isWhite,
      colorTheme: colorTheme,
      targetPx: targetPx,
    );
    _inFlight[key] = future;
    try {
      final result = await future;
      return result?.clone();
    } finally {
      _inFlight.remove(key);
    }
  }

  static Future<ui.Image?> _bakePiece({
    required String key,
    required String pieceStyle,
    required String pieceName,
    required bool isWhite,
    required PieceColorTheme colorTheme,
    required int targetPx,
  }) async {
    try {
      final formatted = formatPieceStyle(pieceStyle);
      final assetPath = 'assets/images/pieces/$formatted/$pieceName.webp';
      final byteData = await rootBundle.load(assetPath);
      final codec = await ui.instantiateImageCodec(
        byteData.buffer.asUint8List(),
        targetWidth: targetPx,
        targetHeight: targetPx,
      );
      final ui.FrameInfo frame;
      try {
        frame = await codec.getNextFrame();
      } finally {
        codec.dispose();
      }
      final src = frame.image;
      final w = src.width;
      final h = src.height;
      final srcRect = ui.Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble());

      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      final outlineColor = colorTheme.outlineColorForSide(isWhite, pieceStyle);
      final double strokePx = outlineColor != null ? w * 0.020 : 0.0;
      // Inset by stroke + 1.5px anti-aliasing margin so outer edges never clip.
      final double padPx = outlineColor != null ? strokePx + 1.5 : 0.0;
      final dstRect = padPx > 0
          ? ui.Rect.fromLTWH(padPx, padPx, w - padPx * 2, h - padPx * 2)
          : srcRect;
      if (outlineColor != null) {
        final outlinePaint = ui.Paint()
          ..filterQuality = ui.FilterQuality.high
          ..colorFilter = ui.ColorFilter.mode(outlineColor, ui.BlendMode.srcIn);
        for (final (ox, oy) in PieceColorTheme.outlineDirections) {
          canvas.drawImageRect(
            src,
            srcRect,
            dstRect.shift(ui.Offset(ox * strokePx, oy * strokePx)),
            outlinePaint,
          );
        }
      }

      final paint = ui.Paint()..filterQuality = ui.FilterQuality.high;
      final colorFilter = colorTheme.colorFilterForSide(isWhite);
      if (colorFilter != null) {
        paint.colorFilter = colorFilter;
      }
      canvas.drawImageRect(src, srcRect, dstRect, paint);

      final picture = recorder.endRecording();
      final baked = await picture.toImage(w, h);
      src.dispose();
      picture.dispose();

      _insertLru(key, baked);
      return baked;
    } catch (_) {
      return null;
    }
  }

  static void _insertLru(String key, ui.Image image) {
    final prev = _cache.remove(key);
    prev?.dispose();
    while (_cache.length >= maxEntries) {
      final oldestKey = _cache.keys.first;
      _cache.remove(oldestKey)?.dispose();
    }
    _cache[key] = image;
  }
}
