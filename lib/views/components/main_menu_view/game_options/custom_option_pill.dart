import 'package:material_ui/material_ui.dart';

/// Compact icon-only capsule button used in option picker headers for custom values.
class CustomOptionPill extends StatelessWidget {
  final String tooltip;
  final bool isSelected;
  final Color primaryColor;
  final Color accentColor;
  final Color activeBgColor;
  final Color inactiveBgColor;
  final Color inactiveBorderColor;
  final Color inactiveTextColor;
  final VoidCallback onTap;

  const CustomOptionPill({
    super.key,
    required this.tooltip,
    required this.isSelected,
    required this.primaryColor,
    required this.accentColor,
    required this.activeBgColor,
    required this.inactiveBgColor,
    required this.inactiveBorderColor,
    required this.inactiveTextColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: isSelected
                ? activeBgColor.withValues(alpha: 0.75)
                : inactiveBgColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected
                  ? accentColor.withValues(alpha: 0.55)
                  : inactiveBorderColor,
              width: 1,
            ),
          ),
          child: Icon(
            Icons.tune_rounded,
            size: 14,
            color: isSelected ? primaryColor : inactiveTextColor,
          ),
        ),
      ),
    );
  }
}
