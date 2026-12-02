import 'package:material_ui/material_ui.dart';

import '../../../logic/shared_functions.dart';
import '../../../model/app_model.dart';

class PiecePreview extends StatelessWidget {
  final AppModel appModel;

  const PiecePreview(this.appModel, {Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = appModel.theme;
    final themeFormatted = formatPieceTheme(appModel.pieceTheme);
    final imagePaths = <String>[
      'assets/images/pieces/$themeFormatted/king_black.png',
      'assets/images/pieces/$themeFormatted/queen_white.png',
      'assets/images/pieces/$themeFormatted/rook_white.png',
      'assets/images/pieces/$themeFormatted/bishop_black.png',
      'assets/images/pieces/$themeFormatted/knight_black.png',
      'assets/images/pieces/$themeFormatted/pawn_white.png',
    ];
    return SizedBox(
      width: 80,
      height: 120,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(3, (row) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(2, (col) {
              final index = row * 2 + col;
              final isLight = (row + col) % 2 == 0;
              final tileColor = isLight ? theme.lightTile : theme.darkTile;
              final imagePath = imagePaths[index];

              return Container(
                width: 40,
                height: 40,
                color: tileColor,
                padding: const EdgeInsets.all(5),
                child: Image.asset(
                  imagePath,
                  width: 30,
                  height: 30,
                  fit: BoxFit.contain,
                ),
              );
            }),
          );
        }),
      ),
    );
  }
}
