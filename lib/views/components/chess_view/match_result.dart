import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../model/app_model.dart';
import '../shared/glass_panel.dart';
import 'game_info_and_controls/game_status.dart';

class MatchResult extends StatelessWidget {
  const MatchResult(this.model, {required this.review, super.key});
  final AppModel model;
  final VoidCallback review;

  @override
  Widget build(BuildContext context) {
    final theme = model.theme;
    final elapsed = model.matchTime.elapsed;
    final clock =
        '${elapsed.inMinutes}:${(elapsed.inSeconds % 60).toString().padLeft(2, '0')}';
    final moves = (model.boardMoveCount + 1) ~/ 2;
    return ColoredBox(
        color: DialogPanel.scrim,
        child: SafeArea(
            child: Center(
                child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 340),
              child: DialogPanel(
                padding: const EdgeInsets.all(22),
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Icon(
                          model.stalemate
                              ? Icons.balance_rounded
                              : model.userWon
                                  ? Icons.emoji_events_rounded
                                  : Icons.flag_rounded,
                          color: theme.lightTile,
                          size: 42),
                      const SizedBox(height: 12),
                      const Text('MATCH COMPLETE',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              letterSpacing: 2,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Colors.white70)),
                      const SizedBox(height: 12),
                      Center(
                          child: FittedBox(
                              fit: BoxFit.scaleDown, child: GameStatus())),
                      const SizedBox(height: 16),
                      Text(
                          '$moves ${moves == 1 ? "move" : "moves"}   ·   $clock this session',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 14)),
                      const SizedBox(height: 22),
                      CupertinoButton(
                          color: theme.lightTile,
                          onPressed: model.playAgain,
                          child: Text('Play again',
                              style: TextStyle(
                                  color: theme.onLightTileColor,
                                  fontWeight: FontWeight.bold))),
                      const SizedBox(height: 10),
                      CupertinoButton(
                          color: Colors.white12,
                          onPressed: review,
                          child: const Text('Review board',
                              style: TextStyle(color: Colors.white))),
                      CupertinoButton(
                          onPressed: () =>
                              model.handleGameExit(onNavigateBack: () {
                                if (context.mounted)
                                  Navigator.of(context).pop();
                              }),
                          child: const Text('Main menu',
                              style: TextStyle(color: Colors.white70))),
                    ]),
              )),
        ))));
  }
}
