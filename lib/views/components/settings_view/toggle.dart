import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../model/app_model.dart';

class Toggle extends StatelessWidget {
  final String label;
  final String? subtitle;
  final bool? toggle;
  final Function(bool)? setFunc;
  final IconData icon;
  final bool enabled;

  const Toggle(
    this.label, {
    Key? key,
    required this.icon,
    this.subtitle,
    this.toggle,
    this.setFunc,
    this.enabled = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final appModel = Provider.of<AppModel>(context, listen: false);
    final theme = appModel.theme;
    final isActive = toggle ?? false;
    final opacity = enabled ? 1.0 : 0.4;

    return GestureDetector(
      onTap: enabled && setFunc != null ? () => setFunc!(!isActive) : null,
      behavior: HitTestBehavior.opaque,
      child: Opacity(
        opacity: opacity,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: isActive
                    ? theme.uiPrimaryColor
                    : const Color(0xFFC3C8C2).withValues(alpha: 0.6),
                size: 24,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFFE5E2E1),
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        subtitle!,
                        style: TextStyle(
                          fontSize: 12,
                          color: const Color(0xFFC3C8C2).withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Switch.adaptive(
                value: isActive,
                activeThumbColor: theme.lightTile,
                activeTrackColor: theme.lightTile.withValues(alpha: 0.5),
                inactiveTrackColor: const Color(0xFF353534),
                onChanged: enabled ? setFunc : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
