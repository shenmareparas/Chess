import 'dart:async';
import 'dart:math' as math;

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart' as dc;
import 'package:material_ui/material_ui.dart';

import '../../../logic/chessground_adapter.dart';
import '../../../model/app_model.dart';
import '../../../model/app_themes.dart';
import '../../../model/piece_color_themes.dart';

class ChessBoardWidget extends StatefulWidget {
  final AppModel appModel;
  final Widget? topWidget;
  final Widget? bottomWidget;
  final Widget? leftWidget;
  final Widget? rightWidget;

  const ChessBoardWidget(
    this.appModel, {
    super.key,
    this.topWidget,
    this.bottomWidget,
    this.leftWidget,
    this.rightWidget,
  });

  @override
  State<ChessBoardWidget> createState() => _ChessBoardWidgetState();
}

class _ChessBoardWidgetState extends State<ChessBoardWidget>
    with SingleTickerProviderStateMixin {
  late final ChessboardController _controller;
  late final AnimationController _rotationController;
  late final Animation<double> _rotationTurns;
  late bool _lastInverted;
  Object? _lastSuggestion;
  String? _loadedPieceStyle;
  String? _loadedPieceColorTheme;
  (Object?, int, int, Object?, Object, int?, bool, bool, bool, Object)?
  _lastBoardSignature;
  (
    Object,
    String,
    String,
    bool,
    bool,
    bool,
    int?,
    int?,
    bool,
    bool,
    bool,
    bool,
  )?
  _lastVisualSignature;
  (Object, String, String, bool, bool, Object)? _lastSettingsKey;
  ChessboardSettings? _cachedSettings;

  @override
  void initState() {
    super.initState();
    _lastInverted = widget.appModel.isBoardInverted;
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
      value: 1.0,
    );
    _rotationTurns = Tween<double>(begin: 0.5, end: 0.0).animate(
      CurvedAnimation(parent: _rotationController, curve: Curves.easeInOut),
    );
    _lastBoardSignature = _boardSignature(widget.appModel);
    _lastVisualSignature = _visualSignature(widget.appModel);
    _controller = ChessboardController(
      game: ChessgroundAdapter.buildGameData(widget.appModel),
    );
    widget.appModel.addListener(_onAppModelChanged);
    _ensurePieceStyleLoaded(
      widget.appModel.pieceStyle,
      widget.appModel.pieceColorTheme,
    );
  }

  (Object?, int, int, Object?, Object, int?, bool, bool, bool, Object)
  _boardSignature(AppModel appModel) {
    return (
      appModel.gameSessionKey,
      appModel.boardMoveCount,
      appModel.moveMetaList.length,
      appModel.latestMove,
      appModel.turn,
      appModel.historyViewIndex,
      appModel.gameOver,
      appModel.promotionRequested,
      appModel.showHints,
      appModel.playerSide,
    );
  }

  (Object, String, String, bool, bool, bool, int?, int?, bool, bool, bool, bool)
  _visualSignature(AppModel appModel) {
    return (
      appModel.theme,
      appModel.pieceStyle,
      appModel.pieceColorThemeName,
      appModel.showNotation,
      appModel.isBoardInverted,
      appModel.isPieceRotated,
      appModel.warningTile,
      appModel.checkHintTile,
      appModel.playingWithAI,
      appModel.enablePieceRotation,
      appModel.flipOpponentPieces,
      appModel.enableRotation,
    );
  }

  void _ensurePieceStyleLoaded(String pieceStyle, PieceColorTheme colorTheme) {
    if (_loadedPieceStyle == pieceStyle &&
        _loadedPieceColorTheme == colorTheme.name) {
      return;
    }
    _loadedPieceStyle = pieceStyle;
    _loadedPieceColorTheme = colorTheme.name;
    ChessgroundAdapter.preloadPieceStyle(
      pieceStyle,
      colorTheme: colorTheme,
    ).then((_) {
      if (mounted) setState(() {});
    });
  }

  void _checkBoardRotation() {
    final currentInverted = widget.appModel.isBoardInverted;
    if (currentInverted != _lastInverted) {
      _lastInverted = currentInverted;
      if (widget.appModel.animateBoardRotation &&
          widget.appModel.enableRotationAnimation) {
        _rotationController.forward(from: 0.0);
      } else {
        _rotationController.value = 1.0;
      }
    }
  }

  @override
  void didUpdateWidget(ChessBoardWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.appModel != widget.appModel) {
      oldWidget.appModel.removeListener(_onAppModelChanged);
      widget.appModel.addListener(_onAppModelChanged);
    }
    _checkBoardRotation();
    final signature = _boardSignature(widget.appModel);
    if (oldWidget.appModel != widget.appModel ||
        signature != _lastBoardSignature) {
      _lastBoardSignature = signature;
      _syncController(animate: false);
    }
  }

  @override
  void dispose() {
    widget.appModel.removeListener(_onAppModelChanged);
    _rotationController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onAppModelChanged() {
    if (!mounted) return;
    _ensurePieceStyleLoaded(
      widget.appModel.pieceStyle,
      widget.appModel.pieceColorTheme,
    );
    final bool shouldAnimate = !widget.appModel.consumeSnapNextBoardUpdate();
    _checkBoardRotation();
    final sig = _boardSignature(widget.appModel);
    final visualSig = _visualSignature(widget.appModel);
    bool needsRebuild = _lastSuggestion != widget.appModel.suggestedMove;
    _lastSuggestion = widget.appModel.suggestedMove;
    if (sig != _lastBoardSignature) {
      _lastBoardSignature = sig;
      _syncController(animate: shouldAnimate);
      needsRebuild = true;
    }
    if (visualSig != _lastVisualSignature) {
      _lastVisualSignature = visualSig;
      needsRebuild = true;
    }
    if (needsRebuild) {
      setState(() {});
    }
  }

  void _syncController({required bool animate}) {
    final newGame = ChessgroundAdapter.buildGameData(widget.appModel);
    final oldGame = _controller.game;
    if (newGame.fen != oldGame.fen ||
        newGame.playerSide != oldGame.playerSide ||
        newGame.sideToMove != oldGame.sideToMove ||
        newGame.lastMove != oldGame.lastMove ||
        newGame.kingSquareInCheck != oldGame.kingSquareInCheck ||
        newGame.validMoves.length != oldGame.validMoves.length) {
      _controller.updatePosition(
        newGame,
        animate: animate,
        resetPremove:
            widget.appModel.historyViewIndex != null ||
            widget.appModel.gameOver,
      );
    }
  }

  void _handleMove(dc.Move move, {bool? viaDragAndDrop}) {
    if (move is! dc.NormalMove) return;

    final (fromTile, toTile) = ChessgroundAdapter.chessgroundMoveToRawTiles(
      move,
    );

    // autoQueenPromotion is enabled on ChessboardSettings solely to suppress
    // chessground's inline PromotionSelector; AppModel passes promotionType: null
    // to trigger the GlassPanel PromotionDialog.
    widget.appModel.executeBoardMove(fromTile, toTile);
  }

  void _handleTouchedSquare(dc.Square square) {
    final tile = ChessgroundAdapter.squareToTile(square);
    widget.appModel.onBoardSquareTouched(tile);
  }

  @override
  Widget build(BuildContext context) {
    final appModel = widget.appModel;
    final warningTile = appModel.warningTile;
    final checkHintTile = appModel.showHints ? appModel.checkHintTile : null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final double verticalReserve =
            (widget.topWidget != null ? 42.0 : 0.0) +
            (widget.bottomWidget != null ? 42.0 : 0.0);
        final double horizontalReserve =
            (widget.leftWidget != null ? 44.0 : 0.0) +
            (widget.rightWidget != null ? 44.0 : 0.0);
        final double maxSide = math.min(
          constraints.maxWidth - horizontalReserve,
          constraints.maxHeight - verticalReserve,
        );
        final double targetBoardSize = maxSide.clamp(0.0, double.infinity);

        return TweenAnimationBuilder<double>(
          tween: Tween<double>(end: targetBoardSize),
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          builder: (context, boardSize, _) {
            final pieceOrientation = ChessgroundAdapter.buildPieceOrientation(
              appModel,
            );
            final settingsKey = (
              appModel.theme,
              appModel.pieceStyle,
              appModel.pieceColorThemeName,
              appModel.showHints,
              appModel.playingWithAI,
              pieceOrientation,
            );
            if (_cachedSettings == null || _lastSettingsKey != settingsKey) {
              _lastSettingsKey = settingsKey;
              _cachedSettings = ChessboardSettings(
                pieceAssets: ChessgroundAdapter.buildPieceAssets(
                  appModel.pieceStyle,
                  colorThemeName: appModel.pieceColorThemeName,
                ),
                colorScheme: ChessgroundAdapter.buildColorScheme(
                  appModel.theme,
                ),
                enableCoordinates: false,
                animationDuration: const Duration(milliseconds: 200),
                showLastMove: appModel.showHints,
                showValidMoves: appModel.showHints,
                pieceOrientationBehavior: pieceOrientation,
                pieceShiftMethod: PieceShiftMethod.either,
                autoQueenPromotion: true,
                enablePremoves: appModel.playingWithAI,
                dragFeedbackOffset: const Offset(0.0, -1.0),
              );
            }
            final settings = _cachedSettings!;

            final Widget board = RepaintBoundary(
              child: SizedBox(
                width: boardSize,
                height: boardSize,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: RotationTransition(
                        turns: _rotationTurns,
                        child: Stack(
                          children: [
                            Chessboard(
                              size: boardSize,
                              orientation: ChessgroundAdapter.buildOrientation(
                                appModel.isBoardInverted,
                              ),
                              controller: _controller,
                              settings: settings,
                              onMove: appModel.historyViewIndex == null
                                  ? _handleMove
                                  : null,
                              onTouchedSquare: _handleTouchedSquare,
                            ),
                            if (checkHintTile != null)
                              _buildCheckOverlay(
                                checkHintTile,
                                boardSize,
                                appModel.isBoardInverted,
                                appModel.theme.checkHint,
                              ),
                            if (appModel.suggestedMove case final move?
                                when appModel.canSuggest)
                              Positioned.fill(
                                child: IgnorePointer(
                                  child: CustomPaint(
                                    key: const ValueKey('suggestion-arrow'),
                                    painter: _SuggestionArrow(
                                      appModel.theme,
                                      move.from,
                                      move.to,
                                      appModel.isBoardInverted,
                                    ),
                                  ),
                                ),
                              ),
                            if (warningTile != null)
                              _buildWarningOverlay(
                                warningTile,
                                boardSize,
                                appModel.isBoardInverted,
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (appModel.showNotation)
                      Positioned.fill(
                        child: _NotationOverlay(
                          lightTileColor: appModel.theme.onDarkTileColor,
                          darkTileColor: appModel.theme.onLightTileColor,
                          isRotated: appModel.isBoardInverted,
                          size: boardSize,
                        ),
                      ),
                  ],
                ),
              ),
            );

            final Widget boardLayout = Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedSize(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOut,
                  child: widget.topWidget != null
                      ? SizedBox(width: boardSize, child: widget.topWidget)
                      : const SizedBox.shrink(),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    AnimatedSize(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOut,
                      child: widget.leftWidget != null
                          ? Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: widget.leftWidget,
                            )
                          : const SizedBox.shrink(),
                    ),
                    board,
                    AnimatedSize(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOut,
                      child: widget.rightWidget != null
                          ? Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: widget.rightWidget,
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOut,
                  child: widget.bottomWidget != null
                      ? SizedBox(width: boardSize, child: widget.bottomWidget)
                      : const SizedBox.shrink(),
                ),
              ],
            );

            return Center(
              child: FittedBox(fit: BoxFit.scaleDown, child: boardLayout),
            );
          },
        );
      },
    );
  }

  Widget _buildTileOverlay(
    int tile,
    double boardSize,
    bool isInverted,
    Widget child,
  ) {
    final tileSize = boardSize / 8;
    final rawCol = tile % 8;
    final rawRow = tile ~/ 8;
    final col = isInverted ? 7 - rawCol : rawCol;
    final row = isInverted ? 7 - rawRow : rawRow;
    return Positioned(
      left: col * tileSize,
      top: row * tileSize,
      width: tileSize,
      height: tileSize,
      child: IgnorePointer(child: child),
    );
  }

  Widget _buildCheckOverlay(
    int tile,
    double boardSize,
    bool isInverted,
    Color checkColor,
  ) {
    return _buildTileOverlay(
      tile,
      boardSize,
      isInverted,
      Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            colors: [
              Colors.transparent,
              checkColor.withValues(alpha: 0.15),
              checkColor.withValues(alpha: 0.55),
            ],
            stops: const [0.35, 0.7, 1.0],
          ),
          border: Border.all(
            color: checkColor.withValues(alpha: 0.9),
            width: 2.5,
          ),
        ),
      ),
    );
  }

  Widget _buildWarningOverlay(int tile, double boardSize, bool isInverted) {
    const warningColor = Color(0xFFFF453A);
    return _buildTileOverlay(
      tile,
      boardSize,
      isInverted,
      Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            colors: [
              Colors.transparent,
              warningColor.withValues(alpha: 0.12),
              warningColor.withValues(alpha: 0.4),
            ],
            stops: const [0.4, 0.75, 1.0],
          ),
          border: Border.all(
            color: warningColor.withValues(alpha: 0.85),
            width: 2.5,
          ),
        ),
      ),
    );
  }
}

