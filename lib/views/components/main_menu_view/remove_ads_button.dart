import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../model/app_model.dart';
import '../../../model/app_themes.dart';
import '../shared/app_toast.dart';
import '../shared/glass_panel.dart';

/// Top-left button on MainMenuView that triggers the Remove Ads purchase flow.
/// Automatically hides itself when ads have already been removed.
class RemoveAdsButton extends StatelessWidget {
  final AppModel appModel;

  const RemoveAdsButton(this.appModel, {Key? key}) : super(key: key);

  void _showToast(
    BuildContext context,
    String message, {
    IconData icon = Icons.info_outline_rounded,
    bool isError = false,
  }) {
    showAppToast(
      context,
      theme: appModel.theme,
      message: message,
      icon: icon,
      isError: isError,
    );
  }

  void _showPurchaseDialog(BuildContext context, String priceLabel) {
    final theme = appModel.theme;

    showGeneralDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      barrierDismissible: true,
      barrierLabel: '',
      transitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (dialogContext, anim1, anim2) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: GlassPanel(
              borderRadius: 24,
              padding: const EdgeInsets.all(20),
              color: const Color(0x80201F1F),
              animation: anim1,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 300),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: theme.lightTile.withValues(alpha: 0.15),
                      ),
                      child: Icon(
                        Icons.workspace_premium_rounded,
                        color: theme.uiPrimaryColor,
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Unlimited Undos Pack',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFE5E2E1),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Permanently unlock unlimited undos\n& remove all ads.',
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
                        // Cancel Button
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
                        // Buy Button
                        Expanded(
                          child: CupertinoButton(
                            padding: EdgeInsets.zero,
                            onPressed: () {
                              Navigator.pop(dialogContext);
                              appModel.haptic.light();
                              appModel.buyRemoveAds();
                            },
                            child: Container(
                              height: 46,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: theme.lightTile,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                priceLabel,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: theme.onLightTileColor,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    CupertinoButton(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      minimumSize: Size.zero,
                      onPressed: () {
                        Navigator.pop(dialogContext);
                        appModel.haptic.light();
                        appModel.restorePurchases();
                      },
                      child: Text(
                        'Restore Purchase',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFFC3C8C2).withValues(alpha: 0.8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, anim1, anim2, child) {
        return FadeTransition(
          opacity: anim1.drive(CurveTween(curve: Curves.easeOut)),
          child: child,
        );
      },
    );
  }

  void _showPendingDialog(BuildContext context, String priceLabel) {
    final theme = appModel.theme;

    showGeneralDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      barrierDismissible: true,
      barrierLabel: '',
      transitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (dialogContext, anim1, anim2) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: GlassPanel(
              borderRadius: 24,
              padding: const EdgeInsets.all(20),
              color: const Color(0x80201F1F),
              animation: anim1,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 300),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: theme.lightTile.withValues(alpha: 0.15),
                      ),
                      child: Icon(
                        Icons.hourglass_top_rounded,
                        color: theme.uiPrimaryColor,
                        size: 26,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Purchase Pending',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFE5E2E1),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Waiting for payment confirmation from the store. If you already completed payment or want to try another method, check status or retry.',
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
                            onPressed: () {
                              Navigator.pop(dialogContext);
                              appModel.haptic.light();
                              appModel.clearPendingPurchase();
                              _showPurchaseDialog(context, priceLabel);
                            },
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
                                'Retry',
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
                              appModel.haptic.light();
                              appModel.restorePurchases();
                            },
                            child: Container(
                              height: 46,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: theme.lightTile,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'Check Status',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: theme.onLightTileColor,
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
      transitionBuilder: (context, anim1, anim2, child) {
        return FadeTransition(
          opacity: anim1.drive(CurveTween(curve: Curves.easeOut)),
          child: child,
        );
      },
    );
  }

  void _showPurchaseSuccessDialog(BuildContext context) {
    final theme = appModel.theme;

    showGeneralDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      barrierDismissible: true,
      barrierLabel: '',
      transitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (dialogContext, anim1, anim2) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: GlassPanel(
              borderRadius: 24,
              padding: const EdgeInsets.all(22),
              color: const Color(0x80201F1F),
              animation: anim1,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 300),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: theme.lightTile.withValues(alpha: 0.2),
                        border: Border.all(
                          color: theme.lightTile.withValues(alpha: 0.5),
                          width: 1.5,
                        ),
                      ),
                      child: Icon(
                        Icons.workspace_premium_rounded,
                        color: theme.uiPrimaryColor,
                        size: 32,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Unlimited Undos Unlocked!',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFE5E2E1),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'All ads are permanently removed and unlimited undos are now active.',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFFC3C8C2),
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: CupertinoButton(
                        padding: EdgeInsets.zero,
                        onPressed: () {
                          appModel.haptic.light();
                          Navigator.of(dialogContext).pop();
                        },
                        child: Container(
                          height: 46,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: theme.lightTile,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            "Let's Play",
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: theme.onLightTileColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, anim1, anim2, child) {
        return ScaleTransition(
          scale: anim1.drive(CurveTween(curve: Curves.easeOutBack)),
          child: FadeTransition(
            opacity: anim1.drive(CurveTween(curve: Curves.easeOut)),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Selector<AppModel, (bool, bool, String, AppTheme)>(
      selector: (_, m) =>
          (m.isAdFree, m.isPurchasePending, m.removeAdsPriceLabel, m.theme),
      builder: (context, data, _) {
        final (isAdFree, isPending, priceLabel, theme) = data;

        final isCurrentRoute = ModalRoute.of(context)?.isCurrent ?? true;

        if (isCurrentRoute) {
          final pendingError = appModel.consumePurchaseError();
          if (pendingError != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (context.mounted) {
                _showToast(
                  context,
                  pendingError,
                  icon: Icons.error_outline_rounded,
                  isError: true,
                );
              }
            });
          } else if (!isAdFree) {
            final pendingInfo = appModel.consumePurchaseInfo();
            if (pendingInfo != null) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (context.mounted) {
                  _showToast(context, pendingInfo);
                }
              });
            }
          }
        }

        if (isAdFree) {
          if (isCurrentRoute && appModel.consumePurchaseSuccess()) {
            appModel.consumePurchaseInfo();
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (context.mounted) {
                appModel.haptic.vibrate();
                _showPurchaseSuccessDialog(context);
              }
            });
          }
          return const SizedBox.shrink();
        }

        final bgTop = theme.background?.colors.first ?? const Color(0xFF0A0F0C);
        final isDarkBg =
            ThemeData.estimateBrightnessForColor(bgTop) == Brightness.dark;
        final defaultColor = isDarkBg
            ? const Color(0xFFC3C8C2)
            : const Color(0xFF313030);

        return Tooltip(
          message: isPending ? 'Purchase Pending' : 'Unlimited Undos Pack',
          child: CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: () {
              appModel.haptic.light();
              if (isPending) {
                _showPendingDialog(context, priceLabel);
              } else {
                _showPurchaseDialog(context, priceLabel);
              }
            },
            child: isPending
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      valueColor: AlwaysStoppedAnimation<Color>(defaultColor),
                    ),
                  )
                : Icon(
                    Icons.workspace_premium_rounded,
                    color: defaultColor,
                    size: 24,
                  ),
          ),
        );
      },
    );
  }
}
