import 'package:flutter/material.dart';

/// Token warna semantik dari design.md. Tema gelap meng-override nilai yang sama.
abstract final class AppColors {
  static const bgBase = Color(0xFFFAFBF5);
  static const surfaceRaised = Color(0xFFFFFFFF);
  static const surfaceSubtle = Color(0xFFF0F2E9);
  static const surfaceInverse = Color(0xFFFFFFFF);
  static const primary = Color(0xFFD7F56C);
  static const primaryPressed = Color(0xFFC4E85A);
  static const primaryDisabled = Color(0xFFE6E8DD);
  static const textPrimary = Color(0xFF1A1C14);
  static const textOnPrimary = Color(0xFF111111);
  static const textMuted = Color(0xFF5E6354);
  static const textOnPastel = Color(0xFF1A1A1A);
  static const textMutedOnPastel = Color(0xFF4A4A4A);
  static const border = Color(0xFFE3E7D7);
  static const danger = Color(0xFFC2413B);
  static const pastelPink = Color(0xFFF6CFE2);
  static const pastelLime = Color(0xFFE3F79C);
  static const pastelMint = Color(0xFFBFF0DE);
  static const pastelLavender = Color(0xFFDED8FA);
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
  static const double small = 8;
  static const double medium = 12;
  static const double card = 16;
  static const double large = 24;
  static const double pill = 9999;
}

abstract final class AppText {
  static const double display = 28;
  static const double heading = 22;
  static const double subheading = 18;
  static const double body = 15;
  static const double caption = 12;
}
