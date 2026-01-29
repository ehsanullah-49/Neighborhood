import 'package:flutter/material.dart';

class AppColors {
  // Primary (Modern Violet/Blue Gradient Base)
  static const Color primary = Color(0xFF6B4EFF);
  static const Color onPrimary = Colors.white;
  static const Color primaryContainer = Color(0xFFEADDFF);
  static const Color onPrimaryContainer = Color(0xFF21005D);

  // Secondary (Teal/Aqua accent)
  static const Color secondary = Color(0xFF00C4B4);
  static const Color onSecondary = Colors.white;
  static const Color secondaryContainer = Color(0xFF9FF2EA);
  static const Color onSecondaryContainer = Color(0xFF00201D);

  // Tertiary (Soft Pink/Red for warmth)
  static const Color tertiary = Color(0xFFFF6B6B);
  static const Color onTertiary = Colors.white;
  static const Color tertiaryContainer = Color(0xFFFFDAD6);
  static const Color onTertiaryContainer = Color(0xFF410002);

  // Neutral / Background
  static const Color background = Color(0xFFF9F9FC); // Very light grey-blue
  static const Color onBackground = Color(0xFF1A1C1E);
  static const Color surface = Colors.white;
  static const Color onSurface = Color(0xFF1A1C1E);
  static const Color surfaceDark = Color(0xFF1C1B1F);
  static const Color backgroundDark = Color(0xFF1C1B1F);
  static const Color onSurfaceDark = Color(0xFFE6E1E5);

  // Surface Variants
  static const Color surfaceVariant = Color(0xFFE7E0EC);
  static const Color onSurfaceVariant = Color(0xFF49454F);

  // Custom Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF6B4EFF), Color(0xFF6B4EFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient loginGradient = LinearGradient(
    colors: [Color(0xFFF0F4FF), Color(0xFFF9F9FC)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // Status
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFFC107);
  static const Color error = Color(0xFFBA1A1A);
  static const Color onError = Colors.white;

  // Glassmorphism
  static Color glassWhite = Colors.white.withOpacity(0.85);
  static Color glassBlack = Colors.black.withOpacity(0.6);
}
