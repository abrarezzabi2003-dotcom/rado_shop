import 'package:material_ui/material_ui.dart';

/// ألوان التطبيق الموحدة. لا نكتب أي لون مباشرة داخل الصفحات.
abstract final class AppColors {
  static const Color gold = Color(0xFFB08D3C);
  static const Color champagne = Color(0xFFD6B46A);
  static const Color deepGold = Color(0xFF806126);
  static const Color goldReflection = Color(0xFFE6C987);
  static const Color goldHighlight = Color(0xFFF0DCA6);

  static const Color ink = Color(0xFF111111);
  static const Color background = Color(0xFFF8F7F3);
  static const Color card = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE5DCC9);

  static const Color success = Color(0xFF2E7D32);
  static const Color error = Color(0xFFC62828);
}

abstract final class AppFonts {
  static const String serif = 'Cormorant Garamond';
  static const String sans = 'Jost';
}

abstract final class AppTheme {
  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.gold,
    ).copyWith(
      primary: AppColors.ink,
      onPrimary: AppColors.champagne,
      secondary: AppColors.gold,
      onSecondary: AppColors.ink,
      surface: AppColors.background,
      onSurface: AppColors.ink,
      outline: AppColors.border,
      error: AppColors.error,
    );

    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      fontFamily: AppFonts.sans,
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.gold,
      ),
      dividerTheme: const DividerThemeData(color: AppColors.border),
    );
  }
}
