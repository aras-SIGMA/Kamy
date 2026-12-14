import 'package:flutter/material.dart';

import '../data/preferences.dart';
import 'app_tokens.dart';

export 'app_tokens.dart';

class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.bgBase,
    required this.surfaceRaised,
    required this.surfaceSubtle,
    required this.surfaceInverse,
    required this.primary,
    required this.primaryPressed,
    required this.primaryDisabled,
    required this.textPrimary,
    required this.textOnPrimary,
    required this.textMuted,
    required this.textOnPastel,
    required this.textMutedOnPastel,
    required this.border,
    required this.danger,
    required this.cardBlue,
    required this.cardOrange,
    required this.cardPurple,
    required this.cardTeal,
    required this.cardYellow,
    required this.frostOverlay,
    required this.frostBlur,
  });

  static const light = AppPalette(
    bgBase: AppColors.bgBase,
    surfaceRaised: AppColors.surfaceRaised,
    surfaceSubtle: AppColors.surfaceSubtle,
    surfaceInverse: AppColors.surfaceInverse,
    primary: AppColors.primary,
    primaryPressed: AppColors.primaryPressed,
    primaryDisabled: AppColors.primaryDisabled,
    textPrimary: AppColors.textPrimary,
    textOnPrimary: AppColors.textOnPrimary,
    textMuted: AppColors.textMuted,
    textOnPastel: AppColors.textOnPastel,
    textMutedOnPastel: AppColors.textMutedOnPastel,
    border: AppColors.border,
    danger: AppColors.danger,
    cardBlue: AppColors.cardBlue,
    cardOrange: AppColors.cardOrange,
    cardPurple: AppColors.cardPurple,
    cardTeal: AppColors.cardTeal,
    cardYellow: AppColors.cardYellow,
    frostOverlay: AppColors.frostOverlay,
    frostBlur: 18,
  );

  static const dark = AppPalette(
    bgBase: Color(0xFF0F1428),
    surfaceRaised: Color(0xFF1A2140),
    surfaceSubtle: Color(0xFF151B33),
    surfaceInverse: Color(0xFFFFFFFF),
    primary: AppColors.primary,
    primaryPressed: AppColors.primaryPressed,
    primaryDisabled: Color(0xFF3A4470),
    textPrimary: Color(0xFFFFFFFF),
    textOnPrimary: AppColors.textOnPrimary,
    textMuted: Color(0xFFA9B2D0),
    textOnPastel: AppColors.textOnPastel,
    textMutedOnPastel: AppColors.textMutedOnPastel,
    border: Color(0xFF2A3358),
    danger: Color(0xFFF87171),
    cardBlue: AppColors.cardBlue,
    cardOrange: AppColors.cardOrange,
    cardPurple: AppColors.cardPurple,
    cardTeal: AppColors.cardTeal,
    cardYellow: AppColors.cardYellow,
    frostOverlay: AppColors.frostOverlayDark,
    frostBlur: 18,
  );

  static const _accents = {
    AccentPreference.lime: AppColors.accentBlue,
    AccentPreference.mint: AppColors.accentOrange,
    AccentPreference.pink: AppColors.accentPurple,
    AccentPreference.lavender: AppColors.accentTeal,
  };

  static const _pressedAccents = {
    AccentPreference.lime: AppColors.accentBluePressed,
    AccentPreference.mint: AppColors.accentOrangePressed,
    AccentPreference.pink: AppColors.accentPurplePressed,
    AccentPreference.lavender: AppColors.accentTealPressed,
  };

  static const _onAccents = {
    AccentPreference.lime: AppColors.textOnPrimary,
    AccentPreference.mint: AppColors.onLightAccent,
    AccentPreference.pink: AppColors.onLightAccent,
    AccentPreference.lavender: AppColors.onLightAccent,
  };

  final Color bgBase;
  final Color surfaceRaised;
  final Color surfaceSubtle;
  final Color surfaceInverse;
  final Color primary;
  final Color primaryPressed;
  final Color primaryDisabled;
  final Color textPrimary;
  final Color textOnPrimary;
  final Color textMuted;
  final Color textOnPastel;
  final Color textMutedOnPastel;
  final Color border;
  final Color danger;
  final Color cardBlue;
  final Color cardOrange;
  final Color cardPurple;
  final Color cardTeal;
  final Color cardYellow;
  final Color frostOverlay;
  final double frostBlur;

  static AppPalette withAccent(AppPalette base, AccentPreference accent) {
    return base.copyWith(
      primary: _accents[accent] ?? AppColors.primary,
      primaryPressed: _pressedAccents[accent] ?? AppColors.primaryPressed,
      textOnPrimary: _onAccents[accent] ?? AppColors.textOnPrimary,
    );
  }

  @override
  AppPalette copyWith({
    Color? bgBase,
    Color? surfaceRaised,
    Color? surfaceSubtle,
    Color? surfaceInverse,
    Color? primary,
    Color? primaryPressed,
    Color? primaryDisabled,
    Color? textPrimary,
    Color? textOnPrimary,
    Color? textMuted,
    Color? textOnPastel,
    Color? textMutedOnPastel,
    Color? border,
    Color? danger,
    Color? cardBlue,
    Color? cardOrange,
    Color? cardPurple,
    Color? cardTeal,
    Color? cardYellow,
    Color? frostOverlay,
    double? frostBlur,
  }) {
    return AppPalette(
      bgBase: bgBase ?? this.bgBase,
      surfaceRaised: surfaceRaised ?? this.surfaceRaised,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      surfaceInverse: surfaceInverse ?? this.surfaceInverse,
      primary: primary ?? this.primary,
      primaryPressed: primaryPressed ?? this.primaryPressed,
      primaryDisabled: primaryDisabled ?? this.primaryDisabled,
      textPrimary: textPrimary ?? this.textPrimary,
      textOnPrimary: textOnPrimary ?? this.textOnPrimary,
      textMuted: textMuted ?? this.textMuted,
      textOnPastel: textOnPastel ?? this.textOnPastel,
      textMutedOnPastel: textMutedOnPastel ?? this.textMutedOnPastel,
      border: border ?? this.border,
      danger: danger ?? this.danger,
      cardBlue: cardBlue ?? this.cardBlue,
      cardOrange: cardOrange ?? this.cardOrange,
      cardPurple: cardPurple ?? this.cardPurple,
      cardTeal: cardTeal ?? this.cardTeal,
      cardYellow: cardYellow ?? this.cardYellow,
      frostOverlay: frostOverlay ?? this.frostOverlay,
      frostBlur: frostBlur ?? this.frostBlur,
    );
  }

  @override
  AppPalette lerp(covariant AppPalette? other, double t) {
    if (other == null) {
      return this;
    }

    return AppPalette(
      bgBase: Color.lerp(bgBase, other.bgBase, t)!,
      surfaceRaised: Color.lerp(surfaceRaised, other.surfaceRaised, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      surfaceInverse: Color.lerp(surfaceInverse, other.surfaceInverse, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryPressed: Color.lerp(primaryPressed, other.primaryPressed, t)!,
      primaryDisabled: Color.lerp(primaryDisabled, other.primaryDisabled, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textOnPrimary: Color.lerp(textOnPrimary, other.textOnPrimary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      textOnPastel: Color.lerp(textOnPastel, other.textOnPastel, t)!,
      textMutedOnPastel: Color.lerp(
        textMutedOnPastel,
        other.textMutedOnPastel,
        t,
      )!,
      border: Color.lerp(border, other.border, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      cardBlue: Color.lerp(cardBlue, other.cardBlue, t)!,
      cardOrange: Color.lerp(cardOrange, other.cardOrange, t)!,
      cardPurple: Color.lerp(cardPurple, other.cardPurple, t)!,
      cardTeal: Color.lerp(cardTeal, other.cardTeal, t)!,
      cardYellow: Color.lerp(cardYellow, other.cardYellow, t)!,
      frostOverlay: Color.lerp(frostOverlay, other.frostOverlay, t)!,
      frostBlur: frostBlur + (other.frostBlur - frostBlur) * t,
    );
  }
}

extension AppThemeContext on BuildContext {
  AppPalette get appColors =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}

ThemeData buildAppTheme({
  required AppThemePreference theme,
  required AccentPreference accent,
}) {
  final isDark = theme == AppThemePreference.dark;
  final base = isDark ? AppPalette.dark : AppPalette.light;
  final palette = AppPalette.withAccent(base, accent);

  ColorScheme colorScheme() {
    return isDark
        ? ColorScheme.dark(
            primary: palette.primary,
            onPrimary: palette.textOnPrimary,
            secondary: palette.primary,
            onSecondary: palette.textOnPrimary,
            surface: palette.surfaceRaised,
            onSurface: palette.textPrimary,
            surfaceContainerHighest: palette.surfaceSubtle,
            outline: palette.border,
            error: palette.danger,
          )
        : ColorScheme.light(
            primary: palette.primary,
            onPrimary: palette.textOnPrimary,
            secondary: palette.primary,
            onSecondary: palette.textOnPrimary,
            surface: palette.surfaceRaised,
            onSurface: palette.textPrimary,
            surfaceContainerHighest: palette.surfaceSubtle,
            outline: palette.border,
            error: palette.danger,
          );
  }

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme(),
    scaffoldBackgroundColor: palette.bgBase,
    extensions: [palette],
    textTheme: TextTheme(
      titleLarge: TextStyle(
        fontFamily: AppText.fontHeadline,
        fontVariations: const [FontVariation('wght', 700)],
        fontSize: AppText.heading,
        fontWeight: FontWeight.w700,
        height: 1.25,
        color: palette.textPrimary,
      ),
      headlineSmall: TextStyle(
        fontFamily: AppText.fontHeadline,
        fontVariations: const [FontVariation('wght', 700)],
        fontSize: AppText.heading,
        fontWeight: FontWeight.w700,
        height: 1.25,
        color: palette.textPrimary,
      ),
      bodyMedium: TextStyle(
        fontSize: AppText.body,
        height: 1.45,
        color: palette.textPrimary,
      ),
      bodySmall: TextStyle(
        fontSize: AppText.caption,
        height: 1.35,
        color: palette.textMuted,
      ),
    ),
  );
}

Locale appLocale(LocalePreference preference) {
  switch (preference) {
    case LocalePreference.indonesian:
      return const Locale('id');
    case LocalePreference.english:
      return const Locale('en');
  }
}
