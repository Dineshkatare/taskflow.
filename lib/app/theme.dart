import 'package:material_ui/material_ui.dart';

/// App-wide light and dark themes.
abstract final class AppTheme {
  static const Color _seed = Color(0xFF4F46E5);

  static final ThemeData light = ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: _seed),
  );

  static final ThemeData dark = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: Brightness.dark,
    ),
  );
}
