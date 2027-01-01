import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../logic/monetization.dart';

import '../../../model/app_model.dart';
import '../../../model/app_themes.dart';
import '../shared/app_toast.dart';
import '../shared/bottom_padding.dart';
import '../shared/glass_panel.dart';
import 'app_theme_picker.dart';
import 'piece_color_picker.dart';
import 'piece_style_picker.dart';
import 'settings_tile.dart';
import 'toggle.dart';

class GeneralTab extends StatefulWidget {
  final AppModel appModel;
  final ScrollController? scrollController;

  const GeneralTab(this.appModel, {Key? key, this.scrollController})
    : super(key: key);

  @override
  State<GeneralTab> createState() => _GeneralTabState();
}

class _GeneralTabState extends State<GeneralTab> {
  late Future<bool> _privacyOptionsFuture;

  bool _updatingAnalytics = false;

  Future<void> _changeAnalytics(bool enabled) async {
    if (_updatingAnalytics) return;
    setState(() => _updatingAnalytics = true);
    try {
      await Monetization.instance.setAnalyticsEnabled(enabled);
    } catch (_) {
      if (mounted)
        showAppToast(
          context,
          theme: widget.appModel.theme,
          message: 'Could not confirm the analytics change. Please retry.',
          isError: true,
        );
    } finally {
      if (mounted) setState(() => _updatingAnalytics = false);
    }
  }

  Future<void> _openDocument(String page) async {
    final url = Uri.https('shenmareparas.github.io', '/Chess/$page.html');
    try {
      if (await launchUrl(url, mode: LaunchMode.externalApplication)) return;
    } catch (_) {
      // Show the address if the device has no browser.
    }
    if (mounted)
      showAppToast(
        context,
        theme: widget.appModel.theme,
        message: 'Open $url in a browser',
        isError: true,
      );
  }

  @override
  void initState() {
    super.initState();
    _privacyOptionsFuture = widget.appModel.isPrivacyOptionsRequired();
  }

