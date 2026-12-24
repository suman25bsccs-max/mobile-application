import 'package:flutter/material.dart';

class LeakAlertColors {
  LeakAlertColors._();

  // Primary Blue & White Smart Home Palette
  static const Color royalBlue = Color(0xFF0D6EFD);
  static const Color deepOcean = Color(0xFF0A3D91);
  static const Color azureBlue = Color(0xFF1D84F5);
  static const Color skyAccent = Color(0xFF38BDF8);
  static const Color iceTint = Color(0xFFEAF3FF);
  static const Color cloudSurface = Color(0xFFF4F8FF);
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color softBorder = Color(0xFFDCE7F7);

  // Dark Mode Surfaces
  static const Color darkCanvas = Color(0xFF0A1628);
  static const Color darkCard = Color(0xFF11223B);
  static const Color darkElevated = Color(0xFF172D4D);
  static const Color darkBorder = Color(0xFF23406A);

  // Semantic Status Colors
  static const Color safeEmerald = Color(0xFF10B981);
  static const Color safeSoft = Color(0xFFE6F9F2);
  static const Color warningAmber = Color(0xFFF59E0B);
  static const Color warningSoft = Color(0xFFFFF6E5);
  static const Color criticalCoral = Color(0xFFEF4444);
  static const Color criticalSoft = Color(0xFFFEECEC);

  // Typography Neutrals
  static const Color inkPrimary = Color(0xFF0F1F38);
  static const Color inkSecondary = Color(0xFF526684);
  static const Color inkMuted = Color(0xFF7B8FA8);
}

class AppTheme {
  AppTheme._();

  static const double cardRadius = 20;
  static const double buttonRadius = 14;
  static const double pillRadius = 999;

  static ThemeData get lightTheme {
    const colorScheme = ColorScheme.light(
      primary: LeakAlertColors.royalBlue,
      onPrimary: LeakAlertColors.pureWhite,
      primaryContainer: LeakAlertColors.iceTint,
      onPrimaryContainer: LeakAlertColors.deepOcean,
      secondary: LeakAlertColors.skyAccent,
      onSecondary: LeakAlertColors.deepOcean,
      surface: LeakAlertColors.pureWhite,
      onSurface: LeakAlertColors.inkPrimary,
      error: LeakAlertColors.criticalCoral,
      onError: LeakAlertColors.pureWhite,
      outline: LeakAlertColors.softBorder,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: LeakAlertColors.cloudSurface,
      textTheme: _buildTextTheme(
        LeakAlertColors.inkPrimary,
        LeakAlertColors.inkSecondary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: LeakAlertColors.cloudSurface,
        foregroundColor: LeakAlertColors.inkPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: LeakAlertColors.pureWhite,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: const BorderSide(color: LeakAlertColors.softBorder),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: LeakAlertColors.royalBlue,
          foregroundColor: LeakAlertColors.pureWhite,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(buttonRadius),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: LeakAlertColors.royalBlue,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          side: const BorderSide(color: LeakAlertColors.softBorder, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(buttonRadius),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: LeakAlertColors.pureWhite,
        indicatorColor: LeakAlertColors.iceTint,
        elevation: 0,
        height: 70,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? LeakAlertColors.royalBlue
                : LeakAlertColors.inkSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected
                ? LeakAlertColors.royalBlue
                : LeakAlertColors.inkSecondary,
          );
        }),
      ),
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: LeakAlertColors.pureWhite,
        indicatorColor: LeakAlertColors.iceTint,
        selectedIconTheme: IconThemeData(color: LeakAlertColors.royalBlue),
        unselectedIconTheme: IconThemeData(color: LeakAlertColors.inkSecondary),
        selectedLabelTextStyle: TextStyle(
          color: LeakAlertColors.royalBlue,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelTextStyle: TextStyle(
          color: LeakAlertColors.inkSecondary,
          fontWeight: FontWeight.w500,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          return LeakAlertColors.pureWhite;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return LeakAlertColors.royalBlue;
          }
          return LeakAlertColors.softBorder;
        }),
      ),
      dividerTheme: const DividerThemeData(
        color: LeakAlertColors.softBorder,
        thickness: 1,
        space: 1,
      ),
    );
  }

  static ThemeData get darkTheme {
    const colorScheme = ColorScheme.dark(
      primary: LeakAlertColors.skyAccent,
      onPrimary: LeakAlertColors.darkCanvas,
      primaryContainer: LeakAlertColors.darkElevated,
      onPrimaryContainer: LeakAlertColors.pureWhite,
      secondary: LeakAlertColors.royalBlue,
      onSecondary: LeakAlertColors.pureWhite,
      surface: LeakAlertColors.darkCard,
      onSurface: LeakAlertColors.pureWhite,
      error: LeakAlertColors.criticalCoral,
      onError: LeakAlertColors.pureWhite,
      outline: LeakAlertColors.darkBorder,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: LeakAlertColors.darkCanvas,
      textTheme: _buildTextTheme(
        LeakAlertColors.pureWhite,
        const Color(0xFFA9C0DE),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: LeakAlertColors.darkCanvas,
        foregroundColor: LeakAlertColors.pureWhite,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: LeakAlertColors.darkCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: const BorderSide(color: LeakAlertColors.darkBorder),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: LeakAlertColors.royalBlue,
          foregroundColor: LeakAlertColors.pureWhite,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(buttonRadius),
          ),
        ),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: LeakAlertColors.darkCard,
        indicatorColor: LeakAlertColors.darkElevated,
        elevation: 0,
        height: 70,
      ),
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: LeakAlertColors.darkCard,
        indicatorColor: LeakAlertColors.darkElevated,
      ),
      dividerTheme: const DividerThemeData(
        color: LeakAlertColors.darkBorder,
        thickness: 1,
        space: 1,
      ),
    );
  }

  static TextTheme _buildTextTheme(Color primary, Color secondary) {
    return TextTheme(
      headlineLarge: TextStyle(
        fontSize: 30,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.6,
        color: primary,
      ),
      headlineMedium: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        color: primary,
      ),
      titleLarge: TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        color: primary,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: primary,
      ),
      bodyLarge: TextStyle(
        fontSize: 15,
        height: 1.45,
        color: primary,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        height: 1.4,
        color: secondary,
      ),
      labelLarge: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        color: primary,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
        color: secondary,
      ),
    );
  }
}
