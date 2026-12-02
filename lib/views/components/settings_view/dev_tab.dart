import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../model/app_model.dart';
import '../../../model/app_themes.dart';
import '../../../model/player.dart';
import '../chess_view/promotion_dialog.dart';
import '../shared/bottom_padding.dart';
import '../shared/glass_panel.dart';
import 'settings_tile.dart';
import 'toggle.dart';

class DevTab extends StatefulWidget {
  final AppModel appModel;
  final ScrollController? scrollController;

  const DevTab(this.appModel, {Key? key, this.scrollController})
      : super(key: key);

  @override
  State<DevTab> createState() => _DevTabState();
}

class _DevTabState extends State<DevTab> {
  String? _statusMessage;

  static const List<({String key, String label, IconData icon})> _soundTests = [
    (key: 'move', label: 'Move', icon: Icons.open_with_rounded),
    (key: 'capture', label: 'Capture', icon: Icons.gps_fixed_rounded),
    (key: 'castle', label: 'Castle', icon: Icons.fort_rounded),
    (key: 'check', label: 'Check', icon: Icons.warning_amber_rounded),
    (key: 'promote', label: 'Promote', icon: Icons.upgrade_rounded),
    (key: 'win', label: 'Win', icon: Icons.emoji_events_rounded),
    (key: 'lose', label: 'Lose', icon: Icons.sentiment_dissatisfied_rounded),
    (key: 'tie', label: 'Tie', icon: Icons.balance_rounded),
  ];

  void _setStatus(String message) {
    if (!mounted) return;
    setState(() => _statusMessage = message);
  }

