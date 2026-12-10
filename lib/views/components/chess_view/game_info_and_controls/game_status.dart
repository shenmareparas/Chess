import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:provider/provider.dart';

import '../../../../model/app_model.dart';
import '../../../../model/app_themes.dart';
import '../../../../model/game_state.dart';
import '../../../../model/player.dart';

/// State tuple for GameStatus — only rebuilds when these fields change.
typedef _StatusState = ({
  bool gameOver,
  bool userWon,
  int playerCount,
  bool isAIsTurn,
  Player turn,
  bool stalemate,
  FideDrawReason? drawReason,
  int? historyViewIndex,
  AppTheme theme,
});

class StatusTheme {
  final Color bgColor;
  final Color borderColor;
  final Color textColor;
  final Color dotColor;
  final bool showProgress;

  const StatusTheme({
    required this.bgColor,
    required this.borderColor,
    required this.textColor,
    required this.dotColor,
    this.showProgress = false,
  });
}

class GameStatus extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Selector<AppModel, _StatusState>(
      selector: (_, m) => (
        gameOver: m.gameOver,
        userWon: m.userWon,
        playerCount: m.playerCount,
        isAIsTurn: m.isAIsTurn,
        turn: m.turn,
        stalemate: m.stalemate,
        drawReason: m.drawReason,
        historyViewIndex: m.historyViewIndex,
        theme: m.theme,
      ),
      builder: (context, state, child) {
        final appModel = Provider.of<AppModel>(context, listen: false);
        final theme = state.theme;

        final isHistoryMode = state.historyViewIndex != null;
        if (isHistoryMode) {
          return Center(
            child: CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () {
                appModel.haptic.light();
                appModel.setHistoryViewIndex(null);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: theme.uiAccentColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: theme.uiAccentColor.withValues(alpha: 0.5),
                    width: 1.0,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: theme.uiAccentColor.withValues(alpha: 0.08),
                      blurRadius: 12,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      CupertinoIcons.play_arrow_solid,
                      color: theme.uiAccentColor,
                      size: 12,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'RESUME',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: theme.uiAccentColor,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final statusTheme = _getStatusTheme(state, theme);
        final statusText = _getStatus(state).toUpperCase();

        return Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: statusTheme.bgColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: statusTheme.borderColor, width: 1.0),
              boxShadow: [
                BoxShadow(
                  color: statusTheme.dotColor.withValues(alpha: 0.08),
                  blurRadius: 12,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                RepaintBoundary(child: _PulseDot(color: statusTheme.dotColor)),
                const SizedBox(width: 6),
                Text(
                  statusText,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: statusTheme.textColor,
                    letterSpacing: 1.2,
                  ),
                ),
                if (statusTheme.showProgress) ...[
                  const SizedBox(width: 6),
                  CupertinoActivityIndicator(
                    radius: 7,
                    color: statusTheme.textColor,
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  StatusTheme _getStatusTheme(_StatusState s, AppTheme theme) {
    if (!s.gameOver) {
      return StatusTheme(
        bgColor: const Color(0x28201F1F),
        borderColor: const Color(0x14F5F5F0),
        textColor: theme.uiPrimaryColor,
        dotColor: theme.uiPrimaryColor,
        showProgress: s.playerCount == 1 && s.isAIsTurn,
      );
    }
    if (s.stalemate) {
      return const StatusTheme(
        bgColor: Color(0x1F9E9E9E),
        borderColor: Color(0x3D9E9E9E),
        textColor: Color(0xFFB0BEC5),
        dotColor: Color(0xFFB0BEC5),
      );
    }
    if (s.playerCount == 1 && !s.userWon) {
      return const StatusTheme(
        bgColor: Color(0x1FF44336),
        borderColor: Color(0x3DF44336),
        textColor: Color(0xFFE57373),
        dotColor: Color(0xFFE57373),
      );
    }
    return const StatusTheme(
      bgColor: Color(0x1F4CAF50),
      borderColor: Color(0x3D4CAF50),
      textColor: Color(0xFF81C784),
      dotColor: Color(0xFF81C784),
    );
  }

  String _getStatus(_StatusState s) {
    if (!s.gameOver) {
      if (s.playerCount == 1) {
        return s.isAIsTurn ? 'AI is thinking' : 'Your turn';
      }
      return s.turn == Player.player1 ? 'White\'s turn' : 'Black\'s turn';
    }
    if (s.stalemate) {
      if (s.drawReason != null) {
        switch (s.drawReason!) {
          case FideDrawReason.stalemate:
            return 'Stalemate';
          case FideDrawReason.threefoldRepetition:
            return 'Draw (Repetition)';
          case FideDrawReason.fiftyMoveRule:
            return 'Draw (50-Move Rule)';
          case FideDrawReason.insufficientMaterial:
            return 'Draw (Material)';
        }
      }
      return 'Stalemate';
    }
    if (s.playerCount == 1) {
      return s.userWon ? 'You Win!' : 'You Lose :(';
    }
    return s.turn == Player.player1 ? 'Black wins!' : 'White wins!';
  }
}

class _PulseDot extends StatefulWidget {
  final Color color;

  const _PulseDot({required this.color});

  @override
  _PulseDotState createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.3, end: 1.0).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _animation,
      child: Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: widget.color,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: widget.color.withValues(alpha: 0.5),
              blurRadius: 6,
              spreadRadius: 2,
            ),
          ],
        ),
      ),
    );
  }
}
