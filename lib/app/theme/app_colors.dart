part of '../app.dart';

class AppColors {
  static const brandPrimary = Color(0xFFE8470F);
  static const brandDarkOrange = Color(0xFFD4380D);
  static const brandDeepChiliRed = Color(0xFFB3261E);
  static const brandRoastRed = Color(0xFF7A1410);
  static const brandWarmCream = Color(0xFFFDEBDD);
  static const brandSoftPeach = Color(0xFFF9D4B4);
  static const brandWhite = Color(0xFFFFFFFF);
  static const brandCharcoal = Color(0xFF1A1A1A);
  static const brandWarmGray = Color(0xFF6B5E57);
  static const brandGold = Color(0xFFF5A623);
  static const brandSunnyYellow = Color(0xFFF6B93B);
  static const brandLightSand = Color(0xFFF3DCCB);

  static const primary = brandPrimary;
  static const buttonGradientStart = brandPrimary;
  static const buttonGradientEnd = brandDarkOrange;
  static const logoOrange = brandPrimary;
  static const logoAccent = brandDarkOrange;

  static const background = brandCharcoal;
  static const cardSurface = Color(0xFF1C1C1E);
  static const inputBackground = Color(0xFF202020);
  static const unselectedChip = Color(0xFF262626);
  static const border = Color(0xFF2E2E2E);

  static const primaryTextColor = brandWhite;
  static const secondaryTextColor = Color(0xFFA3A3A3);
  static const mutedText = Color(0xFF7A7A7A);
  static const rating = brandGold;

  static const ember = primary;
  static const deepOrange = logoAccent;
  static const lightOrange = primary;
  static const dark = background;
  static const darkBrown = cardSurface;
  static const lightText = primaryTextColor;
  static const pureWhite = primaryTextColor;
  static const pureCream = primaryTextColor;

  static const cream = background;
  static const white = cardSurface;
  static const primaryText = primaryTextColor;
  static const secondaryText = secondaryTextColor;
  static const surface = background;
  static const card = cardSurface;

  static bool _isDark = true;
  static bool get isDark => _isDark;

  static void setDarkMode(bool dark) {
    _isDark = dark;
  }
}

class OwnerColors {
  static const primary = Color(0xFFFF6B00);
  static const buttonGradientStart = Color(0xFFFF8A00);
  static const buttonGradientEnd = Color(0xFFFF4D00);
  static const logoOrange = Color(0xFFF97316);
  static const accent = Color(0xFFE8480C);

  static const background = Color(0xFF121212);
  static const cardSurface = Color(0xFF1C1C1E);
  static const inputBackground = Color(0xFF202020);
  static const unselectedChip = Color(0xFF262626);
  static const border = Color(0xFF2E2E2E);

  static const primaryText = Color(0xFFFFFFFF);
  static const secondaryText = Color(0xFFA3A3A3);
  static const mutedText = Color(0xFF7A7A7A);

  static const rating = Color(0xFFFFB400);
}
