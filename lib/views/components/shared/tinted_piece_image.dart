import 'package:flutter/widgets.dart';

import '../../../logic/shared_functions.dart';
import '../../../model/piece_color_themes.dart';

/// Renders a chess piece from its `*_white.png` base asset with a
/// [PieceColorTheme] tint applied via [BlendMode.modulate].
class TintedPieceImage extends StatelessWidget {
  final String pieceStyle;
  final String pieceName;
  final bool isWhite;
  final PieceColorTheme colorTheme;
  final double? width;
  final double? height;
  final BoxFit fit;

  const TintedPieceImage({
    super.key,
    required this.pieceStyle,
    required this.pieceName,
    required this.isWhite,
    required this.colorTheme,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
  });

  @override
  Widget build(BuildContext context) {
    final formattedStyle = formatPieceStyle(pieceStyle);
    final String assetPath =
        'assets/images/pieces/$formattedStyle/$pieceName.webp';

    final image = Image.asset(
      assetPath,
      width: width,
      height: height,
      fit: fit,
    );

    final ColorFilter? colorFilter = colorTheme.colorFilterForSide(isWhite);
    if (colorFilter == null) return image;

    return ColorFiltered(colorFilter: colorFilter, child: image);
  }
}