  void _previewPromotionDialog(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierColor: CupertinoColors.black.withValues(alpha: 0.6),
      barrierDismissible: true,
      barrierLabel: '',
      transitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (dialogContext, anim1, anim2) =>
          PromotionDialog(widget.appModel, animation: anim1, canPop: true),
      transitionBuilder: (context, anim1, anim2, child) {
        return FadeTransition(
          opacity: anim1.drive(CurveTween(curve: Curves.easeOut)),
          child: child,
        );
      },
    );
  }

  Widget _sectionHeader(String title, AppTheme theme) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10),
      child: Text(
        title,
        style: TextStyle(
          color: theme.lightTile,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _stateRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: const Color(0xFFC3C8C2).withValues(alpha: 0.75),
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: valueColor ?? const Color(0xFFE5E2E1),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const dividerColor = Color(0x1A424843);
    final appModel = widget.appModel;

    return Selector<AppModel,
        (bool, bool, Player, int, int, bool, bool, bool, bool, AppTheme)>(
      selector: (_, m) => (
        m.gameController != null,
        m.gameOver,
        m.turn,
        m.moveMetaList.length,
        m.availableUndos,
        m.hasSavedGame,
        m.isAdFree,
        m.isBoardInverted,
        m.isPieceRotated,
        m.theme,
      ),
      builder: (context, data, _) {
        final (
          inGame,
          gameOver,
          turn,
          moveCount,
          availableUndos,
          hasSavedGame,
          isAdFree,
          isBoardInverted,
          isPieceRotated,
          theme,
        ) = data;

        final rewardedLoaded = appModel.isRewardedAdLoaded;
        final exitAdLoaded = appModel.isExitAdLoaded;
        final fen = inGame ? appModel.exportFen() : 'N/A (not in match)';

        return ListView(
          controller: widget.scrollController,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          physics: const BouncingScrollPhysics(),
          children: [
            _sectionHeader('LIVE STATE', theme),
            GlassPanel(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_statusMessage != null) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: theme.darkTile.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: theme.lightTile.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Text(
                        _statusMessage!,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: theme.uiPrimaryColor,
                        ),
                      ),
                    ),
                  ],
                  _stateRow('In Game', inGame ? 'Yes' : 'No'),
                  _stateRow('Game Over', gameOver ? 'Yes' : 'No'),
                  _stateRow(
                    'Turn',
                    turn == Player.player1 ? 'White (P1)' : 'Black (P2)',
                  ),
                  _stateRow('Moves Played', '$moveCount'),
                  _stateRow('Saved Game', hasSavedGame ? 'Present' : 'None'),
                  _stateRow('Available Undos', '$availableUndos'),
                  _stateRow(
                    'Orientation',
                    'Inv: $isBoardInverted | Rot: $isPieceRotated',
                  ),
                  _stateRow(
                    'Rewarded / Exit Ad',
                    '${rewardedLoaded ? "Ready" : "Idle"} / ${exitAdLoaded ? "Ready" : "Idle"}',
                  ),
                  const SizedBox(height: 4),
                  _stateRow('FEN', fen, valueColor: theme.uiPrimaryColor),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _sectionHeader('ADS & PURCHASES', theme),
            GlassPanel(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  Toggle(
                    'Ad-Free Override',
                    subtitle: 'Toggle ad-free / unlimited undos locally',
                    icon: Icons.workspace_premium_outlined,
                    toggle: isAdFree,
                    setFunc: (val) async {
                      await appModel.debugSetAdFree(val);
                      _setStatus('Ad-Free set to $val');
                    },
                  ),
                  const Divider(height: 1, color: dividerColor, thickness: 1),
                  SettingsTile(
                    label: 'Preload Rewarded Ad',
                    subtitle: rewardedLoaded
                        ? 'Rewarded ad is currently loaded'
                        : 'Request a rewarded ad in the background',
                    icon: Icons.download_rounded,
                    theme: theme,
                    onTap: () {
                      appModel.debugPreloadRewardedAd();
                      _setStatus('Requested rewarded ad preload');
                    },
                  ),
                  const Divider(height: 1, color: dividerColor, thickness: 1),
                  SettingsTile(
                    label: 'Show Rewarded Undo Ad',
                    subtitle: 'Test rewarded ad flow and undo grant',
                    icon: Icons.ondemand_video_rounded,
                    theme: theme,
                    onTap: () {
                      appModel.requestRewardedUndo(
                        onRewardEarned: () {
                          appModel.grantUndoFromAd();
                          _setStatus('Rewarded undo earned (+1 undo)');
                        },
                        onAdNotAvailable: () {
                          appModel.grantUndoFromAd();
                          _setStatus('Ad not available (fallback +1 undo)');
                        },
                      );
                    },
                  ),
                  const Divider(height: 1, color: dividerColor, thickness: 1),
                  SettingsTile(
                    label: 'Preload Exit Interstitial',
                    subtitle: exitAdLoaded
                        ? 'Exit interstitial is currently loaded'
                        : 'Request an exit interstitial ad',
                    icon: Icons.downloading_rounded,
                    theme: theme,
                    onTap: () {
                      appModel.debugPreloadExitAd();
                      _setStatus('Requested exit interstitial preload');
                    },
                  ),
                  const Divider(height: 1, color: dividerColor, thickness: 1),
                  SettingsTile(
                    label: 'Show Exit Interstitial',
                    subtitle: 'Test exit interstitial ad presentation',
                    icon: Icons.web_asset_rounded,
                    theme: theme,
                    onTap: () {
                      appModel.showExitInterstitialAd(
                        onAdDismissed: () =>
                            _setStatus('Exit interstitial dismissed'),
                      );
                    },
                  ),
                  const Divider(height: 1, color: dividerColor, thickness: 1),
                  SettingsTile(
                    label: 'Grant +5 Free Undos',
                    subtitle: 'Add 5 undos to the current undo bank',
                    icon: Icons.add_circle_outline_rounded,
                    theme: theme,
                    onTap: () {
                      appModel.debugAddFreeUndos(5);
                      _setStatus('Added +5 free undos');
                    },
                  ),
                  const Divider(height: 1, color: dividerColor, thickness: 1),
                  SettingsTile(
                    label: 'Reset Free Undos to 0',
                    subtitle: 'Empty undo bank to test ad-gated undo prompt',
                    icon: Icons.remove_circle_outline_rounded,
                    theme: theme,
                    onTap: () {
                      appModel.debugResetUndos();
                      _setStatus('Reset free undos to 0');
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _sectionHeader('GAME & UI PREVIEWS', theme),
            GlassPanel(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  SettingsTile(
                    label: 'Preview Promotion Dialog',
                    subtitle: 'Open the GlassPanel pawn promotion picker',
                    icon: Icons.auto_awesome_rounded,
                    theme: theme,
                    onTap: () => _previewPromotionDialog(context),
                  ),
                  const Divider(height: 1, color: dividerColor, thickness: 1),
                  SettingsTile(
                    label: 'Copy Current FEN',
                    subtitle: inGame
                        ? 'Copy active board FEN to clipboard'
                        : 'Start a match to export FEN',
                    icon: Icons.copy_rounded,
                    theme: theme,
                    onTap: () async {
                      if (!inGame) {
                        _setStatus('No active match to copy FEN from');
                        return;
                      }
                      await Clipboard.setData(ClipboardData(text: fen));
                      _setStatus('Copied FEN to clipboard');
                    },
                  ),
                  const Divider(height: 1, color: dividerColor, thickness: 1),
                  SettingsTile(
                    label: 'Force Win (Player 1)',
                    subtitle: inGame && !gameOver
                        ? 'Trigger checkmate win state immediately'
                        : 'Requires an active, unfinished match',
                    icon: Icons.emoji_events_outlined,
                    theme: theme,
                    onTap: () {
                      if (!inGame || gameOver) {
                        _setStatus('Requires an active unfinished match');
                        return;
                      }
                      appModel.debugForceEndGame(draw: false);
                      _setStatus('Forced Player 1 win');
                    },
                  ),
                  const Divider(height: 1, color: dividerColor, thickness: 1),
                  SettingsTile(
                    label: 'Force Draw',
                    subtitle: inGame && !gameOver
                        ? 'Trigger draw game-over state immediately'
                        : 'Requires an active, unfinished match',
                    icon: Icons.balance_rounded,
                    theme: theme,
                    onTap: () {
                      if (!inGame || gameOver) {
                        _setStatus('Requires an active unfinished match');
                        return;
                      }
                      appModel.debugForceEndGame(draw: true);
                      _setStatus('Forced draw');
                    },
                  ),
                  const Divider(height: 1, color: dividerColor, thickness: 1),
                  SettingsTile(
                    label: 'Clear Saved Game',
                    subtitle: 'Delete persisted match state from storage',
                    icon: Icons.delete_outline_rounded,
                    theme: theme,
                    onTap: () async {
                      await appModel.debugClearSavedGame();
                      _setStatus('Cleared saved game');
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _sectionHeader('SOUND TESTING', theme),
            GlassPanel(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    appModel.soundEnabled
                        ? 'Tap any sound effect to preview'
                        : 'Sound is currently muted in General settings',
                    style: TextStyle(
                      fontSize: 12,
                      color: const Color(0xFFC3C8C2).withValues(alpha: 0.75),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _soundTests.map((entry) {
                      return GestureDetector(
                        onTap: () {
                          appModel.debugPlaySound(entry.key);
                          _setStatus(
                            appModel.soundEnabled
                                ? 'Played ${entry.key}.wav'
                                : 'Muted — skipped ${entry.key}.wav',
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: theme.darkTile.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: theme.lightTile.withValues(alpha: 0.28),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                entry.icon,
                                size: 15,
                                color: theme.uiPrimaryColor,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                entry.label,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFFE5E2E1),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _sectionHeader('NOTIFICATIONS, RATING & SYSTEM', theme),
            GlassPanel(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  SettingsTile(
                    label: 'Send Test Notification Now',
                    subtitle: 'Show an immediate local practice notification',
                    icon: Icons.notifications_active_rounded,
                    theme: theme,
                    onTap: () async {
                      final sent =
                          await appModel.debugSendTestNotificationNow();
                      _setStatus(
                        sent
                            ? 'Sent test notification'
                            : 'Notification permission denied',
                      );
                    },
                  ),
                  const Divider(height: 1, color: dividerColor, thickness: 1),
                  SettingsTile(
                    label: 'Schedule Adaptive Reminder',
                    subtitle: 'Force reschedule daily practice notification',
                    icon: Icons.notifications_outlined,
                    theme: theme,
                    onTap: () async {
                      await appModel.debugScheduleDailyReminder();
                      final hour =
                          await appModel.debugGetRecommendedReminderHour();
                      _setStatus('Scheduled daily reminder at $hour:00');
                    },
                  ),
                  const Divider(height: 1, color: dividerColor, thickness: 1),
                  SettingsTile(
                    label: 'Cancel Daily Reminder',
                    subtitle: 'Cancel scheduled practice notifications',
                    icon: Icons.notifications_off_outlined,
                    theme: theme,
                    onTap: () async {
                      await appModel.debugCancelDailyReminder();
                      _setStatus('Cancelled daily reminder');
                    },
                  ),
                  const Divider(height: 1, color: dividerColor, thickness: 1),
                  SettingsTile(
                    label: 'Trigger Rating Prompt',
                    subtitle: 'Reset rated flag and request in-app review',
                    icon: Icons.star_outline_rounded,
                    theme: theme,
                    onTap: () async {
                      await appModel.debugTriggerRatingPrompt();
                      _setStatus('Triggered in-app rating prompt');
                    },
                  ),
                  const Divider(height: 1, color: dividerColor, thickness: 1),
                  SettingsTile(
                    label: 'Check In-App Update',
                    subtitle: 'Run Play Store / App Store update check',
                    icon: Icons.system_update_rounded,
                    theme: theme,
                    onTap: () async {
                      await appModel.debugCheckInAppUpdate();
                      _setStatus('Checked for in-app update');
                    },
                  ),
                  const Divider(height: 1, color: dividerColor, thickness: 1),
                  SettingsTile(
                    label: 'Test Sound & Haptics',
                    subtitle: 'Play move sound and trigger heavy haptic',
                    icon: Icons.speaker_phone_rounded,
                    theme: theme,
                    onTap: () {
                      appModel.debugPlayTestSound();
                      appModel.haptic.heavy();
                      _setStatus('Played test sound & heavy haptic');
                    },
                  ),
                  const Divider(height: 1, color: dividerColor, thickness: 1),
                  SettingsTile(
                    label: 'Reset All Settings',
                    subtitle: 'Restore all preferences to default values',
                    icon: Icons.restart_alt_rounded,
                    theme: theme,
                    onTap: () async {
                      await appModel.resetSettingsToDefaults();
                      _setStatus('Reset all settings to defaults');
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            BottomPadding(),
          ],
        );
      },
    );
  }
}
