import 'package:material_ui/material_ui.dart';

import '../../../model/app_themes.dart';

class DevSubGroupLabel extends StatelessWidget {
  final String text;

  const DevSubGroupLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: const Color(0xFFC3C8C2).withValues(alpha: 0.78),
      ),
    );
  }
}

class DevActionChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final AppTheme theme;
  final VoidCallback onTap;
  final bool enabled;
  final Color? statusDot;

  const DevActionChip({
    super.key,
    required this.label,
    required this.icon,
    required this.theme,
    required this.onTap,
    this.enabled = true,
    this.statusDot,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: enabled
              ? theme.darkTile.withValues(alpha: 0.28)
              : Colors.white.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: enabled
                ? theme.lightTile.withValues(alpha: 0.25)
                : Colors.white.withValues(alpha: 0.07),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (statusDot != null) ...[
              Container(
                width: 6,
                height: 6,
                margin: const EdgeInsets.only(right: 5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: statusDot,
                ),
              ),
            ] else ...[
              Icon(
                icon,
                size: 14,
                color: enabled
                    ? theme.uiPrimaryColor
                    : const Color(0xFFC3C8C2).withValues(alpha: 0.4),
              ),
              const SizedBox(width: 5),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: enabled
                      ? const Color(0xFFE5E2E1)
                      : const Color(0xFFC3C8C2).withValues(alpha: 0.4),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DevCompactPillChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final AppTheme theme;
  final VoidCallback onTap;
  final bool enabled;

  const DevCompactPillChip({
    super.key,
    required this.label,
    required this.icon,
    required this.theme,
    required this.onTap,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
        decoration: BoxDecoration(
          color: enabled
              ? theme.darkTile.withValues(alpha: 0.3)
              : Colors.white.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: enabled
                ? theme.lightTile.withValues(alpha: 0.28)
                : Colors.white.withValues(alpha: 0.08),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: enabled
                  ? theme.uiPrimaryColor
                  : const Color(0xFFC3C8C2).withValues(alpha: 0.45),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: enabled
                    ? const Color(0xFFE5E2E1)
                    : const Color(0xFFC3C8C2).withValues(alpha: 0.45),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
