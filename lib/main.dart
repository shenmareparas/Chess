import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart'
    show ColorScheme, Theme, ThemeData;
import 'package:provider/provider.dart';

import 'logic/monetization.dart';
import 'model/app_model.dart';
import 'model/user_preferences.dart';
import 'views/main_menu_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  // Load preferences first — lightweight SharedPreferences read only.
  final prefs = UserPreferences();
  await prefs.load();
  await Monetization.instance.load();

  final appModel = AppModel(prefs: prefs);

  // Launch the UI immediately — the logo appears on the very first frame.
  // Images and SDK services initialize *after* runApp() so the main thread is
  // never blocked before the first render.
  runApp(ChangeNotifierProvider.value(value: appModel, child: Chess()));

  await _preloadLogoImage();
  unawaited(appModel.loadEssentialAssets());
  appModel.initializeAppServices();
  unawaited(Monetization.instance.startFirebase());
}

/// Preloads logo.png into Flutter's image cache (single small image — fast).
Future<void> _preloadLogoImage() async {
  final logoProvider = const AssetImage('assets/images/logo.png');
  final logoStream = logoProvider.resolve(ImageConfiguration.empty);
  final completer = Completer<void>();
  final listener = ImageStreamListener(
    (ImageInfo info, bool synchronousCall) {
      if (!completer.isCompleted) completer.complete();
    },
    onError: (Object exception, StackTrace? stackTrace) {
      if (!completer.isCompleted) completer.complete();
    },
  );
  logoStream.addListener(listener);
  await completer.future;
  logoStream.removeListener(listener);
}

class Chess extends StatefulWidget {
  @override
  State<Chess> createState() => _ChessState();
}

class _ChessState extends State<Chess> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _updateOrientation();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      Provider.of<AppModel>(context, listen: false).onAppResumed();
    }
  }

  @override
  void didChangeMetrics() {
    super.didChangeMetrics();
    _updateOrientation();
  }

  void _updateOrientation() {
    final view = WidgetsBinding.instance.platformDispatcher.views.first;
    final size = view.physicalSize / view.devicePixelRatio;
    if (size.shortestSide < 600) {
      // Normal phone or folded foldable outer screen: lock to portrait only
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    } else {
      // Unfolded foldable inner screen or tablet: allow all orientations
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    }
  }

  static final ThemeData _materialTheme = ThemeData(
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(),
    fontFamily: 'Inter',
    useMaterial3: true,
  );

  @override
  Widget build(BuildContext context) {
    return CupertinoApp(
      debugShowCheckedModeBanner: false,
      title: 'Chess',
      theme: const CupertinoThemeData(
        brightness: Brightness.dark,
        textTheme: CupertinoTextThemeData(
          textStyle: TextStyle(fontFamily: 'Inter', fontSize: 16),
          pickerTextStyle: TextStyle(fontFamily: 'Inter'),
        ),
      ),
      // Provide a single cached Material Theme so Material widgets (e.g. Tooltip)
      // never synthesize CupertinoBasedMaterialThemeData / ColorScheme.fromSeed
      // via HctSolver on every Theme.of(context) lookup.
      builder: (context, child) =>
          Theme(data: _materialTheme, child: child ?? const SizedBox.shrink()),
      home: MainMenuView(),
    );
  }
}
