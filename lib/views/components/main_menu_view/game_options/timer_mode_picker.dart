import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../model/app_model.dart';
import '../../../../model/app_themes.dart';
import '../../shared/glass_panel.dart';

class TimerModePicker extends StatelessWidget {
  final String selectedMode;
  final Function(String) setFunc;

  const TimerModePicker(this.selectedMode, this.setFunc, {Key? key})
      : super(key: key);

  void _showTimerTypeInfoDialog(BuildContext context) {
    final theme = context.read<AppModel>().theme;
    final primaryColor = theme.lightTile;
    String currentMode = selectedMode;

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
                child: StatefulBuilder(
                  builder: (dialogContext, setState) {
                    void selectMode(String mode) {
                      if (currentMode == mode) return;
                      setFunc(mode);
                      setState(() => currentMode = mode);
                    }

                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: primaryColor.withValues(alpha: 0.15),
                            ),
                            child: Icon(
                              Icons.timer_outlined,
                              color: primaryColor,
                              size: 26,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Timer Types',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFE5E2E1),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 14),
                        _TimerTypeCard(
                          icon: Icons.add_alarm_rounded,
                          title: 'Increment (Fischer)',
                          description:
                              'Adds bonus seconds after each move. Unused time carries over and can grow past your starting clock.',
                          accentColor: primaryColor,
                          activeBgColor: theme.darkTile.withValues(alpha: 0.25),
                          isSelected: currentMode == 'increment',
                          onTap: () => selectMode('increment'),
                        ),
                        const SizedBox(height: 10),
                        _TimerTypeCard(
                          icon: Icons.hourglass_top_rounded,
                          title: 'Simple Delay (USCF)',
                          description:
                              'Holds your main clock for the delay period at the start of each turn. Unused delay does not carry over.',
                          accentColor: primaryColor,
                          activeBgColor: theme.darkTile.withValues(alpha: 0.25),
                          isSelected: currentMode == 'delay',
                          onTap: () => selectMode('delay'),
                        ),
                        const SizedBox(height: 20),
                        CupertinoButton(
                          padding: EdgeInsets.zero,
                          onPressed: () => Navigator.of(dialogContext).pop(),
                          child: Container(
                            width: double.infinity,
                            height: 46,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF5F5F0),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x33000000),
                                  blurRadius: 6,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Text(
                              'Got It',
                              style: TextStyle(
                                color: Color(0xFF1E211F),
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ),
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
      transitionBuilder: (context, anim1, anim2, child) {
        return Transform.scale(
          scale: 0.95 + 0.05 * anim1.value,
          child: FadeTransition(opacity: anim1, child: child),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.select<AppModel, AppTheme>((m) => m.theme);
    final primaryColor = theme.lightTile;
    final activeBgColor = theme.darkTile.withValues(alpha: 0.4);

    final bgTop = theme.background?.colors.first ?? const Color(0xFF0A0F0C);
    final isDarkBg =
        ThemeData.estimateBrightnessForColor(bgTop) == Brightness.dark;

    final trackBgColor =
        isDarkBg ? const Color(0x660E0E0E) : const Color(0x1A000000);
    final trackBorderColor =
        isDarkBg ? const Color(0x14FFFFFF) : const Color(0x1F000000);
    final inactiveTextColor =
        isDarkBg ? const Color(0x99C3C8C2) : const Color(0x99313030);

    final List<MapEntry<String, String>> options = [
      const MapEntry('increment', 'Increment (Fischer)'),
      const MapEntry('delay', 'Simple Delay (USCF)'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'TIMER TYPE',
              style: TextStyle(
                color: primaryColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.5,
              ),
            ),
            Tooltip(
              message: 'Timer Types Info',
              child: CupertinoButton(
                padding: EdgeInsets.zero,
                minimumSize: const Size(28, 28),
                onPressed: () {
                  context.read<AppModel>().haptic.light();
                  _showTimerTypeInfoDialog(context);
                },
                child: Icon(
                  Icons.help_outline_rounded,
                  color: primaryColor.withValues(alpha: 0.8),
                  size: 18,
                ),
              ),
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
              final String value = entry.key;
              final String label = entry.value;
              final bool isSelected = selectedMode == value;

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
                    child: Text(
                      label,
                      style: TextStyle(
                        color: isSelected ? primaryColor : inactiveTextColor,
                        fontSize: 12,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w500,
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

class _TimerTypeCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color accentColor;
  final Color activeBgColor;
  final bool isSelected;
  final VoidCallback onTap;

  const _TimerTypeCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.accentColor,
    required this.activeBgColor,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color:
              isSelected ? activeBgColor : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? accentColor.withValues(alpha: 0.4)
                : Colors.white.withValues(alpha: 0.08),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: accentColor,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFE5E2E1),
                    ),
                  ),
                ),
                if (isSelected)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'ACTIVE',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: accentColor,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              description,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFFC3C8C2),
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
