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
  final Player? previewTurn;

  const PromotionDialog(
    this.appModel, {
    this.animation,
    this.canPop = false,
    this.previewTurn,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final theme = appModel.theme;
    final isWhite = (previewTurn ?? appModel.turn) == Player.player1;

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
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                color: const Color(0x80201F1F),
                animation: animation,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 340),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        isWhite ? 'Promote White Pawn' : 'Promote Black Pawn',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.3,
                          color: theme.uiPrimaryColor,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          for (int i = 0; i < PROMOTIONS.length; i++) ...[
                            if (i > 0) const SizedBox(width: 10),
                            Expanded(
                              child: PromotionOption(
                                appModel,
                                PROMOTIONS[i],
                                isPreview: canPop,
                                previewTurn: previewTurn,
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
