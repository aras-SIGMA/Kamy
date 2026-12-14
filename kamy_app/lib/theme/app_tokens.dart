import 'package:flutter/material.dart';

/// Token warna semantik. Palet terang mengikuti referensi biru/putih;
/// palet gelap memakai versi gelap dari token yang sama.
abstract final class AppColors {
  static const bgBase = Color(0xFFF7F9FD);
  static const surfaceRaised = Color(0xFFFFFFFF);
  static const surfaceSubtle = Color(0xFFEEF2FB);
  static const surfaceInverse = Color(0xFFFFFFFF);
  static const primary = Color(0xFF2A63F5);
  static const primaryPressed = Color(0xFF1E4FC7);
  static const primaryDisabled = Color(0xFFB9C8F2);
  static const textPrimary = Color(0xFF12183A);
  static const textOnPrimary = Color(0xFFFFFFFF);
  static const textMuted = Color(0xFF5B6486);
  static const textOnPastel = Color(0xFF12183A);
  static const textMutedOnPastel = Color(0xFF4A5573);
  static const border = Color(0xFFE4E9F5);
  static const danger = Color(0xFFE5484D);
  static const frostOverlay = Color(0xB3FFFFFF);
  static const frostOverlayDark = Color(0xB31A2140);

  static const cardBlue = Color(0xFFDCE8FF);
  static const cardOrange = Color(0xFFFFE3C2);
  static const cardPurple = Color(0xFFE4E0FF);
  static const cardTeal = Color(0xFFD3F3EE);
  static const cardYellow = Color(0xFFFFF1C2);

  static const accentBlue = Color(0xFF2A63F5);
  static const accentOrange = Color(0xFFFFA21A);
  static const accentPurple = Color(0xFF7C6BF2);
  static const accentTeal = Color(0xFF20BFA9);
  static const accentBluePressed = Color(0xFF1E4FC7);
  static const accentOrangePressed = Color(0xFFD97F00);
  static const accentPurplePressed = Color(0xFF6352D6);
  static const accentTealPressed = Color(0xFF159E8C);
  static const onLightAccent = Color(0xFF0B0E1C);
}

abstract final class AppSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
}

abstract final class AppRadius {
  static const double small = 10;
  static const double medium = 14;
  static const double card = 20;
  static const double large = 28;
  static const double pill = 9999;
}

abstract final class AppText {
  static const fontHeadline = 'Space Grotesk';
  static const fontBody = 'Manrope';
  static const double display = 28;
  static const double heading = 22;
  static const double subheading = 18;
  static const double body = 15;
  static const double caption = 12;
}
