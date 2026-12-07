import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../model/app_model.dart';
import '../../../model/app_themes.dart';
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
    final theme = appModel.theme;
    final fToast = FToast()..init(context);
    fToast.removeCustomToast();
    fToast.showToast(
      gravity: ToastGravity.BOTTOM,
      toastDuration: const Duration(milliseconds: 3000),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: GlassPanel(
          borderRadius: 16,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          color: isError ? const Color(0xCC3A1B1B) : const Color(0x90201F1F),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: isError ? const Color(0xFFFC5C5C) : theme.uiPrimaryColor,
                size: 18,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  message,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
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
                            onPressed: () async {
                              Navigator.pop(dialogContext);
                              appModel.haptic.light();
                              final success = await appModel.buyRemoveAds();
                              if (!success &&
                                  !appModel.isAdFree &&
                                  context.mounted) {
                                final errorMsg =
                                    appModel.consumePurchaseError();
                                _showToast(
                                  context,
                                  errorMsg ??
                                      'Purchase unavailable or canceled.',
                                  icon: Icons.error_outline_rounded,
                                  isError: true,
                                );
                              }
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
        }

        if (isAdFree) {
          if (appModel.consumePurchaseSuccess()) {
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
        final defaultColor =
            isDarkBg ? const Color(0xFFC3C8C2) : const Color(0xFF313030);

        return Tooltip(
          message: 'Unlimited Undos Pack',
          child: CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: isPending
                ? null
                : () {
                    appModel.haptic.light();
                    _showPurchaseDialog(context, priceLabel);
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
