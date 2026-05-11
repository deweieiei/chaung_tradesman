import 'package:flutter/material.dart';

/// ChaungThai Brand Colors & Theme
class AppColors {
  // Primary — สีส้มอำพัน (ช่างฝีมือ)
  static const primary       = Color(0xFFE8890C);
  static const primaryLight  = Color(0xFFFFA733);
  static const primaryDark   = Color(0xFFC16A00);

  // Surface
  static const background    = Color(0xFFF8F7F5);
  static const surface       = Color(0xFFFFFFFF);
  static const surfaceVariant= Color(0xFFF2EFE9);

  // Text
  static const textPrimary   = Color(0xFF1A1A1A);
  static const textSecondary = Color(0xFF6B6B6B);
  static const textHint      = Color(0xFFAAAAAA);

  // Status
  static const success       = Color(0xFF2E7D32);
  static const successLight  = Color(0xFFE8F5E9);
  static const warning       = Color(0xFFF57C00);
  static const warningLight  = Color(0xFFFFF3E0);
  static const error         = Color(0xFFD32F2F);
  static const errorLight    = Color(0xFFFFEBEE);
  static const info          = Color(0xFF1565C0);
  static const infoLight     = Color(0xFFE3F2FD);

  // Job Status
  static const statusOpen       = Color(0xFF2E7D32);
  static const statusMatched    = Color(0xFF1565C0);
  static const statusInProgress = Color(0xFFF57C00);
  static const statusCompleted  = Color(0xFF4A148C);
  static const statusExpired    = Color(0xFF757575);
  static const statusCancelled  = Color(0xFFD32F2F);

  // Border
  static const border       = Color(0xFFE0DDD7);
  static const divider      = Color(0xFFEEEEEE);
}

class AppTheme {
  static ThemeData get light {
    const colorScheme = ColorScheme(
      brightness:       Brightness.light,
      primary:          AppColors.primary,
      onPrimary:        Colors.white,
      primaryContainer: AppColors.primaryLight,
      onPrimaryContainer: AppColors.primaryDark,
      secondary:        AppColors.primaryDark,
      onSecondary:      Colors.white,
      surface:          AppColors.surface,
      onSurface:        AppColors.textPrimary,
      error:            AppColors.error,
      onError:          Colors.white,
    );

    return ThemeData(
      useMaterial3:       true,
      colorScheme:        colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      fontFamily:         'Sarabun',

      // AppBar
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation:       0,
        scrolledUnderElevation: 1,
        shadowColor:     AppColors.border,
        centerTitle:     true,
        titleTextStyle: TextStyle(
          fontFamily: 'Sarabun',
          fontSize:   18,
          fontWeight: FontWeight.w600,
          color:      AppColors.textPrimary,
        ),
      ),

      // Text
      textTheme: const TextTheme(
        displayLarge:  TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        displayMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        headlineLarge: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
        headlineMedium:TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
        headlineSmall: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
        titleLarge:    TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
        titleMedium:   TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
        titleSmall:    TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
        bodyLarge:     TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.textPrimary),
        bodyMedium:    TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.textPrimary),
        bodySmall:     TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.textSecondary),
        labelLarge:    TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
        labelSmall:    TextStyle(fontSize: 11, fontWeight: FontWeight.w400, color: AppColors.textSecondary),
      ),

      // Input Fields
      inputDecorationTheme: InputDecorationTheme(
        filled:      true,
        fillColor:   AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:   const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:   const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:   const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:   const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:   const BorderSide(color: AppColors.error, width: 2),
        ),
        hintStyle:    const TextStyle(color: AppColors.textHint, fontSize: 14),
        labelStyle:   const TextStyle(color: AppColors.textSecondary, fontSize: 14),
        errorStyle:   const TextStyle(color: AppColors.error, fontSize: 12),
      ),

      // Elevated Button
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor:   AppColors.primary,
          foregroundColor:   Colors.white,
          disabledBackgroundColor: AppColors.border,
          elevation:         0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding:           const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
          textStyle: const TextStyle(
            fontFamily: 'Sarabun',
            fontSize:   16,
            fontWeight: FontWeight.w600,
          ),
          minimumSize: const Size(double.infinity, 50),
        ),
      ),

      // Outlined Button
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.primary, width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
          textStyle: const TextStyle(
            fontFamily: 'Sarabun',
            fontSize:   16,
            fontWeight: FontWeight.w600,
          ),
          minimumSize: const Size(double.infinity, 50),
        ),
      ),

      // Text Button
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: const TextStyle(
            fontFamily: 'Sarabun',
            fontSize:   14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // Card
      cardTheme: CardThemeData(
        color:        AppColors.surface,
        elevation:    0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.border),
        ),
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 0),
      ),

      // Chip
      chipTheme: ChipThemeData(
        backgroundColor:  AppColors.surfaceVariant,
        selectedColor:    AppColors.primaryLight,
        labelStyle: const TextStyle(fontFamily: 'Sarabun', fontSize: 13),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),

      // BottomNav
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor:     AppColors.surface,
        selectedItemColor:   AppColors.primary,
        unselectedItemColor: AppColors.textHint,
        type:                BottomNavigationBarType.fixed,
        elevation:           8,
        selectedLabelStyle: TextStyle(fontFamily: 'Sarabun', fontSize: 11, fontWeight: FontWeight.w600),
        unselectedLabelStyle:TextStyle(fontFamily: 'Sarabun', fontSize: 11),
      ),

      // Divider
      dividerTheme: const DividerThemeData(
        color:     AppColors.divider,
        thickness: 1,
        space:     1,
      ),

      // SnackBar
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.textPrimary,
        contentTextStyle: const TextStyle(fontFamily: 'Sarabun', fontSize: 14, color: Colors.white),
        behavior:   SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}
