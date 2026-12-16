import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();

  static bool isDarkMode = false;

  static void syncBrightness(BuildContext context) {
    isDarkMode = Theme.of(context).brightness == Brightness.dark;
  }

  static Color get primary =>
      isDarkMode ? const Color(0xFF86C69B) : const Color(0xFF174532);
  static Color get primaryLight =>
      isDarkMode ? const Color(0xFF263D30) : const Color(0xFFE8F0E9);
  static Color get primaryDark =>
      isDarkMode ? const Color(0xFFD8E9DC) : const Color(0xFF103322);
  static Color get gold =>
      isDarkMode ? const Color(0xFFE0B85F) : const Color(0xFFB38732);
  static Color get goldLight =>
      isDarkMode ? const Color(0xFF3B3323) : const Color(0xFFF7F0E1);
  static Color get goldBorder =>
      isDarkMode ? const Color(0xFF66552F) : const Color(0xFFE8D6AD);

  static Color get background =>
      isDarkMode ? const Color(0xFF111A14) : const Color(0xFFF5F4ED);
  static Color get surface =>
      isDarkMode ? const Color(0xFF1B271F) : const Color(0xFFFFFEFA);

  static Color get textPrimary =>
      isDarkMode ? const Color(0xFFEAF1EB) : const Color(0xFF1D2B23);
  static Color get textSecondary =>
      isDarkMode ? const Color(0xFFB0BDB3) : const Color(0xFF68736B);

  static Color get success =>
      isDarkMode ? const Color(0xFF78D39A) : const Color(0xFF28734A);
  static Color get warning =>
      isDarkMode ? const Color(0xFFE0B85F) : const Color(0xFFAD7B24);
  static Color get danger =>
      isDarkMode ? const Color(0xFFFF8A80) : const Color(0xFFDC2626);
  static Color get info =>
      isDarkMode ? const Color(0xFF90CAF9) : const Color(0xFF2563EB);

  static Color get border =>
      isDarkMode ? const Color(0xFF34463A) : const Color(0xFFE2E2D8);
}
