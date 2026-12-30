import 'package:material_ui/material_ui.dart';

abstract final class BloomColors {
  static const background = Color(0xFFF8F2E6);
  static const surface = Color(0xFFFFFAF0);
  static const text = Color(0xFF2A2923);
  static const secondary = Color(0xFF59594F);
  static const primary = Color(0xFF244B36);
  static const completed = primary;
  static const current = Color(0xFFAD4934);
  static const lockedBorder = Color(0xFFC2B8A7);
  static const connection = Color(0xFF9E8B70);
  static const navInactive = Color(0xFF3D3B32);
  static const navActive = primary;
  static const navSelectedSurface = Color(0xFFE5E9DC);
  static const navSurface = Color(0xE6FFFAF0);
  static const outline = Color(0xFFD9D0BD);
  static const shadow = Color(0x1F4B3C24);
}

ThemeData bloomTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: BloomColors.primary, brightness: Brightness.light)
      .copyWith(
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
