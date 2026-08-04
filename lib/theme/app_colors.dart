import 'package:flutter/material.dart';

/// Uygulamanın temaya bağlı renk token'ları — "Mürekkep" tasarım dili.
/// Açık/koyu değerlere `context.colors.<token>` ile erişilir.
///
/// Mürekkep: monokrom, tipografik, düz (gölgesiz) bir dil. Vurgu rengi açık
/// temada neredeyse siyah "mürekkep", koyu temada krem tona döner.
class AppColors extends ThemeExtension<AppColors> {
  // Köşe yarıçapları (px) — tüm uygulamada tutarlı kullanılır.
  static const double radiusL = 14;
  static const double radiusM = 10;
  static const double radiusS = 8;

  // Yüzeyler
  final Color scaffoldBg;
  final Color surface;
  final Color surfaceVariant;

  // Metin
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;

  // Çizgi / gölge / girdi
  final Color cardBorder;
  final Color shadow;
  final Color inputFill;

  // Alt menü
  final Color navBarBg;
  final Color navBarInactive;

  // Vurgu (temaya bağlı — açık: mürekkep, koyu: krem)
  final Color accent;
  final Color onAccent;
  final Color accentSoft;
  final Color onAccentSoft;
  final Color gold;

  // Anlamsal
  final Color income;
  final Color expense;

  // Kazanç/kayıp (alım gücü kartı — birime göre yön değişir, renk değişmez)
  final Color gainColor;
  final Color lossColor;

  // Hero (koyu blok kart)
  final Color heroBg;
  final Color onHero;

  // Grafik paleti (kategori/trend grafikleri)
  final List<Color> chart;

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
    required this.accent,
    required this.onAccent,
    required this.accentSoft,
    required this.onAccentSoft,
    required this.gold,
    required this.income,
    required this.expense,
    required this.gainColor,
    required this.lossColor,
    required this.heroBg,
    required this.onHero,
    required this.chart,
  });

  static const AppColors light = AppColors(
    scaffoldBg: Color(0xFFF4F3EE),
    surface: Color(0xFFFDFCF9),
    surfaceVariant: Color(0xFFEAE8E0),
    textPrimary: Color(0xFF191914),
    textSecondary: Color(0xFF5F5E55),
    textTertiary: Color(0xFF96948A),
    cardBorder: Color(0xFFDCDAD0),
    shadow: Colors.transparent,
    inputFill: Color(0xFFEAE8E0),
    navBarBg: Color(0xFFFDFCF9),
    navBarInactive: Color(0xFF96948A),
    accent: Color(0xFF1C1C17),
    onAccent: Color(0xFFF5F4EF),
    accentSoft: Color(0xFFE7E5DA),
    onAccentSoft: Color(0xFF3B3A2F),
    gold: Color(0xFF8A7B45),
    income: Color(0xFF2A7A50),
    expense: Color(0xFFAE402E),
    gainColor: Color(0xFF2A7A50),
    lossColor: Color(0xFFAE402E),
    heroBg: Color(0xFF1C1C17),
    onHero: Color(0xFFF5F4EF),
    chart: [
      Color(0xFF23231D),
      Color(0xFF57564A),
      Color(0xFF8B897B),
      Color(0xFFB5B3A4),
      Color(0xFF8A7B45),
      Color(0xFF9C4A38),
      Color(0xFF3E6E56),
      Color(0xFF6E7E8E),
    ],
  );

  static const AppColors dark = AppColors(
    scaffoldBg: Color(0xFF151512),
    surface: Color(0xFF1D1D19),
    surfaceVariant: Color(0xFF26261F),
    textPrimary: Color(0xFFEBEAE2),
    textSecondary: Color(0xFFA5A499),
    textTertiary: Color(0xFF6F6E64),
    cardBorder: Color(0xFF2D2D26),
    shadow: Colors.transparent,
    inputFill: Color(0xFF26261F),
    navBarBg: Color(0xFF191915),
    navBarInactive: Color(0xFF6F6E64),
    accent: Color(0xFFEBEAE2),
    onAccent: Color(0xFF171712),
    accentSoft: Color(0xFF26261F),
    onAccentSoft: Color(0xFFD6D4C4),
    gold: Color(0xFFC0AE6A),
    income: Color(0xFF5CB183),
    expense: Color(0xFFDE7863),
    gainColor: Color(0xFF5CB183),
    lossColor: Color(0xFFDE7863),
    heroBg: Color(0xFFEBEAE2),
    onHero: Color(0xFF171712),
    chart: [
      Color(0xFFEBEAE2),
      Color(0xFFB5B3A4),
      Color(0xFF8B897B),
      Color(0xFF57564A),
      Color(0xFFC0AE6A),
      Color(0xFFC97D66),
      Color(0xFF6FA98A),
      Color(0xFF8E9EAE),
    ],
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
    Color? accent,
    Color? onAccent,
    Color? accentSoft,
    Color? onAccentSoft,
    Color? gold,
    Color? income,
    Color? expense,
    Color? gainColor,
    Color? lossColor,
    Color? heroBg,
    Color? onHero,
    List<Color>? chart,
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
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      accentSoft: accentSoft ?? this.accentSoft,
      onAccentSoft: onAccentSoft ?? this.onAccentSoft,
      gold: gold ?? this.gold,
      income: income ?? this.income,
      expense: expense ?? this.expense,
      gainColor: gainColor ?? this.gainColor,
      lossColor: lossColor ?? this.lossColor,
      heroBg: heroBg ?? this.heroBg,
      onHero: onHero ?? this.onHero,
      chart: chart ?? this.chart,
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
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      onAccentSoft: Color.lerp(onAccentSoft, other.onAccentSoft, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      income: Color.lerp(income, other.income, t)!,
      expense: Color.lerp(expense, other.expense, t)!,
      gainColor: Color.lerp(gainColor, other.gainColor, t)!,
      lossColor: Color.lerp(lossColor, other.lossColor, t)!,
      heroBg: Color.lerp(heroBg, other.heroBg, t)!,
      onHero: Color.lerp(onHero, other.onHero, t)!,
      chart: [
        for (var i = 0; i < chart.length; i++)
          Color.lerp(chart[i], other.chart[i % other.chart.length], t)!,
      ],
    );
  }
}

extension AppColorsX on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}
