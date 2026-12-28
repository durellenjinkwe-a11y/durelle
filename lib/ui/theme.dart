import 'package:flutter/material.dart';

const durelleAccent = Color(0xFFDD916A);
const durelleDeep = Color(0xFF914E30);
const durelleCream = Color(0xFFFFE9D6);
const durelleBackground = Color(0xFF120F0C);
const durelleSurface = Color(0xFF1A1511);
const durelleSurfaceHigh = Color(0xFF2A221C);

ThemeData buildDurelleTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: durelleAccent,
    brightness: Brightness.dark,
  ).copyWith(
    primary: durelleAccent,
    onPrimary: const Color(0xFF1B120C),
    primaryContainer: durelleDeep,
    onPrimaryContainer: durelleCream,
    surface: durelleSurface,
    surfaceContainerHighest: durelleSurfaceHigh,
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
      indicatorColor: durelleAccent.withValues(alpha: 0.20),
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: durelleSurface,
      indicatorColor: durelleAccent.withValues(alpha: 0.20),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFF231D18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: durelleSurfaceHigh,
      selectedColor: durelleAccent.withValues(alpha: 0.24),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(999),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
    ),
    dividerTheme: const DividerThemeData(
      color: Color(0xFF332922),
      thickness: 1,
    ),
  );
}
