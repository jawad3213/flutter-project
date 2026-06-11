import 'package:flutter/material.dart';

class AppColors {
  static const background = Color(0xFF101507);
  static const backgroundForest = Color(0xFF0F1A05);
  static const surfaceLow = Color(0xFF181D0F);
  static const surface = Color(0xFF1C2112);
  static const surfaceHigh = Color(0xFF272C1C);
  static const surfaceHighest = Color(0xFF313726);
  static const surfaceHeader = Color(0xFF2D4435);
  static const surfaceVariant = Color(0xFF313726);
  static const textPrimary = Color(0xFFE0E5CD);
  static const textSecondary = Color(0xFF8FA18B);
  static const textMuted = Color(0xFFD4C4AE);
  static const textMint = Color(0xFF3DBE8A);
  static const primary = Color(0xFFF9BC41);
  static const primaryContainer = Color(0xFFEBB035);
  static const onPrimary = Color(0xFF412D00);
  static const onPrimaryContainer = Color(0xFF624500);
  static const buttonDarkText = Color(0xFF1B2011);
  static const secondary = Color(0xFF7DD8B3);
  static const secondaryContainer = Color(0xFF017455);
  static const onSecondaryContainer = Color(0xFF9BF6D0);
  static const outline = Color(0xFF9C8F7B);
  static const outlineVariant = Color(0xFF504535);
  static const error = Color(0xFFFFB4AB);
}

class AppSpacing {
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

class AppRadii {
  static const BorderRadius pill = BorderRadius.all(Radius.circular(999));
  static const BorderRadius large = BorderRadius.all(Radius.circular(16));
}

class AppTextStyles {
  static const TextStyle display = TextStyle(
    fontSize: 32,
    height: 1.25,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static const TextStyle headline = TextStyle(
    fontSize: 20,
    height: 1.4,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle body = TextStyle(
    fontSize: 16,
    height: 1.5,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 14,
    height: 1.4,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle titleSmall = TextStyle(
    fontSize: 14,
    height: 1.4,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.4,
  );
}
