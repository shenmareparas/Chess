import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../model/app_model.dart';
import '../../../model/app_themes.dart';
import '../shared/glass_panel.dart';
import 'toggle.dart';

enum TwoPlayerOrientationMode { fixed, rotateBoard, flipPieces, flipOpponent }

class OrientationModePicker extends StatelessWidget {
  final AppModel appModel;

  const OrientationModePicker(this.appModel, {Key? key}) : super(key: key);

  TwoPlayerOrientationMode _currentMode(
    bool enableRotation,
    bool enablePieceRotation,
    bool flipOpponentPieces,
  ) {
    if (enableRotation) return TwoPlayerOrientationMode.rotateBoard;
    if (enablePieceRotation) return TwoPlayerOrientationMode.flipPieces;
    if (flipOpponentPieces) return TwoPlayerOrientationMode.flipOpponent;
    return TwoPlayerOrientationMode.fixed;
  }

  void _selectMode(TwoPlayerOrientationMode mode) {
    appModel.haptic.selection();
    switch (mode) {
      case TwoPlayerOrientationMode.fixed:
        if (appModel.enableRotation) appModel.setEnableRotation(false);
        if (appModel.enablePieceRotation) {
          appModel.setEnablePieceRotation(false);
        }
        if (appModel.flipOpponentPieces) {
          appModel.setFlipOpponentPieces(false);
        }
        break;
      case TwoPlayerOrientationMode.rotateBoard:
        appModel.setEnableRotation(true);
        break;
      case TwoPlayerOrientationMode.flipPieces:
        appModel.setEnablePieceRotation(true);
        break;
      case TwoPlayerOrientationMode.flipOpponent:
        appModel.setFlipOpponentPieces(true);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    const dividerColor = Color(0x1A424843);

    return Selector<AppModel, (bool, bool, bool, bool, AppTheme)>(
      selector: (_, m) => (
        m.enableRotation,
        m.enablePieceRotation,
        m.flipOpponentPieces,
        m.enableRotationAnimation,
        m.theme,
      ),
      builder: (context, data, _) {
        final (
          enableRotation,
          enablePieceRotation,
          flipOpponentPieces,
          enableRotationAnimation,
          theme,
        ) = data;

        final activeMode = _currentMode(
          enableRotation,
          enablePieceRotation,
          flipOpponentPieces,
        );

        final primaryColor = theme.uiPrimaryColor;
        final activeBgColor = theme.uiActiveBgColor;
        final bgTop = theme.background?.colors.first ?? const Color(0xFF0A0F0C);
        final isDarkBg =
            ThemeData.estimateBrightnessForColor(bgTop) == Brightness.dark;

        final cardBgColor = isDarkBg
            ? const Color(0x4D0E0E0E)
            : const Color(0x14000000);
        final cardBorderColor = isDarkBg
            ? const Color(0x14FFFFFF)
            : const Color(0x1A000000);
        final inactiveTextColor = isDarkBg
            ? const Color(0xFFC3C8C2)
            : const Color(0xFF313030);

        return GlassPanel(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _OrientationCard(
                            title: 'Fixed',
                            subtitle: 'Both sides upright',
                            isSelected:
                                activeMode == TwoPlayerOrientationMode.fixed,
                            primaryColor: primaryColor,
                            activeBgColor: activeBgColor,
                            cardBgColor: cardBgColor,
                            cardBorderColor: cardBorderColor,
                            inactiveTextColor: inactiveTextColor,
                            badge: _DualArrowBadge(
                              topDown: false,
                              color:
                                  activeMode == TwoPlayerOrientationMode.fixed
                                  ? primaryColor
                                  : inactiveTextColor.withValues(alpha: 0.7),
                            ),
                            onTap: () =>
                                _selectMode(TwoPlayerOrientationMode.fixed),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _OrientationCard(
                            title: 'Rotate Board',
                            subtitle: 'Board spins on turn',
                            isSelected:
                                activeMode ==
                                TwoPlayerOrientationMode.rotateBoard,
                            primaryColor: primaryColor,
                            activeBgColor: activeBgColor,
                            cardBgColor: cardBgColor,
                            cardBorderColor: cardBorderColor,
                            inactiveTextColor: inactiveTextColor,
                            badge: Icon(
                              Icons.sync_rounded,
                              size: 20,
                              color:
                                  activeMode ==
                                      TwoPlayerOrientationMode.rotateBoard
                                  ? primaryColor
                                  : inactiveTextColor.withValues(alpha: 0.7),
                            ),
                            onTap: () => _selectMode(
                              TwoPlayerOrientationMode.rotateBoard,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _OrientationCard(
                            title: 'Flip Pieces',
                            subtitle: 'All face active turn',
                            isSelected:
                                activeMode ==
                                TwoPlayerOrientationMode.flipPieces,
                            primaryColor: primaryColor,
                            activeBgColor: activeBgColor,
                            cardBgColor: cardBgColor,
                            cardBorderColor: cardBorderColor,
                            inactiveTextColor: inactiveTextColor,
                            badge: Icon(
                              Icons.swap_vert_rounded,
                              size: 22,
                              color:
                                  activeMode ==
                                      TwoPlayerOrientationMode.flipPieces
                                  ? primaryColor
                                  : inactiveTextColor.withValues(alpha: 0.7),
                            ),
                            onTap: () => _selectMode(
                              TwoPlayerOrientationMode.flipPieces,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _OrientationCard(
                            title: 'Flip Opponent',
                            subtitle: 'Tabletop face-to-face',
                            isSelected:
                                activeMode ==
                                TwoPlayerOrientationMode.flipOpponent,
                            primaryColor: primaryColor,
                            activeBgColor: activeBgColor,
                            cardBgColor: cardBgColor,
                            cardBorderColor: cardBorderColor,
                            inactiveTextColor: inactiveTextColor,
                            badge: _DualArrowBadge(
                              topDown: true,
                              color:
                                  activeMode ==
                                      TwoPlayerOrientationMode.flipOpponent
                                  ? primaryColor
                                  : inactiveTextColor.withValues(alpha: 0.7),
                            ),
                            onTap: () => _selectMode(
                              TwoPlayerOrientationMode.flipOpponent,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: dividerColor, thickness: 1),
              Toggle(
                'Rotation Animation',
                subtitle: 'Smoothly animate board rotation',
                icon: Icons.animation_rounded,
                toggle: enableRotation ? enableRotationAnimation : false,
                setFunc: appModel.setEnableRotationAnimation,
                enabled: enableRotation,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _OrientationCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool isSelected;
  final Color primaryColor;
  final Color activeBgColor;
  final Color cardBgColor;
  final Color cardBorderColor;
  final Color inactiveTextColor;
  final Widget badge;
  final VoidCallback onTap;

  const _OrientationCard({
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.primaryColor,
    required this.activeBgColor,
    required this.cardBgColor,
    required this.cardBorderColor,
    required this.inactiveTextColor,
    required this.badge,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? activeBgColor : cardBgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? primaryColor.withValues(alpha: 0.55)
                : cardBorderColor,
            width: isSelected ? 1.2 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected
                    ? primaryColor.withValues(alpha: 0.16)
                    : Colors.white.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(9),
              ),
              child: badge,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w600,
                      color: isSelected ? primaryColor : inactiveTextColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: inactiveTextColor.withValues(
                        alpha: isSelected ? 0.85 : 0.6,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DualArrowBadge extends StatelessWidget {
  final bool topDown;
  final Color color;

  const _DualArrowBadge({required this.topDown, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          topDown
              ? Icons.keyboard_arrow_down_rounded
              : Icons.keyboard_arrow_up_rounded,
          size: 14,
          color: color.withValues(alpha: topDown ? 0.85 : 0.9),
        ),
        Icon(Icons.keyboard_arrow_up_rounded, size: 14, color: color),
      ],
    );
  }
}
