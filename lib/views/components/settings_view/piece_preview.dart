import 'package:material_ui/material_ui.dart';

import '../../../model/app_model.dart';
import '../shared/tinted_piece_image.dart';

class PiecePreview extends StatelessWidget {
  final AppModel appModel;

  const PiecePreview(this.appModel, {Key? key}) : super(key: key);

  static const _previewPieces = <(String, bool)>[
    ('king', false),
    ('queen', true),
    ('rook', true),
    ('bishop', false),
    ('knight', false),
    ('pawn', true),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = appModel.theme;
    final pieceStyle = appModel.pieceStyle;
    final colorTheme = appModel.pieceColorTheme;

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
              final (pieceName, isWhite) = _previewPieces[index];

              return Container(
                width: 40,
                height: 40,
                color: tileColor,
                padding: const EdgeInsets.all(5),
                child: TintedPieceImage(
                  pieceStyle: pieceStyle,
                  pieceName: pieceName,
                  isWhite: isWhite,
                  colorTheme: colorTheme,
                  width: 30,
                  height: 30,
                ),
              );
            }),
          );
        }),
      ),
    );
  }
}
