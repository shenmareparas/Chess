import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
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
  late final FToast _fToast;

  @override
  void initState() {
    super.initState();
    _fToast = FToast();
  }

  @override
  void dispose() {
    _fToast.removeCustomToast();
    super.dispose();
  }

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

  static const List<({String label, IconData icon, String usage})>
      _hapticTests = [
    (
      label: 'Selection',
      icon: Icons.touch_app_rounded,
      usage: 'Piece selection, Settings tabs, pickers',
    ),
    (
      label: 'Light',
      icon: Icons.blur_on_rounded,
      usage: 'Normal moves, Undo/Redo, buttons, toggles',
    ),
    (
      label: 'Medium',
      icon: Icons.vibration_rounded,
      usage: 'Captures, opponent check, copy moves',
    ),
    (
      label: 'Heavy',
      icon: Icons.bolt_rounded,
      usage: 'Delivering check, stalemate',
    ),
    (
      label: 'Double',
      icon: Icons.double_arrow_rounded,
      usage: 'Castling (kingside or queenside)',
    ),
    (
      label: 'Vibrate',
      icon: Icons.waves_rounded,
      usage: 'Checkmate',
    ),
    (
      label: 'Warning',
      icon: Icons.priority_high_rounded,
      usage: 'Tapping a piece with no legal moves',
    ),
  ];

  void _setStatus(String message) {
    if (!mounted) return;
    final theme = widget.appModel.theme;
    _fToast.init(context);
    _fToast.removeCustomToast();
    _fToast.showToast(
      gravity: ToastGravity.BOTTOM,
      toastDuration: const Duration(milliseconds: 2200),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: GlassPanel(
          borderRadius: 16,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          color: const Color(0x90201F1F),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.terminal_rounded,
                size: 16,
                color: theme.uiPrimaryColor,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  message,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFFE5E2E1),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _triggerHaptic(
    ({String label, IconData icon, String usage}) entry,
    AppModel appModel, {
    bool showToast = true,
  }) {
    final h = appModel.haptic;
    switch (entry.label) {
      case 'Selection':
        h.selection();
      case 'Light':
        h.light();
      case 'Medium':
        h.medium();
      case 'Heavy':
        h.heavy();
      case 'Double':
        h.doubleLight();
      case 'Vibrate':
        h.vibrate();
      case 'Warning':
        h.warning();
    }
    if (showToast) {
      _setStatus(
        appModel.hapticEnabled
            ? '${entry.label}: ${entry.usage}'
            : 'Haptics muted — skipped ${entry.label}',
      );
    }
  }

  void _showHapticsInfoDialog(
    BuildContext context,
    AppTheme theme,
    AppModel appModel,
  ) {
    showGeneralDialog(
      context: context,
      barrierColor: CupertinoColors.black.withValues(alpha: 0.6),
      barrierDismissible: true,
      barrierLabel: '',
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (dialogContext, anim1, anim2) => Center(
        child: Material(
          color: Colors.transparent,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: GlassPanel(
              borderRadius: 24,
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
              color: const Color(0x90201F1F),
              animation: anim1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 340),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Haptic Patterns',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: theme.uiPrimaryColor,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pop(dialogContext),
                          behavior: HitTestBehavior.opaque,
                          child: Icon(
                            Icons.close_rounded,
                            size: 20,
                            color:
                                const Color(0xFFC3C8C2).withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Where each pattern is used (tap any row to test)',
                      style: TextStyle(
                        fontSize: 12,
                        color: const Color(0xFFC3C8C2).withValues(alpha: 0.72),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ..._hapticTests.map((entry) {
                      return GestureDetector(
                        onTap: () =>
                            _triggerHaptic(entry, appModel, showToast: false),
                        behavior: HitTestBehavior.opaque,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Icon(
                                  entry.icon,
                                  size: 15,
                                  color: theme.uiPrimaryColor,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: RichText(
                                  text: TextSpan(
                                    children: [
                                      TextSpan(
                                        text: '${entry.label}: ',
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFFE5E2E1),
                                        ),
                                      ),
                                      TextSpan(
                                        text: entry.usage,
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          color: const Color(0xFFC3C8C2)
                                              .withValues(alpha: 0.85),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      transitionBuilder: (context, anim1, anim2, child) => FadeTransition(
        opacity: anim1.drive(CurveTween(curve: Curves.easeOut)),
        child: child,
      ),
    );
  }

  void _previewPromotionDialog(
    BuildContext context, {
    Player turn = Player.player1,
  }) {
    showGeneralDialog(
      context: context,
      barrierColor: CupertinoColors.black.withValues(alpha: 0.6),
      barrierDismissible: true,
      barrierLabel: '',
      transitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (dialogContext, anim1, anim2) => PromotionDialog(
        widget.appModel,
        animation: anim1,
        canPop: true,
        previewTurn: turn,
      ),
      transitionBuilder: (context, anim1, anim2, child) {
        final fade = anim1.drive(CurveTween(curve: Curves.easeOut));
        final scale = Tween<double>(begin: 0.92, end: 1.0).animate(
          CurvedAnimation(parent: anim1, curve: Curves.easeOutBack),
        );
        return FadeTransition(
          opacity: fade,
          child: ScaleTransition(scale: scale, child: child),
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

  @override
  Widget build(BuildContext context) {
    const dividerColor = Color(0x1A424843);
    final appModel = widget.appModel;

    return Selector<
        AppModel,
        ({
          bool inGame,
          bool gameOver,
          Player turn,
          int moveCount,
          int availableUndos,
          bool hasSavedGame,
          bool isAdFree,
          bool isBoardInverted,
          bool isPieceRotated,
          bool isFullscreen,
          bool playingWithAI,
          String aiLabel,
          int aiElo,
          bool soundEnabled,
          bool hapticEnabled,
          AppTheme theme,
        })>(
      selector: (_, m) => (
        inGame: m.hasActiveGame,
        gameOver: m.gameOver,
        turn: m.turn,
        moveCount: m.moveMetaList.length,
        availableUndos: m.availableUndos,
        hasSavedGame: m.hasSavedGame,
        isAdFree: m.isAdFree,
        isBoardInverted: m.isBoardInverted,
        isPieceRotated: m.isPieceRotated,
        isFullscreen: m.isFullscreen,
        playingWithAI: m.playingWithAI,
        aiLabel: m.aiDifficultyLabel,
        aiElo: m.effectiveAiElo,
        soundEnabled: m.soundEnabled,
        hapticEnabled: m.hapticEnabled,
        theme: m.theme,
      ),
      builder: (context, data, _) {
        final theme = data.theme;
        final rewardedLoaded = appModel.isRewardedAdLoaded;
        final exitAdLoaded = appModel.isExitAdLoaded;
        final stockfishReady = appModel.isStockfishReady;
        final fen =
            data.inGame ? appModel.exportFen() : 'N/A (not in active match)';
        final canForceOutcome = data.inGame && !data.gameOver;

        return ListView(
          controller: widget.scrollController,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          physics: const BouncingScrollPhysics(),
          children: [
            _sectionHeader('LIVE TELEMETRY', theme),
            GlassPanel(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _MetricCard(
                          label: 'MATCH',
                          value: !data.inGame
                              ? 'Idle'
                              : (data.gameOver ? 'Game Over' : 'Active'),
                          detail: 'Moves: ${data.moveCount}',
                          dotColor: data.inGame && !data.gameOver
                              ? const Color(0xFF4ADE80)
                              : null,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _MetricCard(
                          label: 'TURN & ENGINE',
                          value: data.turn == Player.player1
                              ? 'White (P1)'
                              : 'Black (P2)',
                          detail: data.playingWithAI
                              ? '${data.aiElo} ELO • ${stockfishReady ? "SF Ready" : "SF Idle"}'
                              : '2P Local',
                          dotColor:
                              stockfishReady ? theme.uiPrimaryColor : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _MetricCard(
                          label: 'ADS & UNDOS',
                          value: data.isAdFree
                              ? 'Ad-Free'
                              : '${data.availableUndos} Undos',
                          detail:
                              'Rew: ${rewardedLoaded ? "Ready" : "Idle"} • Exit: ${exitAdLoaded ? "Ready" : "Idle"}',
                          dotColor: rewardedLoaded || exitAdLoaded
                              ? const Color(0xFF60A5FA)
                              : null,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _MetricCard(
                          label: 'VIEW & STORAGE',
                          value: data.hasSavedGame ? 'Saved Match' : 'No Save',
                          detail:
                              'Inv:${data.isBoardInverted ? "1" : "0"} Rot:${data.isPieceRotated ? "1" : "0"} FS:${data.isFullscreen ? "1" : "0"}',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _FenClipboardBar(
                    fen: fen,
                    inGame: data.inGame,
                    hasMoves: data.moveCount > 0,
                    theme: theme,
                    onCopyFen: () async {
                      if (!data.inGame) {
                        _setStatus('No active match to copy FEN from');
                        return;
                      }
                      await Clipboard.setData(ClipboardData(text: fen));
                      _setStatus('Copied FEN to clipboard');
                    },
                    onCopyMoves: () async {
                      if (data.moveCount == 0) {
                        _setStatus('No moves played to copy');
                        return;
                      }
                      final moves = appModel.formatMoveHistoryText();
                      await Clipboard.setData(ClipboardData(text: moves));
                      _setStatus('Copied move history to clipboard');
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _sectionHeader('MATCH & PREVIEWS', theme),
            GlassPanel(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _SubGroupLabel('Promotion Dialog Preview'),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: _ActionChip(
                                label: 'White Pawn',
                                icon: Icons.auto_awesome_rounded,
                                theme: theme,
                                onTap: () => _previewPromotionDialog(
                                  context,
                                  turn: Player.player1,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _ActionChip(
                                label: 'Black Pawn',
                                icon: Icons.auto_awesome_outlined,
                                theme: theme,
                                onTap: () => _previewPromotionDialog(
                                  context,
                                  turn: Player.player2,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        _SubGroupLabel(
                          canForceOutcome
                              ? 'Force Match Outcome'
                              : 'Force Match Outcome (needs active match)',
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: _ActionChip(
                                label: 'Win (P1)',
                                icon: Icons.emoji_events_outlined,
                                theme: theme,
                                enabled: canForceOutcome,
                                onTap: () {
                                  if (!canForceOutcome) {
                                    _setStatus(
                                      'Requires an active unfinished match',
                                    );
                                    return;
                                  }
                                  appModel.debugForceEndGame(
                                    draw: false,
                                    winner: Player.player1,
                                  );
                                  _setStatus('Forced Player 1 win');
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _ActionChip(
                                label: 'Win (P2)',
                                icon: Icons.outlined_flag_rounded,
                                theme: theme,
                                enabled: canForceOutcome,
                                onTap: () {
                                  if (!canForceOutcome) {
                                    _setStatus(
                                      'Requires an active unfinished match',
                                    );
                                    return;
                                  }
                                  appModel.debugForceEndGame(
                                    draw: false,
                                    winner: Player.player2,
                                  );
                                  _setStatus('Forced Player 2 win');
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _ActionChip(
                                label: 'Draw',
                                icon: Icons.balance_rounded,
                                theme: theme,
                                enabled: canForceOutcome,
                                onTap: () {
                                  if (!canForceOutcome) {
                                    _setStatus(
                                      'Requires an active unfinished match',
                                    );
                                    return;
                                  }
                                  appModel.debugForceEndGame(draw: true);
                                  _setStatus('Forced draw');
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Divider(
                    height: 1,
                    color: dividerColor,
                    thickness: 1,
                  ),
                  SettingsTile(
                    label: 'Clear Saved Game',
                    subtitle: data.hasSavedGame
                        ? 'Delete persisted match state from storage'
                        : 'No saved match currently stored',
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
            _sectionHeader('ADS & UNDO BANK', theme),
            GlassPanel(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  Toggle(
                    'Ad-Free Override',
                    subtitle: 'Toggle ad-free / unlimited undos locally',
                    icon: Icons.workspace_premium_outlined,
                    toggle: data.isAdFree,
                    setFunc: (val) async {
                      await appModel.debugSetAdFree(val);
                      _setStatus('Ad-Free set to $val');
                    },
                  ),
                  const Divider(
                    height: 1,
                    color: dividerColor,
                    thickness: 1,
                  ),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const _SubGroupLabel('Undo Bank'),
                            Text(
                              'Current: ${data.availableUndos}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: theme.uiPrimaryColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: _ActionChip(
                                label: 'Reset (0)',
                                icon: Icons.remove_circle_outline_rounded,
                                theme: theme,
                                onTap: () {
                                  appModel.debugResetUndos();
                                  _setStatus('Reset free undos to 0');
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _ActionChip(
                                label: '+1 Undo',
                                icon: Icons.plus_one_rounded,
                                theme: theme,
                                onTap: () {
                                  appModel.debugAddFreeUndos(1);
                                  _setStatus('Added +1 free undo');
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _ActionChip(
                                label: '+5 Undos',
                                icon: Icons.add_circle_outline_rounded,
                                theme: theme,
                                onTap: () {
                                  appModel.debugAddFreeUndos(5);
                                  _setStatus('Added +5 free undos');
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        const _SubGroupLabel('Ad Preload & Presentation'),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: _ActionChip(
                                label: 'Preload Reward',
                                icon: Icons.download_rounded,
                                theme: theme,
                                statusDot: rewardedLoaded
                                    ? const Color(0xFF4ADE80)
                                    : null,
                                onTap: () {
                                  appModel.debugPreloadRewardedAd();
                                  _setStatus(
                                    'Requested rewarded ad preload',
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _ActionChip(
                                label: 'Show Reward',
                                icon: Icons.ondemand_video_rounded,
                                theme: theme,
                                onTap: () {
                                  appModel.requestRewardedUndo(
                                    onRewardEarned: () {
                                      appModel.grantUndoFromAd();
                                      _setStatus(
                                        'Rewarded undo earned (+1 undo)',
                                      );
                                    },
                                    onAdNotAvailable: () {
                                      appModel.grantUndoFromAd();
                                      _setStatus(
                                        'Ad unavailable (fallback +1 undo)',
                                      );
                                    },
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: _ActionChip(
                                label: 'Preload Exit',
                                icon: Icons.downloading_rounded,
                                theme: theme,
                                statusDot: exitAdLoaded
                                    ? const Color(0xFF4ADE80)
                                    : null,
                                onTap: () {
                                  appModel.debugPreloadExitAd();
                                  _setStatus(
                                    'Requested exit interstitial preload',
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _ActionChip(
                                label: 'Show Exit',
                                icon: Icons.web_asset_rounded,
                                theme: theme,
                                onTap: () {
                                  appModel.showExitInterstitialAd(
                                    onAdDismissed: () => _setStatus(
                                      'Exit interstitial dismissed',
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _sectionHeader('AUDIO & HAPTICS LAB', theme),
            GlassPanel(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SubGroupLabel(
                    data.soundEnabled
                        ? 'Sound Effects'
                        : 'Sound Effects (muted in General)',
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _soundTests.map((entry) {
                      return _CompactPillChip(
                        label: entry.label,
                        icon: entry.icon,
                        theme: theme,
                        enabled: data.soundEnabled,
                        onTap: () {
                          appModel.debugPlaySound(entry.key);
                          _setStatus(
                            data.soundEnabled
                                ? 'Played ${entry.key}.wav'
                                : 'Muted — skipped ${entry.key}.wav',
                          );
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: _SubGroupLabel(
                          data.hapticEnabled
                              ? 'Haptic Patterns'
                              : 'Haptic Patterns (muted in General)',
                        ),
                      ),
                      GestureDetector(
                        onTap: () =>
                            _showHapticsInfoDialog(context, theme, appModel),
                        behavior: HitTestBehavior.opaque,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Icon(
                            Icons.help_outline_rounded,
                            size: 16,
                            color: theme.uiPrimaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _hapticTests.map((entry) {
                      return _CompactPillChip(
                        label: entry.label,
                        icon: entry.icon,
                        theme: theme,
                        enabled: data.hapticEnabled,
                        onTap: () => _triggerHaptic(entry, appModel),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _sectionHeader('SYSTEM & ENGAGEMENT', theme),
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
                  const Divider(
                    height: 1,
                    color: dividerColor,
                    thickness: 1,
                  ),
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
                  const Divider(
                    height: 1,
                    color: dividerColor,
                    thickness: 1,
                  ),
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
                  const Divider(
                    height: 1,
                    color: dividerColor,
                    thickness: 1,
                  ),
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
                  const Divider(
                    height: 1,
                    color: dividerColor,
                    thickness: 1,
                  ),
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

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final String detail;
  final Color? dotColor;

  const _MetricCard({
    required this.label,
    required this.value,
    required this.detail,
    this.dotColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (dotColor != null) ...[
                Container(
                  width: 6,
                  height: 6,
                  margin: const EdgeInsets.only(right: 5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: dotColor,
                  ),
                ),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: const Color(0xFFC3C8C2).withValues(alpha: 0.65),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFFE5E2E1),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            detail,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              color: const Color(0xFFC3C8C2).withValues(alpha: 0.72),
            ),
          ),
        ],
      ),
    );
  }
}

class _FenClipboardBar extends StatelessWidget {
  final String fen;
  final bool inGame;
  final bool hasMoves;
  final AppTheme theme;
  final VoidCallback onCopyFen;
  final VoidCallback onCopyMoves;

  const _FenClipboardBar({
    required this.fen,
    required this.inGame,
    required this.hasMoves,
    required this.theme,
    required this.onCopyFen,
    required this.onCopyMoves,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            fen,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.5,
              fontFamily: 'monospace',
              color: inGame
                  ? theme.uiPrimaryColor
                  : const Color(0xFFC3C8C2).withValues(alpha: 0.55),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _ActionChip(
                  label: 'Copy FEN',
                  icon: Icons.copy_rounded,
                  theme: theme,
                  enabled: inGame,
                  onTap: onCopyFen,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ActionChip(
                  label: 'Copy Moves',
                  icon: Icons.format_list_numbered_rounded,
                  theme: theme,
                  enabled: hasMoves,
                  onTap: onCopyMoves,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SubGroupLabel extends StatelessWidget {
  final String text;

  const _SubGroupLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: const Color(0xFFC3C8C2).withValues(alpha: 0.78),
      ),
    );
  }
}

class _ActionChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final AppTheme theme;
  final VoidCallback onTap;
  final bool enabled;
  final Color? statusDot;

  const _ActionChip({
    required this.label,
    required this.icon,
    required this.theme,
    required this.onTap,
    this.enabled = true,
    this.statusDot,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: enabled
              ? theme.darkTile.withValues(alpha: 0.28)
              : Colors.white.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: enabled
                ? theme.lightTile.withValues(alpha: 0.25)
                : Colors.white.withValues(alpha: 0.07),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (statusDot != null) ...[
              Container(
                width: 6,
                height: 6,
                margin: const EdgeInsets.only(right: 5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: statusDot,
                ),
              ),
            ] else ...[
              Icon(
                icon,
                size: 14,
                color: enabled
                    ? theme.uiPrimaryColor
                    : const Color(0xFFC3C8C2).withValues(alpha: 0.4),
              ),
              const SizedBox(width: 5),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: enabled
                      ? const Color(0xFFE5E2E1)
                      : const Color(0xFFC3C8C2).withValues(alpha: 0.4),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompactPillChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final AppTheme theme;
  final VoidCallback onTap;
  final bool enabled;

  const _CompactPillChip({
    required this.label,
    required this.icon,
    required this.theme,
    required this.onTap,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
        decoration: BoxDecoration(
          color: enabled
              ? theme.darkTile.withValues(alpha: 0.3)
              : Colors.white.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: enabled
                ? theme.lightTile.withValues(alpha: 0.28)
                : Colors.white.withValues(alpha: 0.08),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: enabled
                  ? theme.uiPrimaryColor
                  : const Color(0xFFC3C8C2).withValues(alpha: 0.45),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: enabled
                    ? const Color(0xFFE5E2E1)
                    : const Color(0xFFC3C8C2).withValues(alpha: 0.45),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
