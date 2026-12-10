import 'package:fluttertoast/fluttertoast.dart';
import 'package:material_ui/material_ui.dart';

import '../../../model/app_themes.dart';
import 'glass_panel.dart';

/// Displays a floating glassmorphic toast at the bottom of the screen and returns
/// the [FToast] instance so callers can cancel it on dispose if needed.
FToast showAppToast(
  BuildContext context, {
  required AppTheme theme,
  required String message,
  IconData icon = Icons.info_outline_rounded,
  bool isError = false,
}) {
  final fToast = FToast()..init(context);
  fToast.removeCustomToast();
  fToast.showToast(
    gravity: ToastGravity.BOTTOM,
    toastDuration: const Duration(milliseconds: 3000),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: GlassPanel(
        borderRadius: 16,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        color: isError ? const Color(0xCC3A1B1B) : const Color(0x90201F1F),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isError ? const Color(0xFFFC5C5C) : theme.uiPrimaryColor,
              size: 18,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                message,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFE5E2E1),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
  return fToast;
}
