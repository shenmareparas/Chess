import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../model/app_model.dart';
import '../../../../model/app_themes.dart';
import '../../shared/glass_panel.dart';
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
    final primaryColor = appModel.theme.uiPrimaryColor;
    final TextEditingController controller = TextEditingController(
      text: (customAiElo ?? AppModel.getDifficultyElo(aiDifficulty)).toString(),
    );
    String? errorMessage;

    showGeneralDialog(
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
              child: Container(
                constraints: const BoxConstraints(maxWidth: 300),
                child: StatefulBuilder(
                  builder: (context, setState) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Custom AI Difficulty',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFE5E2E1),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Enter target Stockfish ELO rating (400 - 3000)',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFFC3C8C2),
                            height: 1.4,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        CupertinoTextField(
                          controller: controller,
                          keyboardType: TextInputType.number,
                          autofocus: true,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                          ),
                          cursorColor: primaryColor,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: errorMessage != null
                                  ? Colors.redAccent
                                  : Colors.white.withValues(alpha: 0.1),
                              width: 1,
                            ),
                          ),
                          placeholder: 'ELO (400 - 3000)',
                          placeholderStyle: const TextStyle(
                            color: Colors.grey,
                            fontSize: 16,
                          ),
                          onChanged: (_) {
                            if (errorMessage != null) {
                              setState(() {
                                errorMessage = null;
                              });
                            }
                          },
                        ),
                        if (errorMessage != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            errorMessage!,
                            style: const TextStyle(
                              color: Colors.redAccent,
                              fontSize: 12,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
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
                                      color: Colors.white.withValues(
                                        alpha: 0.1,
                                      ),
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
                                  final int? val = int.tryParse(
                                    controller.text.trim(),
                                  );
                                  if (val == null) {
                                    setState(() {
                                      errorMessage =
                                          'Please enter a valid number';
                                    });
                                  } else if (val < 400 || val > 3000) {
                                    setState(() {
                                      errorMessage =
                                          'ELO must be between 400 and 3000';
                                    });
                                  } else {
                                    onCustomEloSelected(val);
                                    Navigator.pop(dialogContext);
                                  }
                                },
                                child: Container(
                                  height: 46,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF5F5F0),
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Colors.black26,
                                        blurRadius: 4,
                                        offset: Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: const Text(
                                    'Set',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    ).then((_) => controller.dispose());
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

    final trackBgColor =
        isDarkBg ? const Color(0x660E0E0E) : const Color(0x1A000000);
    final trackBorderColor =
        isDarkBg ? const Color(0x14FFFFFF) : const Color(0x1F000000);
    final inactiveTextColor =
        isDarkBg ? const Color(0x99C3C8C2) : const Color(0x99313030);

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
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w500,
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