class _NotationOverlay extends StatefulWidget {
  final Color lightTileColor;
  final Color darkTileColor;
  final bool isRotated;
  final double size;

  const _NotationOverlay({
    required this.lightTileColor,
    required this.darkTileColor,
    required this.isRotated,
    required this.size,
  });

  @override
  _NotationOverlayState createState() => _NotationOverlayState();
}

class _NotationOverlayState extends State<_NotationOverlay> {
  late bool _visibleRotated;
  double _opacity = 1.0;
  Timer? _fadeTimer;
  Color? _cachedLightShadowColor;
  Color? _cachedDarkShadowColor;
  late List<Shadow> _cachedLightShadows;
  late List<Shadow> _cachedDarkShadows;

  @override
  void initState() {
    super.initState();
    _visibleRotated = widget.isRotated;
    _refreshShadowCache();
  }

  void _refreshShadowCache() {
    if (_cachedLightShadowColor != widget.lightTileColor) {
      _cachedLightShadowColor = widget.lightTileColor;
      _cachedLightShadows = _outlineShadows(widget.lightTileColor);
    }
    if (_cachedDarkShadowColor != widget.darkTileColor) {
      _cachedDarkShadowColor = widget.darkTileColor;
      _cachedDarkShadows = _outlineShadows(widget.darkTileColor);
    }
  }

