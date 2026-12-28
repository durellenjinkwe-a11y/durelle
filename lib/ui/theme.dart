import 'package:flutter/material.dart';

const durelleAccent = Color(0xFFEB2B58);
const durelleBackground = Color(0xFF0E1116);
const durelleSurface = Color(0xFF12161C);

ThemeData buildDurelleTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: durelleAccent,
    brightness: Brightness.dark,
  ).copyWith(
    primary: durelleAccent,
    surface: durelleSurface,
    surfaceContainerHighest: const Color(0xFF1F252E),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: durelleBackground,
    appBarTheme: const AppBarTheme(
      backgroundColor: durelleBackground,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: durelleSurface,
      indicatorColor: durelleAccent.withValues(alpha: 0.18),
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
    ),
    navigationRailTheme: const NavigationRailThemeData(
      backgroundColor: durelleSurface,
      indicatorColor: Color(0x22EB2B58),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFF1B2129),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: const Color(0xFF1F252E),
      selectedColor: durelleAccent.withValues(alpha: 0.22),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(999),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
    ),
    dividerTheme: const DividerThemeData(
      color: Color(0xFF232A33),
      thickness: 1,
    ),
  );
}
