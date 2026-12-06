import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../model/app_model.dart';
import '../../shared/glass_panel.dart';

/// Displays a glassmorphic numeric input dialog for custom game options
/// (AI ELO, time limit, timer increment) with range validation.
Future<void> showCustomNumericOptionDialog({
  required BuildContext context,
  required AppModel appModel,
  required String title,
  required String subtitle,
  required String placeholder,
  required String initialValue,
  required int minValue,
  required int maxValue,
  required String outOfRangeMessage,
  required void Function(int value) onConfirm,
}) {
  final primaryColor = appModel.theme.uiPrimaryColor;
  final controller = TextEditingController(text: initialValue);
  String? errorMessage;

  return showGeneralDialog<void>(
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
                builder: (context, setState) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFE5E2E1),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        subtitle,
                        style: const TextStyle(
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
                        placeholder: placeholder,
                        placeholderStyle: const TextStyle(
                          color: Colors.grey,
                          fontSize: 16,
                        ),
                        onChanged: (_) {
                          if (errorMessage != null) {
                            setState(() => errorMessage = null);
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
                                    color: Colors.white.withValues(alpha: 0.1),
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
                                final val = int.tryParse(
                                  controller.text.trim(),
                                );
                                if (val == null) {
                                  setState(() {
                                    errorMessage =
                                        'Please enter a valid number';
                                  });
                                } else if (val < minValue || val > maxValue) {
                                  setState(() {
                                    errorMessage = outOfRangeMessage;
                                  });
                                } else {
                                  onConfirm(val);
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
