import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../../logic/piece_image_cache.dart';
import '../../../logic/shared_functions.dart';
import '../../../model/piece_color_themes.dart';

/// Renders a chess piece from its single-set `.webp` asset with a
/// [PieceColorTheme] tint (and optional silhouette outline) baked into a
/// bounded [PieceImageCache] [ui.Image] for single-layer rendering.
class TintedPieceImage extends StatefulWidget {
  final String pieceStyle;
  final String pieceName;
  final bool isWhite;
  final PieceColorTheme colorTheme;
  final double? width;
  final double? height;

  const TintedPieceImage({
    super.key,
    required this.pieceStyle,
    required this.pieceName,
    required this.isWhite,
    required this.colorTheme,
    this.width,
    this.height,
  });

  @override
  State<TintedPieceImage> createState() => _TintedPieceImageState();
}

class _TintedPieceImageState extends State<TintedPieceImage> {
  ui.Image? _ownedImage;
  int _requestId = 0;

  int get _targetPx {
    final maxDim = (widget.width ?? widget.height ?? 64.0);
    return maxDim > 96.0 ? 384 : 256;
  }

  String get _cacheKey => PieceImageCache.buildKey(
    pieceStyle: widget.pieceStyle,
    pieceName: widget.pieceName,
    isWhite: widget.isWhite,
    colorTheme: widget.colorTheme,
    targetPx: _targetPx,
  );

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  @override
  void didUpdateWidget(TintedPieceImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pieceStyle != widget.pieceStyle ||
        oldWidget.pieceName != widget.pieceName ||
        oldWidget.isWhite != widget.isWhite ||
        oldWidget.colorTheme.name != widget.colorTheme.name ||
        oldWidget.width != widget.width ||
        oldWidget.height != widget.height) {
      _loadImage();
    }
  }

  @override
  void dispose() {
    _requestId++;
    _ownedImage?.dispose();
    _ownedImage = null;
    super.dispose();
  }

  void _loadImage() {
    final syncHit = PieceImageCache.getSync(_cacheKey);
    if (syncHit != null) {
      _requestId++;
      _ownedImage?.dispose();
      _ownedImage = syncHit;
      return;
    }

    final req = ++_requestId;
    PieceImageCache.acquire(
      pieceStyle: widget.pieceStyle,
      pieceName: widget.pieceName,
      isWhite: widget.isWhite,
      colorTheme: widget.colorTheme,
      targetPx: _targetPx,
    ).then((baked) {
      if (!mounted || req != _requestId) {
        baked?.dispose();
        return;
      }
      if (baked != null) {
        setState(() {
          _ownedImage?.dispose();
          _ownedImage = baked;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_ownedImage != null) {
      return RawImage(
        image: _ownedImage,
        width: widget.width,
        height: widget.height,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
      );
    }

    final formattedStyle = formatPieceStyle(widget.pieceStyle);
    final String assetPath =
        'assets/images/pieces/$formattedStyle/${widget.pieceName}.webp';
    final image = Image.asset(
      assetPath,
      width: widget.width,
      height: widget.height,
      fit: BoxFit.contain,
      cacheWidth: _targetPx,
      cacheHeight: _targetPx,
    );

    final ColorFilter? colorFilter = widget.colorTheme.colorFilterForSide(
      widget.isWhite,
    );
    return colorFilter == null
        ? image
        : ColorFiltered(colorFilter: colorFilter, child: image);
  }
}
