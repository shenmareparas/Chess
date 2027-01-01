import 'dart:async';

import '../logic/game_controller.dart';
import '../model/player.dart';

/// Controls the displayed ply and playback. The visual selection may be one
/// ply ahead of the board while a turn's opening frame is on screen.
class MatchHistoryViewModel {
  MatchHistoryViewModel(this._controller, this._onPositionChanged);

  final GameController? Function() _controller;
  final void Function(bool snap) _onPositionChanged;
  int? _index;
  int? get index => _index;
  Timer? _animation;

  void cancelPlayback() {
    _animation?.cancel();
    _animation = null;
  }

  void reset() {
    cancelPlayback();
    _index = null;
  }

  void seek(
    int? ply, {
    int? visualIndex,
    bool snap = true,
    bool playAudio = false,
    bool highlight = true,
  }) {
    cancelPlayback();
    final controller = _controller();
    if (controller == null || controller.appModel.isExiting) return;
    final match = controller.appModel;
    final moves = match.moveMetaList;
    final live = ply == null || ply == moves.length - 1;
    if (!live) controller.cancelAIMove();
    controller.warningTile = null;
    controller.reviewThrough(live ? null : ply);
    _index = live ? null : visualIndex ?? ply;

    final displayed = live ? moves.length - 1 : ply;
    final meta = displayed >= 0 && displayed < moves.length
        ? moves[displayed]
        : null;
    controller.latestMove = highlight ? meta?.move : null;
    final mover = meta?.player;
    final next = live
        ? match.turn
        : mover == null
        ? null
        : oppositePlayer(mover);
    final board = controller.board;
    controller.checkHintTile = next != null && board.kingInCheck(next)
        ? board.kingForPlayer(next)?.tile
        : null;

    if (live && !match.gameOver) {
      match.timerService.resume();
      if (match.isAIsTurn) controller.triggerAIMove();
    }
    if (playAudio) match.audio.playMoveSound(meta: meta);
    _onPositionChanged(snap);
  }

  void selectTurn(int turn) {
    final controller = _controller();
    if (controller == null || controller.appModel.isExiting) return;
    final length = controller.appModel.moveMetaList.length;
    final white = turn * 2;
    if (white < 0 || white >= length) return;
    seek(white - 1, visualIndex: white, highlight: false);
    _animation = Timer(const Duration(milliseconds: 250), () {
      if (controller != _controller() || controller.appModel.isExiting) return;
      seek(white, snap: false, playAudio: true);
      if (white + 1 < length) {
        _animation = Timer(const Duration(milliseconds: 600), () {
          if (controller == _controller())
            seek(white + 1, snap: false, playAudio: true);
        });
      }
    });
  }

  void previousTurn() {
    final current = _index;
    if (current == null || current <= 0) return;
    _controller()?.appModel.haptic.light();
    selectTurn(current == 1 ? 0 : current ~/ 2 - 1);
  }

  void nextTurn() {
    final current = _index;
    final controller = _controller();
    if (current == null || controller == null) return;
    controller.appModel.haptic.light();
    final next = current < 0 ? 0 : current ~/ 2 + 1;
    if (next * 2 < controller.appModel.moveMetaList.length) {
      selectTurn(next);
    } else {
      seek(null);
    }
  }
}
