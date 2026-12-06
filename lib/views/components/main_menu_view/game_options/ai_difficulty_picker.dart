import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../model/app_model.dart';
import '../../../../model/app_themes.dart';
import 'custom_numeric_option_dialog.dart';
import 'custom_option_pill.dart';

class AIDifficultyPicker extends StatelessWidget {
  final int aiDifficulty;
  final int? customAiElo;
  final Function(int?) setFunc;
  final void Function(int) onCustomEloSelected;

  const AIDifficultyPicker(
    this.aiDifficulty,
    this.setFunc, {
    required this.customAiElo,
    required this.onCustomEloSelected,
    Key? key,
  }) : super(key: key);

  String _getDifficultyTier(int level, int? customElo) {
    if (customElo != null) {
      return 'Custom ($customElo ELO)';
    }
    switch (level) {
      case 1:
        return 'Beginner (400 ELO)';
      case 2:
        return 'Casual (800 ELO)';
      case 3:
        return 'Novice (1000 ELO)';
      case 4:
        return 'Intermediate (1200 ELO)';
      case 5:
        return 'Advanced (1600 ELO)';
      case 6:
        return 'Master (2000 ELO)';
      default:
        return 'Intermediate (1200 ELO)';
    }
  }

  void _showCustomEloDialog(BuildContext context) {
    final appModel = Provider.of<AppModel>(context, listen: false);
    showCustomNumericOptionDialog(
      context: context,
      appModel: appModel,
      title: 'Custom AI Difficulty',
      subtitle: 'Enter target Stockfish ELO rating (400 - 3000)',
      placeholder: 'ELO (400 - 3000)',
      initialValue: (customAiElo ?? AppModel.getDifficultyElo(aiDifficulty))
          .toString(),
      minValue: 400,
      maxValue: 3000,
      outOfRangeMessage: 'ELO must be between 400 and 3000',
      onConfirm: onCustomEloSelected,
    );
  }

  @override
  Widget build(BuildContext context) {
    final appModel = Provider.of<AppModel>(context, listen: false);
    final theme = context.select<AppModel, AppTheme>((m) => m.theme);
    final primaryColor = theme.uiPrimaryColor;
    final activeBgColor = theme.uiActiveBgColor;
    final badgeColor = theme.uiAccentColor;
    final badgeBgColor = theme.uiAccentColor.withValues(alpha: 0.14);

    final bgTop = theme.background?.colors.first ?? const Color(0xFF0A0F0C);
    final isDarkBg =
        ThemeData.estimateBrightnessForColor(bgTop) == Brightness.dark;

    final trackBgColor = isDarkBg
        ? const Color(0x660E0E0E)
        : const Color(0x1A000000);
    final trackBorderColor = isDarkBg
        ? const Color(0x14FFFFFF)
        : const Color(0x1F000000);
    final inactiveTextColor = isDarkBg
        ? const Color(0x99C3C8C2)
        : const Color(0x99313030);

    final bool isCustomSelected = customAiElo != null;
    final String tierLabel = _getDifficultyTier(aiDifficulty, customAiElo);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header with title, tier badge, and icon-only Custom button
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                'AI DIFFICULTY',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: primaryColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.1,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Flexible(
              flex: 2,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: GestureDetector(
                      onTap: isCustomSelected
                          ? () {
                              appModel.haptic.light();
                              _showCustomEloDialog(context);
                            }
                          : null,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: badgeBgColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            tierLabel,
                            maxLines: 1,
                            style: TextStyle(
                              color: badgeColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  CustomOptionPill(
                    tooltip: 'Custom AI Difficulty',
                    isSelected: isCustomSelected,
                    primaryColor: primaryColor,
                    accentColor: badgeColor,
                    activeBgColor: activeBgColor,
                    inactiveBgColor: trackBgColor,
                    inactiveBorderColor: trackBorderColor,
                    inactiveTextColor: inactiveTextColor,
                    onTap: () {
                      appModel.haptic.light();
                      _showCustomEloDialog(context);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Selection Row (1-6)
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: trackBgColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: trackBorderColor, width: 1),
          ),
          child: Row(
            children: List.generate(6, (index) {
              final level = index + 1;
              final isSelected = !isCustomSelected && aiDifficulty == level;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setFunc(level),
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected ? activeBgColor : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '$level',
                      style: TextStyle(
                        color: isSelected ? primaryColor : inactiveTextColor,
                        fontSize: 14,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}
