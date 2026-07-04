import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_theme.dart';

/// Tema tercihini tutar ve cihazda kalıcı hale getirir.
class ThemeService {
  ThemeService._();

  static const _prefKey = 'theme_mode'; // 'light' | 'dark'

  static final ValueNotifier<ThemeMode> themeMode =
      ValueNotifier(ThemeMode.light);

  static bool get isDark => themeMode.value == ThemeMode.dark;

  /// Kayıtlı tercihi okur — main() içinde runApp'ten önce çağrılır.
  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefKey);
    themeMode.value = saved == 'dark' ? ThemeMode.dark : ThemeMode.light;
    _applySystemOverlay();
  }

  static Future<void> setDark(bool isDark) async {
    themeMode.value = isDark ? ThemeMode.dark : ThemeMode.light;
    _applySystemOverlay();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, isDark ? 'dark' : 'light');
  }

  static void _applySystemOverlay() {
    SystemChrome.setSystemUIOverlayStyle(
      AppTheme.overlayStyle(isDark ? Brightness.dark : Brightness.light),
    );
  }
}