  @override
  void dispose() {
    _fadeTimer?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(_NotationOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    _refreshShadowCache();
    if (oldWidget.isRotated != widget.isRotated) {
      // Cancel any in-flight fade timer before starting a new one.
      // Without this, rapid board rotations within the 600 ms window
      // would stack multiple timers that all attempt setState.
      _fadeTimer?.cancel();
      setState(() {
        _opacity = 0.0;
      });
      _fadeTimer = Timer(const Duration(milliseconds: 600), () {
        if (mounted) {
          setState(() {
            _visibleRotated = widget.isRotated;
            _opacity = 1.0;
          });
        }
        _fadeTimer = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final lightShadows = _cachedLightShadows;
    final darkShadows = _cachedDarkShadows;
    return IgnorePointer(
      child: AnimatedOpacity(
        duration: Duration(milliseconds: _opacity == 0.0 ? 100 : 300),
        opacity: _opacity,
        child: Stack(
          children: [
            // Files (Letters)
            for (int i = 0; i < 8; i++)
              _buildFileLetter(i, lightShadows, darkShadows),
            // Ranks (Numbers)
            for (int i = 0; i < 8; i++)
              _buildRankNumber(i, lightShadows, darkShadows),
          ],
        ),
      ),
    );
  }

  List<Shadow> _outlineShadows(Color shadowColor) {
    return [
      Shadow(color: shadowColor, offset: const Offset(1, 1), blurRadius: 1.0),
      Shadow(color: shadowColor, offset: const Offset(-1, 1), blurRadius: 1.0),
      Shadow(color: shadowColor, offset: const Offset(1, -1), blurRadius: 1.0),
      Shadow(color: shadowColor, offset: const Offset(-1, -1), blurRadius: 1.0),
    ];
  }

  Widget _buildFileLetter(
    int i,
    List<Shadow> lightShadows,
    List<Shadow> darkShadows,
  ) {
    final sitsOnDarkTile = i % 2 == 0;
    final textColor = sitsOnDarkTile
        ? widget.lightTileColor
        : widget.darkTileColor;
    final textShadows = sitsOnDarkTile ? darkShadows : lightShadows;

    return Positioned(
      left: (i * widget.size / 8),
      bottom: 2,
      width: widget.size / 8 - 2,
      child: Text(
        String.fromCharCode(
          (_visibleRotated ? 'h' : 'a').codeUnitAt(0) +
              (_visibleRotated ? -i : i),
        ),
        style: TextStyle(
          color: textColor,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          shadows: textShadows,
        ),
        textAlign: TextAlign.right,
      ),
    );
  }

  Widget _buildRankNumber(
    int i,
    List<Shadow> lightShadows,
    List<Shadow> darkShadows,
  ) {
    final sitsOnLightTile = i % 2 == 0;
    final textColor = sitsOnLightTile
        ? widget.darkTileColor
        : widget.lightTileColor;
    final textShadows = sitsOnLightTile ? lightShadows : darkShadows;

    return Positioned(
      top: (i * widget.size / 8) + 2,
      left: 4,
      height: widget.size / 8,
      child: Text(
        (_visibleRotated ? i + 1 : 8 - i).toString(),
        style: TextStyle(
          color: textColor,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          shadows: textShadows,
        ),
      ),
    );
  }
}

class _SuggestionArrow extends CustomPainter {
  const _SuggestionArrow(this.theme, this.from, this.to, this.inverted);
  final AppTheme theme;
  final int from, to;
  final bool inverted;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / 8;
    Offset center(int tile) {
      final index = inverted ? 63 - tile : tile;
      return Offset((index % 8 + 0.5) * unit, (index ~/ 8 + 0.5) * unit);
    }

    final source = center(from), target = center(to);
    final delta = target - source;
    if (delta.distance == 0) return;
    final along = delta / delta.distance;
    final across = Offset(-along.dy, along.dx);
    // Leave the piece clear and keep the arrowhead inside the target square.
    final start = source + along * unit * 0.48;
    final tip = target - along * unit * 0.06;
    final base = tip - along * unit * 0.19;
    final wing = across * unit * 0.19;
    final arrow = Path()
      ..moveTo(start.dx, start.dy)
      ..lineTo(tip.dx, tip.dy)
      ..moveTo(base.dx + wing.dx, base.dy + wing.dy)
      ..lineTo(tip.dx, tip.dy)
      ..lineTo(base.dx - wing.dx, base.dy - wing.dy);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      arrow,
      paint
        ..color = theme.suggestionOutlineColor
        ..strokeWidth = unit * 0.135,
    );
    canvas.drawPath(
      arrow,
      paint
        ..color = theme.suggestionColor
        ..strokeWidth = unit * 0.09,
    );
  }

  @override
  bool shouldRepaint(_SuggestionArrow old) =>
      old.theme != theme ||
      old.from != from ||
      old.to != to ||
      old.inverted != inverted;
}
