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
    pastelPink: AppColors.pastelPink,
    pastelLime: AppColors.pastelLime,
    pastelMint: AppColors.pastelMint,
    pastelLavender: AppColors.pastelLavender,
  );

  static const dark = AppPalette(
    bgBase: Color(0xFF111111),
    surfaceRaised: Color(0xFF262626),
    surfaceSubtle: Color(0xFF1B1B1B),
    surfaceInverse: AppColors.surfaceInverse,
    primary: AppColors.primary,
    primaryPressed: AppColors.primaryPressed,
    primaryDisabled: Color(0xFF3A3A3A),
    textPrimary: Color(0xFFFFFFFF),
    textOnPrimary: AppColors.textOnPrimary,
    textMuted: Color(0xFF9A9A9A),
    textOnPastel: AppColors.textOnPastel,
    textMutedOnPastel: AppColors.textMutedOnPastel,
    border: Color(0xFF333333),
    danger: Color(0xFFF87171),
    pastelPink: AppColors.pastelPink,
    pastelLime: AppColors.pastelLime,
    pastelMint: AppColors.pastelMint,
    pastelLavender: AppColors.pastelLavender,
  );

  static const _accents = {
    AccentPreference.lime: Color(0xFFD7F56C),
    AccentPreference.mint: Color(0xFFBFF0DE),
    AccentPreference.pink: Color(0xFFF6CFE2),
    AccentPreference.lavender: Color(0xFFDED8FA),
  };

  static const _pressedAccents = {
    AccentPreference.lime: Color(0xFFC4E85A),
    AccentPreference.mint: Color(0xFFA8DDC9),
    AccentPreference.pink: Color(0xFFE8B7CE),
    AccentPreference.lavender: Color(0xFFCBC3EE),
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
  final Color pastelPink;
  final Color pastelLime;
  final Color pastelMint;
  final Color pastelLavender;

  static AppPalette withAccent(AppPalette base, AccentPreference accent) {
    return base.copyWith(
      primary: _accents[accent] ?? AppColors.primary,
      primaryPressed: _pressedAccents[accent] ?? AppColors.primaryPressed,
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
    Color? pastelPink,
    Color? pastelLime,
    Color? pastelMint,
    Color? pastelLavender,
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
      pastelPink: pastelPink ?? this.pastelPink,
      pastelLime: pastelLime ?? this.pastelLime,
      pastelMint: pastelMint ?? this.pastelMint,
      pastelLavender: pastelLavender ?? this.pastelLavender,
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
      pastelPink: Color.lerp(pastelPink, other.pastelPink, t)!,
      pastelLime: Color.lerp(pastelLime, other.pastelLime, t)!,
      pastelMint: Color.lerp(pastelMint, other.pastelMint, t)!,
      pastelLavender: Color.lerp(pastelLavender, other.pastelLavender, t)!,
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
      headlineSmall: TextStyle(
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

Locale? appLocale(LocalePreference preference) {
  switch (preference) {
    case LocalePreference.indonesian:
      return const Locale('id');
    case LocalePreference.english:
      return const Locale('en');
    case LocalePreference.system:
      return null;
  }
}
