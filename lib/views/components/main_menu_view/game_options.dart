import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../model/app_model.dart';
import '../../../model/app_themes.dart';
import '../../../model/player.dart';
import '../shared/glass_panel.dart';
import 'game_options/ai_difficulty_picker.dart';
import 'game_options/game_mode_picker.dart';
import 'game_options/side_picker.dart';
import 'game_options/time_limit_picker.dart';
import 'game_options/timer_increment_picker.dart';
import 'game_options/timer_mode_picker.dart';

class GameOptions extends StatelessWidget {
  final AppModel appModel;
  final ScrollController? scrollController;

  const GameOptions(this.appModel, {Key? key, this.scrollController})
    : super(key: key);

  void _scrollToBottomDelayed() {
    Future.delayed(const Duration(milliseconds: 150), () {
      if (scrollController != null && scrollController!.hasClients) {
        scrollController!.animateTo(
          scrollController!.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final safeAreaBottom = MediaQuery.paddingOf(context).bottom;

    return Selector<AppModel, (bool, int, bool, bool)>(
      selector: (_, m) => (
        m.hasSavedGame,
        m.playerCount,
        m.timeLimit > 0,
        m.timerIncrement > 0,
      ),
      child: const _MenuHeader(),
      builder: (context, data, header) {
        final (hasSavedGame, playerCount, hasTimeLimit, hasTimerIncrement) =
            data;
        final buttonsHeight = hasSavedGame ? (54 + 12 + 54) : 54;
        final bottomPaddingVal = safeAreaBottom > 0 ? safeAreaBottom : 20.0;
        final floatingContainerHeight = buttonsHeight + bottomPaddingVal + 24.0;

        const physics = BouncingScrollPhysics();
        final bottomListPadding = floatingContainerHeight + 20.0;

        return ListView(
          controller: scrollController,
          padding: EdgeInsets.only(top: 10, bottom: bottomListPadding),
          physics: physics,
          children: [
            header!,
            GlassPanel(
              child: GameModePicker(playerCount, appModel.setPlayerCount),
            ),
            const SizedBox(height: 16),
            if (playerCount == 1) ...[
              Selector<AppModel, (int, int?)>(
                selector: (_, m) => (m.aiDifficulty, m.customAiElo),
                builder: (_, diffData, __) => GlassPanel(
                  child: AIDifficultyPicker(
                    diffData.$1,
                    appModel.setAIDifficulty,
                    customAiElo: diffData.$2,
                    onCustomEloSelected: appModel.setCustomAIDifficulty,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Selector<AppModel, Player>(
                selector: (_, m) => m.selectedSide,
                builder: (_, side, __) =>
                    GlassPanel(child: SidePicker(side, appModel.setPlayerSide)),
              ),
              const SizedBox(height: 16),
            ],
            if (playerCount == 2) ...[
              Selector<AppModel, Player>(
                selector: (_, m) => m.selectedSideP1,
                builder: (_, sideP1, __) => GlassPanel(
                  child: SidePicker(
                    sideP1,
                    appModel.setPlayerSideP1,
                    label: 'PLAYER 1 SIDE',
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            Selector<AppModel, (int, AppTheme)>(
              selector: (_, m) => (m.timeLimit, m.theme),
              builder: (_, timeData, __) => GlassPanel(
                child: TimeLimitPicker(
                  selectedTime: timeData.$1,
                  setTime: (val) {
                    appModel.setTimeLimit(val);
                    if (val != null && val > 0) {
                      _scrollToBottomDelayed();
                    }
                  },
                ),
              ),
            ),
            if (hasTimeLimit) ...[
              const SizedBox(height: 16),
              Selector<AppModel, int>(
                selector: (_, m) => m.timerIncrement,
                builder: (_, increment, __) => GlassPanel(
                  child: TimerIncrementPicker(increment, (val) {
                    appModel.settings.setTimerIncrement(val);
                    if (val > 0) {
                      _scrollToBottomDelayed();
                    }
                  }),
                ),
              ),
              if (hasTimerIncrement) ...[
                const SizedBox(height: 16),
                Selector<AppModel, String>(
                  selector: (_, m) => m.timerMode,
                  builder: (_, mode, __) => GlassPanel(
                    child: TimerModePicker(
                      mode,
                      appModel.settings.setTimerMode,
                    ),
                  ),
                ),
              ],
            ],
            const SizedBox(height: 20),
          ],
        );
      },
    );
  }
}

class _MenuHeader extends StatelessWidget {
  const _MenuHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20.0),
      child: Column(
        children: [
          Image.asset(
            'assets/images/logo.png',
            width: 80,
            height: 80,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 12),
          const Text(
            'Chess',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              color: Color(0xFFE5E2E1),
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'The Intellectual Arena',
            style: TextStyle(
              fontSize: 14,
              fontStyle: FontStyle.italic,
              color: Color(0xFFE5E2E1),
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
