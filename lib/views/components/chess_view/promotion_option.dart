import 'package:material_ui/material_ui.dart';

import '../../../logic/chess_piece.dart';
import '../../../logic/shared_functions.dart';
import '../../../model/app_model.dart';
import '../../../model/player.dart';
import '../shared/tinted_piece_image.dart';

class PromotionOption extends StatefulWidget {
  final AppModel appModel;
  final ChessPieceType promotionType;
  final bool isPreview;
  final Player? previewTurn;

  const PromotionOption(
    this.appModel,
    this.promotionType, {
    this.isPreview = false,
    this.previewTurn,
    super.key,
  });

  @override
  State<PromotionOption> createState() => _PromotionOptionState();
}

class _PromotionOptionState extends State<PromotionOption> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final appModel = widget.appModel;
    final theme = appModel.theme;
    final promotionType = widget.promotionType;
    final pieceName = _getPieceName(promotionType);
    final isBlack = (widget.previewTurn ?? appModel.turn) != Player.player1;

    return Semantics(
      button: true,
      label: 'Promote to $pieceName',
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        onTap: () {
          appModel.haptic.light();
          if (!widget.isPreview) {
            appModel.promote(promotionType);
            appModel.update();
          }
          Navigator.pop(context);
        },
        child: AnimatedScale(
          scale: _isPressed ? 0.90 : 1.0,
          duration: const Duration(milliseconds: 90),
          curve: Curves.easeOut,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AspectRatio(
                aspectRatio: 1,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 90),
                  curve: Curves.easeOut,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: _isPressed
                          ? [
                              theme.uiActiveBgColor.withValues(alpha: 0.78),
                              theme.uiActiveBgColor.withValues(alpha: 0.25),
                            ]
                          : [
                              Colors.white.withValues(alpha: 0.13),
                              Colors.white.withValues(alpha: 0.03),
                            ],
                    ),
                    border: Border.all(
                      color: _isPressed
                          ? theme.uiAccentColor.withValues(alpha: 0.65)
                          : Colors.white.withValues(alpha: 0.14),
                      width: _isPressed ? 1.5 : 1,
                    ),
                    boxShadow: _isPressed
                        ? [
                            BoxShadow(
                              color: theme.uiAccentColor.withValues(
                                alpha: 0.24,
                              ),
                              blurRadius: 12,
                              spreadRadius: -2,
                            ),
                          ]
                        : null,
                  ),
                  padding: const EdgeInsets.all(10),
                  child: Container(
                    decoration: isBlack
                        ? BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: theme.lightTile.withValues(alpha: 0.30),
                                blurRadius: 14,
                                spreadRadius: -2,
                              ),
                            ],
                          )
                        : null,
                    child: TintedPieceImage(
                      pieceStyle: appModel.pieceStyle,
                      pieceName: pieceTypeToString(promotionType),
                      isWhite: !isBlack,
                      colorTheme: appModel.pieceColorTheme,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                pieceName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: _isPressed ? FontWeight.w700 : FontWeight.w500,
                  color: _isPressed
                      ? theme.uiPrimaryColor
                      : const Color(0xFFD5D8D4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getPieceName(ChessPieceType type) {
    switch (type) {
      case ChessPieceType.queen:
        return 'Queen';
      case ChessPieceType.rook:
        return 'Rook';
      case ChessPieceType.bishop:
        return 'Bishop';
      case ChessPieceType.knight:
        return 'Knight';
      default:
        return '';
    }
  }
}
