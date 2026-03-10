import 'package:flutter/material.dart';

/// Paleta de colores oficial de Flow Monitor
class AppColors {
  AppColors._();

  // Primarios
  static const Color green = Color(0xFF308C3E);
  static const Color greenMuted = Color(0xFF5A8C61);
  static const Color amber = Color(0xFFF2C029);
  static const Color amberDark = Color(0xFFBF8C2C);
  static const Color background = Color(0xFFF2F2F2);
  static const Color dark = Color(0xFF0D0D0D);

  // Derivados
  static const Color cardBackground = Colors.white;
  static const Color onlineGreen = Color(0xFF308C3E);
  static const Color offlineRed = Color(0xFFD32F2F);
  static const Color textPrimary = Color(0xFF0D0D0D);
  static const Color textSecondary = Color(0xFF5A8C61);
  static const Color divider = Color(0xFFE0E0E0);
}

class AppTheme {
  AppTheme._();

  static ThemeData get theme => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.green,
          primary: AppColors.green,
          secondary: AppColors.amber,
          background: AppColors.background,
          surface: AppColors.cardBackground,
          onPrimary: Colors.white,
          onSecondary: AppColors.dark,
          onBackground: AppColors.textPrimary,
          onSurface: AppColors.textPrimary,
        ),
        scaffoldBackgroundColor: AppColors.background,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.green,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
          iconTheme: IconThemeData(color: Colors.white),
        ),
        cardTheme: CardThemeData(
          color: AppColors.cardBackground,
          elevation: 2,
          shadowColor: Colors.black12,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
        ),
        drawerTheme: const DrawerThemeData(
          backgroundColor: AppColors.dark,
        ),
        fontFamily: 'Roboto',
      );
}