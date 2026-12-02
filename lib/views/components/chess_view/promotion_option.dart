import 'package:material_ui/material_ui.dart';

import '../../../logic/chess_piece.dart';
import '../../../logic/shared_functions.dart';
import '../../../model/app_model.dart';
import '../../../model/player.dart';

class PromotionOption extends StatefulWidget {
  final AppModel appModel;
  final ChessPieceType promotionType;
  final bool isPreview;

  const PromotionOption(
    this.appModel,
    this.promotionType, {
    this.isPreview = false,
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
    final isPrimary = promotionType == ChessPieceType.queen;
    final isBlack = appModel.turn != Player.player1;
    final colorName = isBlack ? 'black' : 'white';
    final assetPath =
        'assets/images/pieces/${formatPieceTheme(appModel.pieceTheme)}'
        '/${pieceTypeToString(promotionType)}_$colorName.png';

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
          scale: _isPressed ? 0.93 : 1.0,
          duration: const Duration(milliseconds: 90),
          curve: Curves.easeOut,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AspectRatio(
                aspectRatio: 1,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: isPrimary
                          ? [
                              theme.uiActiveBgColor.withValues(alpha: 0.72),
                              theme.uiActiveBgColor.withValues(alpha: 0.28),
                            ]
                          : [
                              Colors.white.withValues(alpha: 0.10),
                              Colors.white.withValues(alpha: 0.03),
                            ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isPrimary
                          ? theme.uiAccentColor.withValues(alpha: 0.55)
                          : theme.lightTile.withValues(alpha: 0.16),
                      width: isPrimary ? 1.5 : 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.22),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(10),
                  child: Container(
                    decoration: isBlack
                        ? BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: theme.lightTile.withValues(alpha: 0.28),
                                blurRadius: 14,
                                spreadRadius: -2,
                              ),
                            ],
                          )
                        : null,
                    child: Image.asset(assetPath, fit: BoxFit.contain),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                pieceName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isPrimary ? FontWeight.w700 : FontWeight.w600,
                  color: isPrimary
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
