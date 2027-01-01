import 'dart:ui' as ui;

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart' as dc;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../model/app_themes.dart';
import '../model/piece_color_themes.dart';
import '../model/player.dart';
import 'chess_notation_service.dart';
import 'move_calculation/move_classes/move.dart';
import 'move_calculation/move_classes/move_record.dart';
import 'piece_assets.dart';

/// Read-only inputs for rendering a position or changing orientation.
abstract interface class BoardPresentation {
  List<MoveRecord>? get displayedMoves;
  Move? get latestMove;
  Player get turn;
  Player get playerSide;
  bool get gameOver;
  bool get isAIsTurn;
  bool get playingWithAI;
  bool get promotionRequested;
  bool get showHints;
  bool get enableRotation;
  bool get enablePieceRotation;
  bool get flipOpponentPieces;
  int get playerCount;
  int? get historyViewIndex;
}

/// Stateless bridge between the internal [ChessBoard] / [BoardPresentation] state
/// and `chessground`'s [GameData] / [ChessboardSettings] API.
class ChessgroundAdapter {
  ChessgroundAdapter._();

  static final Map<String, PieceAssets> _pieceAssetsCache = {};
  static final List<String> _loadedSetKeys = [];
  static const int _maxCachedPieceSets = 2;

  /// Preloads all 12 piece images for [pieceStyleName] into [ChessgroundImages]
  /// with a 10% transparent margin on each side to match the app's piece sizing.
  static Future<void> preloadPieceStyle(
    String pieceStyleName, {
    PieceColorTheme? colorTheme,
  }) async {
    final activeColorTheme = colorTheme ?? PieceColorTheme.classic;
    final formatted = formatPieceStyle(pieceStyleName);
    final colorName = activeColorTheme.name;
    final cacheKey = '${formatted}_$colorName';
    if (_loadedSetKeys.contains(cacheKey)) {
      _loadedSetKeys.remove(cacheKey);
      _loadedSetKeys.add(cacheKey);
      return;
    }
    _loadedSetKeys.add(cacheKey);

    final assets = buildPieceAssets(
      pieceStyleName,
      colorThemeName: activeColorTheme.name,
    );

    await Future.wait(
      assets.entries.map((entry) {
        final bool isWhite = entry.key.side == dc.Side.white;
        return _loadPaddedAsset(
          entry.value,
          sourceAssetName: entry.value.assetName,
          colorFilter: activeColorTheme.colorFilterForSide(isWhite),
          outlineColor: activeColorTheme.outlineColorForSide(
            isWhite,
            pieceStyleName,
          ),
        );
      }),
    );

    while (_loadedSetKeys.length > _maxCachedPieceSets) {
      final evictedKey = _loadedSetKeys.removeAt(0);
      final evictedAssets = _pieceAssetsCache.remove(evictedKey);
      if (evictedAssets != null) {
        for (final asset in evictedAssets.values) {
          ChessgroundImages.instance.evict(asset);
        }
      }
    }
  }

  static Future<void> _loadPaddedAsset(
    AssetImage targetAsset, {
    required String sourceAssetName,
    ui.ColorFilter? colorFilter,
    ui.Color? outlineColor,
  }) async {
    try {
      final byteData = await rootBundle.load(sourceAssetName);
      final codec = await ui.instantiateImageCodec(
        byteData.buffer.asUint8List(),
      );
      final ui.FrameInfo frame;
      try {
        frame = await codec.getNextFrame();
      } finally {
        codec.dispose();
      }
      final src = frame.image;

      final int w = src.width;
      final int h = src.height;
      const double inset = 0.10;
      final double padX = w * inset;
      final double padY = h * inset;
      final srcRect = ui.Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble());
      final dstRect = ui.Rect.fromLTWH(padX, padY, w - padX * 2, h - padY * 2);

      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      if (outlineColor != null) {
        final double strokePx = w * 0.018;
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
      if (colorFilter != null) {
        paint.colorFilter = colorFilter;
      }
      canvas.drawImageRect(src, srcRect, dstRect, paint);
      final picture = recorder.endRecording();
      final padded = await picture.toImage(w, h);
      src.dispose();
      picture.dispose();

      ChessgroundImages.instance.add(targetAsset, padded);
    } catch (_) {}
  }

  /// Converts an internal 0..63 board tile index (a8=0 .. h1=63)
  /// to a `dartchess` [dc.Square] (a1=0 .. h8=63).
  static dc.Square tileToSquare(int tile) {
    final file = tile % 8;
    final rank = 7 - (tile ~/ 8);
    return dc.Square.fromCoords(dc.File(file), dc.Rank(rank));
  }

  /// Converts a `dartchess` [dc.Square] (a1=0 .. h8=63)
  /// to an internal 0..63 board tile index (a8=0 .. h1=63).
  static int squareToTile(dc.Square square) {
    final rank = 7 - square.rank;
    return rank * 8 + square.file;
  }

