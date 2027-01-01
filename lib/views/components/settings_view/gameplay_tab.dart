import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../model/app_model.dart';
import '../../../model/app_themes.dart';
import '../shared/bottom_padding.dart';
import '../shared/glass_panel.dart';
import 'orientation_mode_picker.dart';
import 'toggle.dart';

class GameplayTab extends StatelessWidget {
  final AppModel appModel;
  final ScrollController? scrollController;

  const GameplayTab(this.appModel, {Key? key, this.scrollController})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    const dividerColor = Color(0x1A424843);

    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      physics: const BouncingScrollPhysics(),
      children: [
        Selector<AppModel, AppTheme>(
          selector: (_, m) => m.theme,
          builder: (_, theme, __) => Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 10),
            child: Text(
              '2-PLAYER ORIENTATION',
              style: TextStyle(
                color: theme.uiPrimaryColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.5,
              ),
            ),
          ),
        ),
        OrientationModePicker(appModel),
        const SizedBox(height: 24),
        Selector<AppModel, (bool, bool, bool, bool, bool, AppTheme)>(
          selector: (_, m) => (
            m.showHints,
            m.showNotation,
            m.allowUndoRedo,
            m.showMoveHistory,
            m.showCapturedPieces,
            m.theme,
          ),
          builder: (context, data, _) {
            final (
              showHints,
              showNotation,
              allowUndoRedo,
              showMoveHistory,
              showCapturedPieces,
              theme,
            ) = data;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 10),
                  child: Text(
                    'BOARD & MATCH',
                    style: TextStyle(
                      color: theme.uiPrimaryColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
                GlassPanel(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      Toggle(
                        'Move Hints & Highlights',
                        subtitle:
                            'Highlight valid moves, last move, and checks',
                        icon: Icons.track_changes_rounded,
                        toggle: showHints,
                        setFunc: appModel.settings.setShowHints,
                      ),
                      const Divider(
                        height: 1,
                        color: dividerColor,
                        thickness: 1,
                      ),
                      Toggle(
                        'Show Notation',
                        subtitle:
                            'Display rank and file coordinates on the board',
                        icon: Icons.description_outlined,
                        toggle: showNotation,
                        setFunc: appModel.settings.setShowNotation,
                      ),
                      const Divider(
                        height: 1,
                        color: dividerColor,
                        thickness: 1,
                      ),
                      Toggle(
                        'Allow Undo/Redo',
                        subtitle: 'Enable taking back and replaying moves',
                        icon: Icons.history_rounded,
                        toggle: allowUndoRedo,
                        setFunc: appModel.settings.setAllowUndoRedo,
                      ),
                      const Divider(
                        height: 1,
                        color: dividerColor,
                        thickness: 1,
                      ),
                      Toggle(
                        'Show Move History',
                        subtitle:
                            'Display the scrollable move list during games',
                        icon: Icons.list_alt_rounded,
                        toggle: showMoveHistory,
                        setFunc: appModel.settings.setShowMoveHistory,
                      ),
                      const Divider(
                        height: 1,
                        color: dividerColor,
                        thickness: 1,
                      ),
                      Toggle(
                        'Show Captured Pieces',
                        subtitle: 'Display captured pieces around the board',
                        icon: Icons.shield_outlined,
                        toggle: showCapturedPieces,
                        setFunc: appModel.settings.setShowCapturedPieces,
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        BottomPadding(),
      ],
    );
  }
}
