import 'package:material_ui/material_ui.dart';

import '../../../logic/chess_constants.dart';
import '../../../model/app_model.dart';
import '../../../model/player.dart';
import '../shared/glass_panel.dart';
import 'promotion_option.dart';

class PromotionDialog extends StatelessWidget {
  final AppModel appModel;
  final Animation<double>? animation;
  final bool canPop;

  const PromotionDialog(
    this.appModel, {
    this.animation,
    this.canPop = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final theme = appModel.theme;
    final isWhite = appModel.turn == Player.player1;

    return PopScope(
      canPop: canPop,
      child: Center(
        child: RotatedBox(
          quarterTurns: !canPop && appModel.isPieceRotated ? 2 : 0,
          child: Material(
            color: Colors.transparent,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: GlassPanel(
                borderRadius: 24,
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
                color: const Color(0x80201F1F),
                animation: animation,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 348),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: theme.uiActiveBgColor.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: theme.uiAccentColor.withValues(alpha: 0.35),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isWhite
                                    ? const Color(0xFFF3F4F6)
                                    : const Color(0xFF1F2937),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.65),
                                  width: 1,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              isWhite ? 'WHITE PAWN' : 'BLACK PAWN',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.0,
                                color: theme.uiPrimaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Pawn Promotion',
                        style: TextStyle(
                          fontSize: 21,
                          color: Color(0xFFE5E2E1),
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.2,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Choose a piece to replace your pawn',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFFC3C8C2),
                          height: 1.35,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          for (int i = 0; i < PROMOTIONS.length; i++) ...[
                            if (i > 0) const SizedBox(width: 8),
                            Expanded(
                              child: PromotionOption(
                                appModel,
                                PROMOTIONS[i],
                                isPreview: canPop,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
