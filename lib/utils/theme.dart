import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

// Vibrant, modern palette (indigo/pink/slate)
const Color primaryClr = Color(0xFF4F46E5); // indigo 600
const Color secondaryClr = Color(0xFFEC4899); // pink 500
const Color bgLight = Color(0xFFF8FAFC); // slate 50
const Color bgDark = Color(0xFF0B1220); // deep navy
const Color surfaceDark = Color(0xFF111827); // charcoal
const Color textLight = Color(0xFF0F172A); // slate 900
const Color textDark = Color(0xFFE5E7EB); // slate 200

// Backward-compatible constants for existing widgets
const Color bluishClr = primaryClr;
const Color pinkClr = secondaryClr;
const Color yellowClr = Color(0xFFF59E0B); // amber 500

class ThemeService {
  final _box = GetStorage();
  final _key = 'isDarkMode';

  _saveThemeToBox(bool isDarkMode) => _box.write(_key, isDarkMode);
  bool _loadThemeFromBox() => _box.read(_key) ?? false;
  ThemeMode get theme => _loadThemeFromBox() ? ThemeMode.dark : ThemeMode.light;

  void switchTheme() {
    Get.changeThemeMode(_loadThemeFromBox() ? ThemeMode.light : ThemeMode.dark);
    _saveThemeToBox(!_loadThemeFromBox());
  }
}

class Themes {
  static final light = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryClr,
      brightness: Brightness.light,
      background: bgLight,
    ),
    scaffoldBackgroundColor: bgLight,
    primaryColor: primaryClr,
    appBarTheme: const AppBarTheme(
      backgroundColor: bgLight,
      foregroundColor: textLight,
      centerTitle: true,
      elevation: 0,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryClr,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: primaryClr.withOpacity(0.22)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: primaryClr.withOpacity(0.18)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: primaryClr, width: 1.5),
      ),
      labelStyle: const TextStyle(color: textLight),
      hintStyle: TextStyle(color: textLight.withOpacity(0.55)),
      prefixIconColor: primaryClr,
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 1.0,
      shadowColor: Colors.black.withOpacity(0.08),
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    shadowColor: Colors.black.withOpacity(0.08),
    dividerColor: textLight.withOpacity(0.08),
    listTileTheme: ListTileThemeData(
      iconColor: primaryClr,
      textColor: textLight,
      tileColor: Colors.white,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: primaryClr.withOpacity(0.95),
      contentTextStyle: const TextStyle(color: Colors.white),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );

  static final dark = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryClr,
      brightness: Brightness.dark,
      background: bgDark,
    ),
    scaffoldBackgroundColor: bgDark,
    primaryColor: primaryClr,
    appBarTheme: const AppBarTheme(
      backgroundColor: bgDark,
      foregroundColor: textDark,
      centerTitle: true,
      elevation: 0,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: secondaryClr,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surfaceDark,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.white.withOpacity(0.10)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.white.withOpacity(0.10)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: secondaryClr, width: 1.5),
      ),
      labelStyle: const TextStyle(color: textDark),
      hintStyle: TextStyle(color: textDark.withOpacity(0.55)),
      prefixIconColor: secondaryClr,
    ),
    cardTheme: CardThemeData(
      color: surfaceDark,
      elevation: 2.0,
      shadowColor: Colors.black.withOpacity(0.12),
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    shadowColor: Colors.black.withOpacity(0.12),
    dividerColor: Colors.white.withOpacity(0.08),
    listTileTheme: const ListTileThemeData(
      iconColor: secondaryClr,
      textColor: textDark,
      tileColor: surfaceDark,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: surfaceDark,
      contentTextStyle: const TextStyle(color: textDark),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}

TextStyle get subHeadingStyle {
  return TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
    color: Get.isDarkMode ? textDark.withOpacity(0.85) : textLight.withOpacity(0.75),
  );
}

TextStyle get headingStyle {
  return TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.3,
    color: Get.isDarkMode ? textDark : textLight,
  );
}

TextStyle get titleStyle {
  return TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.1,
    color: Get.isDarkMode ? textDark : textLight,
  );
}

TextStyle get subTitleStyle {
  return TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.1,
    color: Get.isDarkMode ? textDark.withOpacity(0.75) : textLight.withOpacity(0.7),
  );
}
