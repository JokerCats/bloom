import 'package:material_ui/material_ui.dart';

abstract final class BloomColors {
  static const background = Color(0xFFF7F8FA);
  static const surface = Color(0xFFFCFCFD);
  static const text = Color(0xFF252F3E);
  static const secondary = Color(0xFF48556B);
  static const primary = Color(0xFF4369A5);
  static const completed = Color(0xFF2C6146);
  static const lockedBorder = Color(0xFFA7AFBD);
  static const connection = Color(0xFF8799B2);
  static const navInactive = Color(0xFF263447);
  static const navActive = Color(0xFF244578);
}

ThemeData bloomTheme() {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: BloomColors.primary,
        brightness: Brightness.light,
      ).copyWith(
        primary: BloomColors.primary,
        onPrimary: Colors.white,
        surface: BloomColors.surface,
        onSurface: BloomColors.text,
        onSurfaceVariant: BloomColors.secondary,
      );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: BloomColors.background,
    useMaterial3: true,
    textTheme: const TextTheme(
      headlineMedium: TextStyle(fontSize: 30, fontWeight: FontWeight.w700),
      headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
      titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
      titleMedium: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
      bodyMedium: TextStyle(fontSize: 14, height: 1.45),
    ).apply(bodyColor: BloomColors.text, displayColor: BloomColors.text),
  );
}
