part of '../app.dart';

class AppTheme {
  static ThemeData _build(Brightness brightness) {
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: AppColors.primary,
      onPrimary: AppColors.primaryTextColor,
      secondary: AppColors.logoOrange,
      onSecondary: AppColors.primaryTextColor,
      error: AppColors.brandDeepChiliRed,
      onError: AppColors.primaryTextColor,
      surfaceTint: AppColors.primary,
      surface: AppColors.background,
      onSurface: AppColors.primaryTextColor,
      onSurfaceVariant: AppColors.secondaryTextColor,
      outline: AppColors.border,
      outlineVariant: AppColors.border,
      surfaceContainerLowest: AppColors.background,
      surfaceContainerLow: AppColors.cardSurface,
      surfaceContainer: AppColors.cardSurface,
      surfaceContainerHigh: AppColors.cardSurface,
      surfaceContainerHighest: AppColors.cardSurface,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: colorScheme,
      cardColor: AppColors.cardSurface,
      dialogTheme: const DialogThemeData(
        backgroundColor: AppColors.cardSurface,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.primaryTextColor,
        surfaceTintColor: Colors.transparent,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.cardSurface,
        modalBackgroundColor: AppColors.cardSurface,
      ),
      popupMenuTheme: const PopupMenuThemeData(
        color: AppColors.cardSurface,
        textStyle: TextStyle(color: AppColors.primaryTextColor),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: AppColors.cardSurface,
        contentTextStyle: TextStyle(color: AppColors.primaryTextColor),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.primaryTextColor,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.primaryTextColor,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColors.primary),
      ),
      dividerColor: AppColors.border,
      fontFamily: 'Sans',
      textTheme: TextTheme(
        headlineLarge: const TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.8,
        ).copyWith(color: AppColors.primaryTextColor),
        headlineMedium: const TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ).copyWith(color: AppColors.primaryTextColor),
        titleLarge: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ).copyWith(color: AppColors.primaryTextColor),
        titleMedium: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ).copyWith(color: AppColors.primaryTextColor),
        bodyLarge: const TextStyle(
          fontSize: 16,
          height: 1.45,
        ).copyWith(color: AppColors.primaryTextColor),
        bodyMedium: const TextStyle(
          fontSize: 14,
          height: 1.45,
        ).copyWith(color: AppColors.secondaryTextColor),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.inputBackground,
        hintStyle: const TextStyle(color: AppColors.mutedText),
        labelStyle: const TextStyle(color: AppColors.secondaryTextColor),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.unselectedChip,
        selectedColor: AppColors.primary,
        side: const BorderSide(color: AppColors.border),
        labelStyle: const TextStyle(color: AppColors.primaryTextColor),
        secondaryLabelStyle: const TextStyle(color: AppColors.primaryTextColor),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.cardSurface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.mutedText,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.cardSurface,
        indicatorColor: AppColors.primary.withValues(alpha: 0.18),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            color: states.contains(WidgetState.selected)
                ? AppColors.primary
                : AppColors.mutedText,
          ),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
      ),
    );
  }

  static final ThemeData light = _build(Brightness.dark);
  static final ThemeData dark = _build(Brightness.dark);
}
