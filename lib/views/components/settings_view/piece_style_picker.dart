import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:provider/provider.dart';

import '../../../model/app_model.dart';
import '../../../model/app_themes.dart';
import '../shared/glass_panel.dart';
import 'piece_preview.dart';

class PieceStylePicker extends StatefulWidget {
  const PieceStylePicker({Key? key}) : super(key: key);

  @override
  _PieceStylePickerState createState() => _PieceStylePickerState();
}

class _PieceStylePickerState extends State<PieceStylePicker> {
  late FixedExtentScrollController _scrollController;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    final appModel = Provider.of<AppModel>(context, listen: false);
    _scrollController = FixedExtentScrollController(
      initialItem: appModel.pieceStyleIndex,
    );
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appModel = Provider.of<AppModel>(context, listen: false);

    final picker = SizedBox(
      height: 120,
      child: CupertinoPicker(
        scrollController: _scrollController,
        selectionOverlay: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: CupertinoColors.white.withValues(alpha: 0.03),
          ),
        ),
        itemExtent: 44,
        onSelectedItemChanged: (index) {
          appModel.haptic.selection();
          _debounceTimer?.cancel();
          _debounceTimer = Timer(const Duration(milliseconds: 150), () {
            if (mounted) {
              Provider.of<AppModel>(
                context,
                listen: false,
              ).settings.setPieceStyle(index);
            }
          });
        },
        children: appModel.pieceStyles
            .map(
              (s) => Container(
                alignment: Alignment.center,
                child: Text(
                  s,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFE5E2E1),
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );

    return Selector<AppModel, (AppTheme, int, String)>(
      selector: (_, m) => (m.theme, m.pieceStyleIndex, m.pieceColorThemeName),
      child: picker,
      builder: (context, data, child) {
        final (theme, pieceStyleIndex, _) = data;

        if (_scrollController.hasClients &&
            _scrollController.selectedItem != pieceStyleIndex) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (_scrollController.hasClients) {
              _scrollController.jumpToItem(pieceStyleIndex);
            }
          });
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 12),
              child: Text(
                'Piece Style',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: theme.uiPrimaryColor,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            GlassPanel(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(child: child!),
                  const SizedBox(width: 16),
                  SizedBox(
                    height: 120,
                    width: 80,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: PiecePreview(appModel),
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
