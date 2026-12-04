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

  static final ThemeData owner = dark.copyWith(
    scaffoldBackgroundColor: OwnerColors.background,
    colorScheme: dark.colorScheme.copyWith(
      primary: OwnerColors.primary,
      onPrimary: OwnerColors.background,
      secondary: OwnerColors.logoOrange,
      onSecondary: OwnerColors.background,
      error: OwnerColors.accent,
      onError: OwnerColors.background,
      surfaceTint: OwnerColors.primary,
      surface: OwnerColors.background,
      onSurface: OwnerColors.primaryText,
      onSurfaceVariant: OwnerColors.secondaryText,
      outline: OwnerColors.border,
      outlineVariant: OwnerColors.border,
      surfaceContainerLowest: OwnerColors.background,
      surfaceContainerLow: OwnerColors.cardSurface,
      surfaceContainer: OwnerColors.cardSurface,
      surfaceContainerHigh: OwnerColors.cardSurface,
      surfaceContainerHighest: OwnerColors.cardSurface,
    ),
    cardColor: OwnerColors.cardSurface,
    dialogTheme: const DialogThemeData(
      backgroundColor: OwnerColors.cardSurface,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: OwnerColors.background,
      foregroundColor: OwnerColors.primaryText,
      surfaceTintColor: Colors.transparent,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: OwnerColors.cardSurface,
      modalBackgroundColor: OwnerColors.cardSurface,
    ),
    popupMenuTheme: const PopupMenuThemeData(
      color: OwnerColors.cardSurface,
      textStyle: TextStyle(color: OwnerColors.primaryText),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: OwnerColors.cardSurface,
      contentTextStyle: TextStyle(color: OwnerColors.primaryText),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: OwnerColors.primary,
        foregroundColor: OwnerColors.background,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: OwnerColors.primary,
        foregroundColor: OwnerColors.background,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: OwnerColors.primary),
    ),
    dividerColor: OwnerColors.border,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: OwnerColors.inputBackground,
      hintStyle: const TextStyle(color: OwnerColors.mutedText),
      labelStyle: const TextStyle(color: OwnerColors.secondaryText),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: OwnerColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: OwnerColors.primary, width: 1.5),
      ),
    ),
    chipTheme: const ChipThemeData(
      backgroundColor: OwnerColors.unselectedChip,
      selectedColor: OwnerColors.primary,
      side: BorderSide(color: OwnerColors.border),
      labelStyle: TextStyle(color: OwnerColors.primaryText),
      secondaryLabelStyle: TextStyle(color: OwnerColors.background),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: OwnerColors.cardSurface,
      selectedItemColor: OwnerColors.primary,
      unselectedItemColor: OwnerColors.mutedText,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: OwnerColors.cardSurface,
      indicatorColor: OwnerColors.primary.withValues(alpha: 0.18),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          color: states.contains(WidgetState.selected)
              ? OwnerColors.primary
              : OwnerColors.mutedText,
        ),
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: OwnerColors.primary,
    ),
  );
}