  @override
  void didUpdateWidget(GeneralTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.appModel != widget.appModel) {
      _privacyOptionsFuture = widget.appModel.isPrivacyOptionsRequired();
    }
  }

  void _showToast(
    BuildContext context,
    AppTheme theme,
    String message, {
    IconData icon = Icons.info_outline_rounded,
    bool isError = false,
  }) {
    showAppToast(
      context,
      theme: theme,
      message: message,
      icon: icon,
      isError: isError,
    );
  }

  void _showPermissionDialog(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierColor: DialogPanel.scrim,
      barrierDismissible: true,
      barrierLabel: '',
      transitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (dialogContext, anim1, anim2) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: DialogPanel(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 300),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Notifications Blocked',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFE5E2E1),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Notifications are turned off in your system settings. Please enable them to receive daily chess practice reminders.',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFFC3C8C2),
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: CupertinoButton(
                            padding: EdgeInsets.zero,
                            onPressed: () => Navigator.pop(dialogContext),
                            child: Container(
                              height: 46,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.05),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.1),
                                  width: 1,
                                ),
                              ),
                              child: const Text(
                                'Cancel',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFC3C8C2),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: CupertinoButton(
                            padding: EdgeInsets.zero,
                            onPressed: () {
                              Navigator.pop(dialogContext);
                              widget.appModel.openNotificationSettings();
                            },
                            child: Container(
                              height: 46,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF5F5F0),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'Settings',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1B1B1B),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    const dividerColor = Color(0x1A424843);
    final platform = Theme.of(context).platform;
    final appModel = widget.appModel;

    return Selector<AppModel, (bool, bool, bool, bool, bool, AppTheme)>(
      selector: (_, m) => (
        m.soundEnabled,
        m.hapticEnabled,
        m.dailyPracticeNotification,
        m.isAdFree,
        m.isPurchasePending,
        m.theme,
      ),
      builder: (context, data, _) {
        final (
          soundEnabled,
          hapticEnabled,
          dailyPracticeNotification,
          isAdFree,
          isPurchasePending,
          theme,
        ) = data;

        final isCurrentRoute = ModalRoute.of(context)?.isCurrent ?? true;
        if (isCurrentRoute) {
          final pendingError = appModel.consumePurchaseError();
          if (pendingError != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (context.mounted) {
                _showToast(
                  context,
                  theme,
                  pendingError,
                  icon: Icons.error_outline_rounded,
                  isError: true,
                );
              }
            });
          } else if (appModel.consumePurchaseSuccess()) {
            final info = appModel.consumePurchaseInfo();
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (context.mounted) {
                appModel.haptic.vibrate();
                _showToast(
                  context,
                  theme,
                  info ?? 'Chess Offline Pro restored!',
                  icon: Icons.workspace_premium_rounded,
                );
              }
            });
          } else {
            final pendingInfo = appModel.consumePurchaseInfo();
            if (pendingInfo != null) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (context.mounted) {
                  _showToast(context, theme, pendingInfo);
                }
              });
            }
          }
        }

        return ListView(
          controller: widget.scrollController,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          physics: const BouncingScrollPhysics(),
          children: [
            const AppThemePicker(),
            const SizedBox(height: 24),
            const PieceStylePicker(),
            const SizedBox(height: 24),
            const PieceColorPicker(),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 10),
              child: Text(
                'AUDIO & HAPTICS',
                style: TextStyle(
                  color: theme.uiPrimaryColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.5,
                ),
              ),
            ),
            GlassPanel(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  Toggle(
                    'Sound',
                    subtitle: 'Play audio effects for moves and game events',
                    icon: Icons.volume_up_rounded,
                    toggle: soundEnabled,
                    setFunc: appModel.settings.setSoundEnabled,
                  ),
                  const Divider(height: 1, color: dividerColor, thickness: 1),
                  Toggle(
                    'Haptic Feedback',
                    subtitle: 'Vibrate on piece selection, moves, and captures',
                    icon: Icons.vibration_rounded,
                    toggle: hapticEnabled,
                    setFunc: appModel.settings.setHapticEnabled,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 10),
              child: Text(
                'REMINDERS & ACCOUNT',
                style: TextStyle(
                  color: theme.uiPrimaryColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.5,
                ),
              ),
            ),
            GlassPanel(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  Toggle(
                    'Daily Practice Reminder',
                    subtitle: 'Adapts intelligently to your daily play timings',
                    icon: Icons.notifications_active_outlined,
                    toggle: dailyPracticeNotification,
                    setFunc: (enabled) async {
                      if (enabled) {
                        final nav = Navigator.of(context);
                        final alreadyGranted = await appModel
                            .areNotificationPermissionsGranted();
                        if (alreadyGranted) {
                          appModel.settings.setDailyPracticeNotification(true);
                          return;
                        }

                        final granted = await appModel
                            .requestNotificationPermissions();
                        if (granted) {
                          appModel.settings.setDailyPracticeNotification(true);
                          return;
                        }

                        appModel.settings.setDailyPracticeNotification(false);
                        _showPermissionDialog(nav.context);
                        return;
                      }
                      appModel.settings.setDailyPracticeNotification(enabled);
                    },
                  ),
                  if (platform != TargetPlatform.iOS) ...[
                    const Divider(height: 1, color: dividerColor, thickness: 1),
                    SettingsTile(
                      label: 'Achievements',
                      icon: Icons.sports_esports_outlined,
                      subtitle: 'Enables Google Play Games integration',
                      theme: theme,
                      onTap: appModel.showAchievements,
                    ),
                  ],
                  const Divider(height: 1, color: dividerColor, thickness: 1),
                  SettingsTile(
                    label: 'Privacy Policy',
                    icon: Icons.privacy_tip_outlined,
                    subtitle: 'How data is collected and used',
                    theme: theme,
                    onTap: () => _openDocument('privacy-policy'),
                  ),
                  const Divider(height: 1, color: dividerColor, thickness: 1),
                  SettingsTile(
                    label: 'Terms of Use',
                    icon: Icons.description_outlined,
                    subtitle: 'Purchases, rewards and licences',
                    theme: theme,
                    onTap: () => _openDocument('terms-of-use'),
                  ),
                  if (Monetization.analyticsAvailable) ...[
                    const Divider(height: 1, color: dividerColor, thickness: 1),
                    Toggle(
                      'Usage Analytics',
                      icon: Icons.analytics_outlined,
                      subtitle: 'Share app activity, device IDs, ad and purchase events with Google Firebase to improve the game. Optional. Turn off anytime.',
                      enabled: !_updatingAnalytics,
                      toggle: Monetization.instance.analyticsEnabled,
                      setFunc: _changeAnalytics,
                    ),
                  ],
                  if (!isAdFree) ...[
                    const Divider(height: 1, color: dividerColor, thickness: 1),
                    SettingsTile(
                      label: isPurchasePending
                          ? 'Restoring Purchases...'
                          : 'Restore Purchases',
                      icon: Icons.restore_rounded,
                      subtitle: 'Recover a previous Chess Offline Pro purchase',
                      theme: theme,
                      onTap: isPurchasePending
                          ? () {}
                          : () {
                              appModel.haptic.light();
                              appModel.restorePurchases();
                            },
                    ),
                    FutureBuilder<bool>(
                      future: _privacyOptionsFuture,
                      builder: (context, snapshot) {
                        if (snapshot.data == true) {
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Divider(
                                height: 1,
                                color: dividerColor,
                                thickness: 1,
                              ),
                              SettingsTile(
                                label: 'Ad Privacy Settings',
                                icon: Icons.privacy_tip_outlined,
                                subtitle:
                                    'Review or update your ad consent choices',
                                theme: theme,
                                onTap: appModel.showPrivacyOptionsForm,
                              ),
                            ],
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Made with ',
                  style: TextStyle(fontSize: 12, color: Color(0xFFC3C8C2)),
                ),
                Icon(
                  Icons.favorite_rounded,
                  color: theme.uiPrimaryColor,
                  size: 13,
                ),
                const Text(
                  ' by Paras Shenmare',
                  style: TextStyle(fontSize: 12, color: Color(0xFFC3C8C2)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            BottomPadding(),
          ],
        );
      },
    );
  }
}