  /// Builds the [GameData] snapshot consumed by [ChessboardController].
  static GameData buildGameData(BoardPresentation appModel) {
    final moves = appModel.displayedMoves;
    if (moves == null) {
      return const GameData(
        fen: dc.kInitialFEN,
        playerSide: PlayerSide.none,
        sideToMove: dc.Side.white,
        validMoves: {},
      );
    }

    final position = ChessNotationService.instance.replayMoves(moves);
    final sideToMove = appModel.turn == Player.player1
        ? dc.Side.white
        : dc.Side.black;

    final bool isInteractive =
        !appModel.gameOver &&
        !appModel.isAIsTurn &&
        appModel.historyViewIndex == null &&
        !appModel.promotionRequested;

    final PlayerSide playerSide;
    if (!isInteractive) {
      playerSide = PlayerSide.none;
    } else if (appModel.playingWithAI) {
      playerSide = appModel.playerSide == Player.player1
          ? PlayerSide.white
          : PlayerSide.black;
    } else {
      playerSide = sideToMove == dc.Side.white
          ? PlayerSide.white
          : PlayerSide.black;
    }

    final ValidMoves validMoves = isInteractive
        ? dc.makeLegalMoves(position)
        : const {};

    final Move? latest = appModel.latestMove;
    final dc.Move? lastMove = (latest != null && appModel.showHints)
        ? dc.NormalMove(
            from: tileToSquare(latest.from),
            to: tileToSquare(latest.to),
          )
        : null;

    return GameData(
      fen: position.fen,
      playerSide: playerSide,
      sideToMove: sideToMove,
      validMoves: validMoves,
      lastMove: lastMove,
      // Check highlight is rendered as a crisp flat square in ChessBoardWidget
      // using theme.checkHint instead of chessground's blurred radial glow.
      kingSquareInCheck: null,
    );
  }

  /// Translates a `chessground` [dc.NormalMove] into internal `(fromTile, toTile)`
  /// coordinates. Castling normalization (`e1g1` -> `60 -> 63`) is handled in
  /// [GameController.executeMove].
  static (int, int) chessgroundMoveToRawTiles(dc.NormalMove move) {
    return (squareToTile(move.from), squareToTile(move.to));
  }

  /// Maps [BoardPresentation.isBoardInverted] to `chessground` board [dc.Side] orientation.
  static dc.Side buildOrientation(bool isBoardInverted) {
    return isBoardInverted ? dc.Side.black : dc.Side.white;
  }

  /// Maps 2P piece-rotation preferences to [PieceOrientationBehavior].
  static PieceOrientationBehavior buildPieceOrientation(
    BoardPresentation appModel,
  ) {
    if (!appModel.enableRotation &&
        !appModel.playingWithAI &&
        appModel.historyViewIndex == null &&
        appModel.playerCount == 2) {
      if (appModel.flipOpponentPieces) {
        return PieceOrientationBehavior.opponentUpsideDown;
      }
      if (appModel.enablePieceRotation) {
        return PieceOrientationBehavior.sideToPlay;
      }
    }
    return PieceOrientationBehavior.facingUser;
  }

  /// Builds and caches a [PieceAssets] map from the app's existing PNG piece styles.
  static PieceAssets buildPieceAssets(
    String pieceStyleName, {
    String colorThemeName = 'Classic',
  }) {
    final formatted = formatPieceStyle(pieceStyleName);
    final cacheKey = '${formatted}_$colorThemeName';
    return _pieceAssetsCache.putIfAbsent(cacheKey, () {
      AssetImage img(String piece, dc.Side side) => _SideAssetImage(
        'assets/images/pieces/$formatted/$piece.webp',
        side,
        colorThemeName,
      );

      return {
        dc.PieceKind.whiteKing: img('king', dc.Side.white),
        dc.PieceKind.whiteQueen: img('queen', dc.Side.white),
        dc.PieceKind.whiteRook: img('rook', dc.Side.white),
        dc.PieceKind.whiteBishop: img('bishop', dc.Side.white),
        dc.PieceKind.whiteKnight: img('knight', dc.Side.white),
        dc.PieceKind.whitePawn: img('pawn', dc.Side.white),
        dc.PieceKind.blackKing: img('king', dc.Side.black),
        dc.PieceKind.blackQueen: img('queen', dc.Side.black),
        dc.PieceKind.blackRook: img('rook', dc.Side.black),
        dc.PieceKind.blackBishop: img('bishop', dc.Side.black),
        dc.PieceKind.blackKnight: img('knight', dc.Side.black),
        dc.PieceKind.blackPawn: img('pawn', dc.Side.black),
      };
    });
  }

  /// Converts an [AppTheme] into a [ChessboardColorScheme].
  static ChessboardColorScheme buildColorScheme(AppTheme theme) {
    final bg = SolidColorChessboardBackground(
      lightSquare: theme.lightTile,
      darkSquare: theme.darkTile,
    );
    return ChessboardColorScheme(
      lightSquare: theme.lightTile,
      darkSquare: theme.darkTile,
      background: bg,
      whiteCoordBackground: bg,
      blackCoordBackground: bg,
      lastMove: HighlightDetails(solidColor: theme.latestMove),
      selected: HighlightDetails(
        solidColor: theme.uiPrimaryColor.withValues(alpha: 0.45),
      ),
      validMoves: theme.moveHint,
      validPremoves: theme.moveHint.withValues(alpha: 0.4),
    );
  }
}

/// Distinct [AssetImage] cache key per side so both white and black pieces
/// can share the `*_white.png` file on disk while storing separate tinted
/// [ui.Image]s in [ChessgroundImages].
class _SideAssetImage extends AssetImage {
  final dc.Side side;
  final String colorThemeName;

  const _SideAssetImage(super.assetName, this.side, this.colorThemeName);

  @override
  bool operator ==(Object other) =>
      other is _SideAssetImage &&
      super == other &&
      side == other.side &&
      colorThemeName == other.colorThemeName;

  @override
  int get hashCode => Object.hash(super.hashCode, side, colorThemeName);
}
