import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../model/app_model.dart';
import '../../../model/app_themes.dart';
import '../shared/glass_panel.dart';

class PieceColorPicker extends StatelessWidget {
  const PieceColorPicker({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final appModel = Provider.of<AppModel>(context, listen: false);

    return Selector<AppModel, (AppTheme, bool)>(
      selector: (_, m) => (m.theme, m.matchAppThemePieceColor),
      builder: (context, data, _) {
        final (theme, matchAppTheme) = data;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 12),
              child: Text(
                'Piece Color',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: theme.uiPrimaryColor,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            GlassPanel(
              padding: const EdgeInsets.all(6),
              child: Row(
                children: [
                  Expanded(
                    child: _PieceColorOptionTile(
                      label: 'Black & White',
                      whiteColor: const Color(0xFFFFFFFF),
                      blackColor: const Color(0xFF141414),
                      selected: !matchAppTheme,
                      theme: theme,
                      onTap: () {
                        if (matchAppTheme) {
                          appModel.settings.setMatchAppThemePieceColor(false);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _PieceColorOptionTile(
                      label: 'Match App Theme',
                      whiteColor: theme.pieceWhiteColor,
                      blackColor: theme.pieceBlackColor,
                      blackBorderColor: theme.pieceBlackLineColor,
                      selected: matchAppTheme,
                      theme: theme,
                      onTap: () {
                        if (!matchAppTheme) {
                          appModel.settings.setMatchAppThemePieceColor(true);
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _PieceColorOptionTile extends StatelessWidget {
  final String label;
  final Color whiteColor;
  final Color blackColor;
  final Color? blackBorderColor;
  final bool selected;
  final AppTheme theme;
  final VoidCallback onTap;

  const _PieceColorOptionTile({
    required this.label,
    required this.whiteColor,
    required this.blackColor,
    this.blackBorderColor,
    required this.selected,
    required this.theme,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? theme.uiActiveBgColor : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _ColorSwatchPair(
              whiteColor: whiteColor,
              blackColor: blackColor,
              blackBorderColor: blackBorderColor,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected
                      ? theme.uiPrimaryColor
                      : const Color(0xFFC3C8C2),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ColorSwatchPair extends StatelessWidget {
  final Color whiteColor;
  final Color blackColor;
  final Color? blackBorderColor;

  const _ColorSwatchPair({
    required this.whiteColor,
    required this.blackColor,
    this.blackBorderColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 26,
      height: 16,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            child: Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: whiteColor,
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0x66FFFFFF), width: 1),
              ),
            ),
          ),
          Positioned(
            right: 0,
            child: Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: blackColor,
                shape: BoxShape.circle,
                border: Border.all(
                  color: blackBorderColor ?? const Color(0x66FFFFFF),
                  width: blackBorderColor != null ? 1.5 : 1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
