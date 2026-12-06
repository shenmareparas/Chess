import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../model/app_model.dart';
import '../../../../model/app_themes.dart';
import 'custom_numeric_option_dialog.dart';
import 'custom_option_pill.dart';

class TimerIncrementPicker extends StatelessWidget {
  final int selectedIncrement;
  final Function(int) setFunc;

  const TimerIncrementPicker(this.selectedIncrement, this.setFunc, {Key? key})
    : super(key: key);

  void _showCustomIncrementDialog(BuildContext context, AppModel appModel) {
    showCustomNumericOptionDialog(
      context: context,
      appModel: appModel,
      title: 'Custom Increment',
      subtitle: 'Enter custom increment in seconds (1 - 30)',
      placeholder: 'Seconds',
      initialValue: selectedIncrement > 0 ? selectedIncrement.toString() : '',
      minValue: 1,
      maxValue: 30,
      outOfRangeMessage: 'Increment must be between 1 and 30 seconds',
      onConfirm: (val) => setFunc(val),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appModel = Provider.of<AppModel>(context, listen: false);
    final theme = context.select<AppModel, AppTheme>((m) => m.theme);
    final primaryColor = theme.uiPrimaryColor;
    final activeBgColor = theme.uiActiveBgColor;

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

    final List<MapEntry<int, String>> options = [
      const MapEntry(0, 'None'),
      const MapEntry(3, '3s'),
      const MapEntry(5, '5s'),
      const MapEntry(7, '7s'),
      const MapEntry(10, '10s'),
    ];

    final isCustomSelected = !options.any((e) => e.key == selectedIncrement);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                'INCREMENT',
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
            const SizedBox(width: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isCustomSelected) ...[
                  GestureDetector(
                    onTap: () {
                      appModel.haptic.light();
                      _showCustomIncrementDialog(context, appModel);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: theme.uiAccentColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'Custom (${selectedIncrement}s)',
                        style: TextStyle(
                          color: theme.uiAccentColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                CustomOptionPill(
                  tooltip: 'Custom Increment',
                  isSelected: isCustomSelected,
                  primaryColor: primaryColor,
                  accentColor: theme.uiAccentColor,
                  activeBgColor: activeBgColor,
                  inactiveBgColor: trackBgColor,
                  inactiveBorderColor: trackBorderColor,
                  inactiveTextColor: inactiveTextColor,
                  onTap: () {
                    appModel.haptic.light();
                    _showCustomIncrementDialog(context, appModel);
                  },
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: trackBgColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: trackBorderColor, width: 1),
          ),
          child: Row(
            children: options.map((entry) {
              final int value = entry.key;
              final String label = entry.value;
              final bool isSelected = selectedIncrement == value;

              return Expanded(
                child: GestureDetector(
                  onTap: () => setFunc(value),
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected ? activeBgColor : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        maxLines: 1,
                        style: TextStyle(
                          color: isSelected ? primaryColor : inactiveTextColor,
                          fontSize: 12,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
