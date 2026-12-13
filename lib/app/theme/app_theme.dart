import 'package:material_ui/material_ui.dart';

/// Central theme definition. Every screen reads colors and text styles from
/// here, so the visual identity can change in one place.
abstract final class AppTheme {
  /// Antique gold: the game's accent color (gold economy, highlights).
  static const Color seedColor = Color(0xFFC9A227);

  /// The game's lettering: round and friendly, with every Turkish letter.
  static const String fontFamily = 'Fredoka';

  static ThemeData dark() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.dark,
    );

    return ThemeData(
      fontFamily: fontFamily,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        centerTitle: true,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(220, 52),
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
