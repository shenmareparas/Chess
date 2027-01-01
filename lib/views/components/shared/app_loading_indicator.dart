import 'package:material_ui/material_ui.dart';

/// Keep loading feedback Material even inside Cupertino controls on iOS.
class AppLoadingIndicator extends StatelessWidget {
  const AppLoadingIndicator({super.key, required this.color, this.size = 18});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CircularProgressIndicator(color: color, strokeWidth: size / 9),
  );
}
