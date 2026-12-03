import 'package:material_ui/material_ui.dart';

import '../../../model/app_themes.dart';

class DevMetricCard extends StatelessWidget {
  final String label;
  final String value;
  final String detail;
  final Color? dotColor;

  const DevMetricCard({
    super.key,
    required this.label,
    required this.value,
    required this.detail,
    this.dotColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (dotColor != null) ...[
                Container(
                  width: 6,
                  height: 6,
                  margin: const EdgeInsets.only(right: 5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: dotColor,
                  ),
                ),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: const Color(0xFFC3C8C2).withValues(alpha: 0.65),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFFE5E2E1),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            detail,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              color: const Color(0xFFC3C8C2).withValues(alpha: 0.72),
            ),
          ),
        ],
      ),
    );
  }
}

class DevFenClipboardBar extends StatelessWidget {
  final String fen;
  final bool inGame;
  final bool hasMoves;
  final AppTheme theme;
  final VoidCallback onCopyFen;
  final VoidCallback onCopyMoves;

  const DevFenClipboardBar({
    super.key,
    required this.fen,
    required this.inGame,
    required this.hasMoves,
    required this.theme,
    required this.onCopyFen,
    required this.onCopyMoves,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            fen,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.5,
              fontFamily: 'monospace',
              color: inGame
                  ? theme.uiPrimaryColor
                  : const Color(0xFFC3C8C2).withValues(alpha: 0.55),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: DevActionChip(
                  label: 'Copy FEN',
                  icon: Icons.copy_rounded,
                  theme: theme,
                  enabled: inGame,
                  onTap: onCopyFen,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DevActionChip(
                  label: 'Copy Moves',
                  icon: Icons.format_list_numbered_rounded,
                  theme: theme,
                  enabled: hasMoves,
                  onTap: onCopyMoves,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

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
