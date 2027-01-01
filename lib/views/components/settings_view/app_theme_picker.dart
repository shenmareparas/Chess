import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../model/app_model.dart';
import '../../../model/app_themes.dart';
import '../shared/glass_panel.dart';

class AppThemePicker extends StatefulWidget {
  const AppThemePicker({Key? key}) : super(key: key);

  @override
  _AppThemePickerState createState() => _AppThemePickerState();
}

class _AppThemePickerState extends State<AppThemePicker> {
  late FixedExtentScrollController _scrollController;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    final appModel = Provider.of<AppModel>(context, listen: false);
    _scrollController = FixedExtentScrollController(
      initialItem: appModel.themeIndex,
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

    final picker = GlassPanel(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        height: 120,
        child: CupertinoPicker(
          scrollController: _scrollController,
          selectionOverlay: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: Colors.white.withValues(alpha: 0.03),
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
                ).settings.setTheme(index);
              }
            });
          },
          children: themeList
              .map(
                (t) => Container(
                  alignment: Alignment.center,
                  child: Text(
                    t.name ?? "",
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
      ),
    );

    return Selector<AppModel, int>(
      selector: (_, m) => m.themeIndex,
      builder: (context, themeIndex, child) {
        final theme = appModel.theme;
        if (_scrollController.hasClients &&
            _scrollController.selectedItem != themeIndex) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (_scrollController.hasClients) {
              _scrollController.jumpToItem(themeIndex);
            }
          });
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 12),
              child: Text(
                'App Theme',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: theme.uiPrimaryColor,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            picker,
          ],
        );
      },
    );
  }
}
