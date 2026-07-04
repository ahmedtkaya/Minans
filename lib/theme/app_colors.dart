import 'package:flutter/material.dart';

/// Uygulamanın temaya bağlı renk token'ları.
/// Açık/koyu değerlere `context.colors.<token>` ile erişilir.
class AppColors extends ThemeExtension<AppColors> {
  // Marka renkleri — iki temada da aynı.
  static const Color accent = Color(0xFFACCFA3);
  static const Color danger = Color(0xFFE24B4A);

  final Color scaffoldBg;
  final Color surface;
  final Color surfaceVariant;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color cardBorder;
  final Color shadow;
  final Color inputFill;
  final Color navBarBg;
  final Color navBarInactive;

  const AppColors({
    required this.scaffoldBg,
    required this.surface,
    required this.surfaceVariant,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.cardBorder,
    required this.shadow,
    required this.inputFill,
    required this.navBarBg,
    required this.navBarInactive,
  });

  static const AppColors light = AppColors(
    scaffoldBg: Color(0xFFF5F6FA),
    surface: Colors.white,
    surfaceVariant: Color(0xFFF5F6FA),
    textPrimary: Colors.black87,
    textSecondary: Colors.black45,
    textTertiary: Colors.black26,
    cardBorder: Color(0x0F000000),
    shadow: Color(0x0F000000),
    inputFill: Color(0xFFF5F6FA),
    navBarBg: Colors.white,
    navBarInactive: Colors.black38,
  );

  static const AppColors dark = AppColors(
    scaffoldBg: Color(0xFF121417),
    surface: Color(0xFF1C1F23),
    surfaceVariant: Color(0xFF25292E),
    textPrimary: Color(0xFFE8EAED),
    textSecondary: Color(0xFF9AA0A6),
    textTertiary: Color(0xFF5F6368),
    cardBorder: Color(0x14FFFFFF),
    shadow: Colors.transparent,
    inputFill: Color(0xFF25292E),
    navBarBg: Color(0xFF1C1F23),
    navBarInactive: Color(0xFF5F6368),
  );

  @override
  AppColors copyWith({
    Color? scaffoldBg,
    Color? surface,
    Color? surfaceVariant,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? cardBorder,
    Color? shadow,
    Color? inputFill,
    Color? navBarBg,
    Color? navBarInactive,
  }) {
    return AppColors(
      scaffoldBg: scaffoldBg ?? this.scaffoldBg,
      surface: surface ?? this.surface,
      surfaceVariant: surfaceVariant ?? this.surfaceVariant,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      cardBorder: cardBorder ?? this.cardBorder,
      shadow: shadow ?? this.shadow,
      inputFill: inputFill ?? this.inputFill,
      navBarBg: navBarBg ?? this.navBarBg,
      navBarInactive: navBarInactive ?? this.navBarInactive,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      scaffoldBg: Color.lerp(scaffoldBg, other.scaffoldBg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceVariant: Color.lerp(surfaceVariant, other.surfaceVariant, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
      inputFill: Color.lerp(inputFill, other.inputFill, t)!,
      navBarBg: Color.lerp(navBarBg, other.navBarBg, t)!,
      navBarInactive: Color.lerp(navBarInactive, other.navBarInactive, t)!,
    );
  }
}

extension AppColorsX on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}
