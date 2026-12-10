import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';

import '../../../../../logic/move_calculation/move_classes/move_meta.dart';
import '../../../../../model/app_model.dart';
import '../../../../../model/app_themes.dart';
import '../../../shared/app_toast.dart';
import '../../../shared/glass_panel.dart';

class MoveList extends StatefulWidget {
  final AppModel appModel;

  MoveList(this.appModel);

  @override
  _MoveListState createState() => _MoveListState();
}

class _MoveListState extends State<MoveList> {
  final ScrollController scrollController = ScrollController();
  Timer? _holdTimer;
  FToast? _activeToast;
  bool _isFirstScroll = true;
  // Track last-seen state to avoid registering _scrollToSelected after every
  // rebuild (timer ticks, AI thinking, etc.) — only fire when relevant state changes.
  int _lastMoveCount = -1;
  int? _lastHistoryIndex =
      -2; // sentinel distinct from null and any valid index

  AppModel get appModel => widget.appModel;

  @override
  void dispose() {
    _holdTimer?.cancel();
    _activeToast?.removeCustomToast();
    scrollController.dispose();
    super.dispose();
  }

  void _copyMovesToClipboard(BuildContext context) {
    String pgn = appModel.exportPgn();
    if (pgn.isEmpty) {
      pgn = appModel.formatMoveHistoryText();
    }
    if (pgn.isEmpty) return;
    Clipboard.setData(ClipboardData(text: pgn));
    appModel.haptic.medium();
    _activeToast = showAppToast(
      context,
      theme: appModel.theme,
      message: 'PGN copied to clipboard',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Selector<AppModel, (int, int?, bool, AppTheme)>(
      selector: (_, m) =>
          (m.moveMetaList.length, m.historyViewIndex, m.gameOver, m.theme),
      builder: (context, data, _) {
        final (moveCount, historyIndex, _, theme) = data;
        // Only schedule a scroll when the move list or selected history item
        // actually changes — not on every parent rebuild (timer ticks, AI, etc.).
        if (moveCount != _lastMoveCount || historyIndex != _lastHistoryIndex) {
          _lastMoveCount = moveCount;
          _lastHistoryIndex = historyIndex;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _scrollToSelected();
          });
        }

        final list = appModel.moveMetaList;
        final int totalMoves = list.length;
        final int turnCount = (totalMoves / 2).ceil();

        Widget buildTurnTile(int i) {
          final turnNum = i + 1;
          final whiteMove = list[i * 2];
          final blackMove = (i * 2 + 1 < totalMoves) ? list[i * 2 + 1] : null;

          final whiteMoveIndex = i * 2;
          final blackMoveIndex = i * 2 + 1;

          final isWhiteSelected =
              (appModel.historyViewIndex == whiteMoveIndex) ||
              (appModel.historyViewIndex == null &&
                  whiteMoveIndex == totalMoves - 1);
          final isBlackSelected =
              (blackMove != null) &&
              ((appModel.historyViewIndex == blackMoveIndex) ||
                  (appModel.historyViewIndex == null &&
                      blackMoveIndex == totalMoves - 1));

          final isBlockActive = isWhiteSelected || isBlackSelected;
          final double inactiveAlpha = isBlockActive ? 1.0 : 0.5;

          return GestureDetector(
            onTap: () {
              appModel.haptic.light();
              appModel.selectHistoryTurn(i);
            },
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Color.fromRGBO(42, 42, 42, 0.4 * inactiveAlpha),
                borderRadius: BorderRadius.circular(12),
                border: Border(
                  left: BorderSide(
                    color: isBlockActive
                        ? theme.uiAccentColor
                        : CupertinoColors.transparent,
                    width: 4,
                  ),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$turnNum.',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color:
                          (isBlockActive
                                  ? theme.uiAccentColor
                                  : const Color(0xFF8D928C))
                              .withValues(alpha: inactiveAlpha),
                      fontFamily: 'monospace',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    appModel.formatMove(whiteMove),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isWhiteSelected
                          ? FontWeight.bold
                          : FontWeight.w500,
                      color:
                          (isWhiteSelected
                                  ? theme.uiAccentColor
                                  : const Color(0xFFE5E2E1))
                              .withValues(alpha: inactiveAlpha),
                      fontFamily: 'monospace',
                      decoration: isWhiteSelected
                          ? TextDecoration.underline
                          : TextDecoration.none,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    blackMove != null ? appModel.formatMove(blackMove) : '___',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isBlackSelected
                          ? FontWeight.bold
                          : FontWeight.w500,
                      color:
                          (blackMove != null
                                  ? (isBlackSelected
                                        ? theme.uiAccentColor
                                        : const Color(0xFFC3C8C2))
                                  : const Color(0xFF8D928C))
                              .withValues(alpha: inactiveAlpha),
                      fontStyle: blackMove != null
                          ? FontStyle.normal
                          : FontStyle.italic,
                      fontFamily: 'monospace',
                      decoration: isBlackSelected
                          ? TextDecoration.underline
                          : TextDecoration.none,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return GestureDetector(
          onTapDown: (_) {
            _holdTimer?.cancel();
            _holdTimer = Timer(const Duration(seconds: 2), () {
              _copyMovesToClipboard(context);
            });
          },
          onTapUp: (_) {
            _holdTimer?.cancel();
          },
          onTapCancel: () {
            _holdTimer?.cancel();
          },
          child: GlassPanel(
            padding: EdgeInsets.zero,
            borderRadius: 14,
            child: Container(
              height: 56,
              alignment: Alignment.centerLeft,
              child: turnCount == 0
                  ? Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'Waiting for first move',
                        style: TextStyle(
                          fontSize: 14,
                          color: theme.uiPrimaryColor.withValues(alpha: 0.72),
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    )
                  : RepaintBoundary(
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        controller: scrollController,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        physics: const BouncingScrollPhysics(),
                        itemCount: turnCount,
                        itemBuilder: (context, index) => buildTurnTile(index),
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }

  double _getTurnWidth(int turnIndex, List<MoveMeta> list) {
    final turnNum = turnIndex + 1;
    final whiteMove = list[turnIndex * 2];
    final blackMove = (turnIndex * 2 + 1 < list.length)
        ? list[turnIndex * 2 + 1]
        : null;

    final String turnStr = '$turnNum.';
    final String whiteStr = appModel.formatMove(whiteMove);
    final String blackStr = blackMove != null
        ? appModel.formatMove(blackMove)
        : '___';

    // Monospace character width is approximately 0.6 * fontSize (14) = 8.4 pixels.
    final double textWidth =
        (turnStr.length + whiteStr.length + blackStr.length) * 8.4;

    // Horizontal padding (14 * 2 = 28) + two SizedBoxes (12 * 2 = 24) + border width (4)
    return textWidth + 28.0 + 24.0 + 4.0;
  }

  void _scrollToSelected() {
    if (scrollController.hasClients && appModel.moveMetaList.isNotEmpty) {
      double targetOffset;
      if (appModel.historyViewIndex == null) {
        targetOffset = scrollController.position.maxScrollExtent;
      } else {
        final int selectedTurnIndex = appModel.historyViewIndex! < 0
            ? 0
            : (appModel.historyViewIndex! / 2).floor();

        final List<MoveMeta> list = appModel.moveMetaList;

        double offsetBefore = 0.0;
        for (int i = 0; i < selectedTurnIndex; i++) {
          offsetBefore += _getTurnWidth(i, list) + 12.0; // item width + margin
        }

        final double currentItemWidth = _getTurnWidth(selectedTurnIndex, list);
        final double viewportWidth =
            scrollController.position.viewportDimension;

        targetOffset =
            (offsetBefore + currentItemWidth / 2) - (viewportWidth / 2);
      }

      final double clampedOffset = targetOffset.clamp(
        0.0,
        scrollController.position.maxScrollExtent,
      );

      if (_isFirstScroll) {
        scrollController.jumpTo(clampedOffset);
        _isFirstScroll = false;
      } else {
        scrollController.animateTo(
          clampedOffset,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    }
  }
}
