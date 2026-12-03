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

  @override
  Widget build(BuildContext context) {
    final safeAreaBottom = MediaQuery.of(context).padding.bottom;

    return Selector<
        AppModel,
        (
          bool,
          int,
          int,
          int?,
          Player,
          Player,
          int,
          int,
          String,
          AppTheme,
        )>(
      selector: (_, m) => (
        m.hasSavedGame,
        m.playerCount,
        m.aiDifficulty,
        m.customAiElo,
        m.selectedSide,
        m.selectedSideP1,
        m.timeLimit,
        m.timerIncrement,
        m.timerMode,
        m.theme,
      ),
      child: const _MenuHeader(),
      builder: (context, data, header) {
        final hasSavedGame = data.$1;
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
              child: GameModePicker(
                appModel.playerCount,
                appModel.setPlayerCount,
              ),
            ),
            const SizedBox(height: 16),
            if (appModel.playerCount == 1) ...[
              GlassPanel(
                child: AIDifficultyPicker(
                  appModel.aiDifficulty,
                  appModel.setAIDifficulty,
                  customAiElo: appModel.customAiElo,
                  onCustomEloSelected: appModel.setCustomAIDifficulty,
                ),
              ),
              const SizedBox(height: 16),
              GlassPanel(
                child: SidePicker(
                  appModel.selectedSide,
                  appModel.setPlayerSide,
                ),
              ),
              const SizedBox(height: 16),
            ],
            if (appModel.playerCount == 2) ...[
              GlassPanel(
                child: SidePicker(
                  appModel.selectedSideP1,
                  appModel.setPlayerSideP1,
                  label: 'PLAYER 1 SIDE',
                ),
              ),
              const SizedBox(height: 16),
            ],
            GlassPanel(
              child: TimeLimitPicker(
                selectedTime: appModel.timeLimit,
                setTime: (val) {
                  appModel.setTimeLimit(val);
                  if (val != null && val > 0) {
                    Future.delayed(const Duration(milliseconds: 150), () {
                      if (scrollController != null &&
                          scrollController!.hasClients) {
                        scrollController!.animateTo(
                          scrollController!.position.maxScrollExtent,
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOut,
                        );
                      }
                    });
                  }
                },
              ),
            ),
            if (appModel.timeLimit > 0) ...[
              const SizedBox(height: 16),
              GlassPanel(
                child: TimerIncrementPicker(appModel.timerIncrement, (val) {
                  appModel.setTimerIncrement(val);
                  if (val > 0) {
                    Future.delayed(const Duration(milliseconds: 150), () {
                      if (scrollController != null &&
                          scrollController!.hasClients) {
                        scrollController!.animateTo(
                          scrollController!.position.maxScrollExtent,
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOut,
                        );
                      }
                    });
                  }
                }),
              ),
              if (appModel.timerIncrement > 0) ...[
                const SizedBox(height: 16),
                GlassPanel(
                  child: TimerModePicker(
                    appModel.timerMode,
                    appModel.setTimerMode,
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
