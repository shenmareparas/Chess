import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../model/app_model.dart';
import 'custom_numeric_option_dialog.dart';
import 'custom_option_pill.dart';

class TimeLimitPicker extends StatelessWidget {
  final int? selectedTime;
  final Function(int?)? setTime;

  const TimeLimitPicker({Key? key, this.selectedTime, this.setTime})
    : super(key: key);

  void _showCustomTimerDialog(BuildContext context, AppModel appModel) {
    final isCustom =
        selectedTime != null && ![0, 5, 10, 15, 20].contains(selectedTime);
    showCustomNumericOptionDialog(
      context: context,
      appModel: appModel,
      title: 'Custom Timer',
      subtitle: 'Enter custom time limit in minutes (1 - 180)',
      placeholder: 'Minutes',
      initialValue: isCustom ? selectedTime.toString() : '',
      minValue: 1,
      maxValue: 180,
      outOfRangeMessage: 'Time must be between 1 and 180 minutes',
      onConfirm: (val) => setTime?.call(val),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appModel = Provider.of<AppModel>(context, listen: false);
    final theme = appModel.theme;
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

    final List<MapEntry<int, String>> standardOptions = [
      const MapEntry(0, 'None'),
      const MapEntry(5, '5m'),
      const MapEntry(10, '10m'),
      const MapEntry(15, '15m'),
      const MapEntry(20, '20m'),
    ];

    final isCustomSelected =
        selectedTime != null &&
        !standardOptions.map((e) => e.key).contains(selectedTime);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                'TIME LIMIT',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: primaryColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.5,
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
                      _showCustomTimerDialog(context, appModel);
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
                        'Custom (${selectedTime}m)',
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
                  tooltip: 'Custom Time Limit',
                  isSelected: isCustomSelected,
                  primaryColor: primaryColor,
                  accentColor: theme.uiAccentColor,
                  activeBgColor: activeBgColor,
                  inactiveBgColor: trackBgColor,
                  inactiveBorderColor: trackBorderColor,
                  inactiveTextColor: inactiveTextColor,
                  onTap: () {
                    appModel.haptic.light();
                    _showCustomTimerDialog(context, appModel);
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
            children: standardOptions.map((entry) {
              final int value = entry.key;
              final String label = entry.value;
              final bool isSelected = selectedTime == value;

              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    if (setTime != null) {
                      setTime!(value);
                    }
                  },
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
