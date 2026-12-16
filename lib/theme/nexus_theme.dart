import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract final class NexusTheme {
  static final ValueNotifier<ThemeMode> mode = ValueNotifier(ThemeMode.system);

  static Future<void> initialize() async {
    final preferences = await SharedPreferences.getInstance();
    final saved = preferences.getString('nexusAppearanceMode');
    mode.value = saved == 'dark'
        ? ThemeMode.dark
        : saved == 'light'
            ? ThemeMode.light
            : ThemeMode.system;
  }

  static void toggleMode() {
    mode.value = mode.value == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    SharedPreferences.getInstance().then((preferences) {
      return preferences.setString(
        'nexusAppearanceMode',
        mode.value == ThemeMode.dark ? 'dark' : 'light',
      );
    });
  }

  static const midnight = Color(0xFF202344);
  static const violet = Color(0xFF6657E8);
  static const cyan = Color(0xFF20B8C7);
  static const coral = Color(0xFFFF806B);
  static const lime = Color(0xFFD5ED72);
  static const ink = Color(0xFF20243A);
  static const muted = Color(0xFF7D8498);

  static ThemeData get light {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: violet,
      onPrimary: Colors.white,
      secondary: cyan,
      onSecondary: midnight,
      error: Color(0xFFCF435B),
      onError: Colors.white,
      surface: Color(0xFFFAFAFE),
      onSurface: ink,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFFF7F7FC),
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFF7F7FC),
        foregroundColor: ink,
        elevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 74,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFEAE7FF),
        labelTextStyle: WidgetStateProperty.resolveWith((states) =>
          TextStyle(fontSize: 11, fontWeight: states.contains(WidgetState.selected) ? FontWeight.w800 : FontWeight.w500, color: states.contains(WidgetState.selected) ? violet : muted)),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24), side: const BorderSide(color: Color(0xFFECECF4))),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(17), borderSide: const BorderSide(color: Color(0xFFE5E6F0))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(17), borderSide: const BorderSide(color: Color(0xFFE5E6F0))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(17), borderSide: const BorderSide(color: violet, width: 1.5)),
      ),
      filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
        backgroundColor: violet, foregroundColor: Colors.white, minimumSize: const Size(48, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
        textStyle: const TextStyle(fontWeight: FontWeight.w800),
      )),
    );
  }

  static ThemeData get dark {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFFB5AFFF),
      onPrimary: Color(0xFF211A5C),
      secondary: Color(0xFF65D9E2),
      onSecondary: Color(0xFF00363A),
      error: Color(0xFFFFB4AB),
      onError: Color(0xFF690005),
      surface: Color(0xFF171927),
      onSurface: Color(0xFFF1F0FA),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFF111321),
      appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF111321), foregroundColor: Colors.white, elevation: 0),
      navigationBarTheme: const NavigationBarThemeData(
        height: 74, backgroundColor: Color(0xFF191C2D), indicatorColor: Color(0xFF343052),
        labelTextStyle: WidgetStatePropertyAll(TextStyle(fontSize: 11, color: Colors.white70)),
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFF1B1F32), elevation: 0, margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24), side: const BorderSide(color: Color(0xFF30344A))),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: const Color(0xFF1B1F32),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(17), borderSide: const BorderSide(color: Color(0xFF30344A))),
      ),
    );
  }
}
