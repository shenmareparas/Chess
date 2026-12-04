import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../shared/glass_panel.dart';

class RoundedIconButton extends StatelessWidget {
  final IconData icon;
  final void Function()? onPressed;

  const RoundedIconButton(this.icon, {this.onPressed});

  @override
  Widget build(BuildContext context) {
    final isEnabled = onPressed != null;
    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: onPressed,
      child: GlassPanel(
        padding: EdgeInsets.zero,
        borderRadius: 14,
        child: SizedBox(
          width: double.infinity,
          height: 56,
          child: Icon(
            icon,
            color: const Color(0xffffffff)
                .withValues(alpha: isEnabled ? 1.0 : 0.3),
            size: 22,
          ),
        ),
      ),
    );
  }
}
