import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../logic/ad_service.dart';
import '../../../model/app_model.dart';
import '../shared/app_loading_indicator.dart';
import '../shared/app_toast.dart';
import '../shared/pro_offer.dart';

class HintButton extends StatefulWidget {
  const HintButton({super.key});
  @override
  State<HintButton> createState() => _HintButtonState();
}

class _HintButtonState extends State<HintButton> {
  bool _thinking = false;

  Future<void> suggest(AppModel m) async {
    if (!m.canSuggest || m.hintBusy) return;
    m.haptic.light();
    if (m.unlockedHint != null) {
      m.toggleHint();
      return;
    }
    final session = m.gameSessionKey;
    final position = m.hintPosition;
    bool current() =>
        mounted &&
        session == m.gameSessionKey &&
        m.canSuggest &&
        position == m.hintPosition &&
        ModalRoute.of(context)?.isCurrent == true;
    m.hintBusy = true;
    bool paused = false;
    void pause() {
      m.pauseTimer();
      paused = true;
    }

    void resume() {
      if (paused &&
          mounted &&
          session == m.gameSessionKey &&
          !m.gameOver &&
          !m.isExiting &&
          m.historyViewIndex == null &&
          ModalRoute.of(context)?.isCurrent == true) {
        m.matchTime.start();
        m.resumeTimer();
      }
      paused = false;
    }

    try {
      if (!m.isAdFree) {
        m.preloadHintAd();
        pause();
        final choice = await showGameOffer(
          context,
          m,
          hint: true,
          watchAvailable: m.canWatchHintAd,
        );
        if (!current() || choice == null) return;
        if (choice == OfferAction.buy) {
          await m.buyRemoveAds();
          return;
        }
        resume();
      }
      setState(() => _thinking = true);
      final move = await m.calculateHint();
      if (!mounted || !current()) return;
      if (move == null) {
        showAppToast(
          context,
          theme: m.theme,
          message: 'No hint available. Try again.',
        );
        return;
      }
      if (!m.isAdFree) {
        pause();
        final result = await m.showHintAd();
        if (!mounted || !current()) return;
        if (result != BonusResult.earned) {
          if (result == BonusResult.unavailable)
            showAppToast(
              context,
              theme: m.theme,
              message: 'Ad unavailable. Try again shortly.',
            );
          return;
        }
      }
      m.revealHint(move);
    } finally {
      resume();
      m.hintBusy = false;
      if (mounted) setState(() => _thinking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = context.read<AppModel>();
    final (enabled, move, theme) = context
        .select<AppModel, (bool, Object?, Color)>(
          (m) => (m.canSuggest, m.suggestedMove, m.theme.uiPrimaryColor),
        );
    final active = enabled && move != null;
    final color = enabled ? theme : Colors.white38;
    final suggestion = m.suggestedMove;
    final uci = suggestion == null ? '' : AppModel.hintUci(suggestion);
    final label = active
        ? '${uci.substring(0, 2)} → ${uci.substring(2, 4)}${uci.length > 4 ? '=${uci[4].toUpperCase()}' : ''}'
        : _thinking
        ? 'Thinking…'
        : 'Hint';
    return Tooltip(
      message: active
          ? 'Hide hint · $label'
          : enabled
          ? label
          : 'Available on your turn',
      child: CupertinoButton(
        padding: EdgeInsets.zero,
        onPressed: enabled && !m.hintBusy ? () => suggest(m) : null,
        minimumSize: const Size(36, 36),
        child: _thinking
            ? AppLoadingIndicator(color: theme)
            : Icon(
                active
                    ? Icons.lightbulb_rounded
                    : Icons.lightbulb_outline_rounded,
                color: color,
                size: 24,
              ),
      ),
    );
  }
}
