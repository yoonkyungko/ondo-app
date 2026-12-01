import 'package:flutter/material.dart';
import '../data/theme_service.dart';

class AppTheme {
  static const _font = 'NotoSansKR';

  static Color get textPrimary => themeNotifier.value == AppThemeId.dark
      ? const Color(0xFFFFFFFF)
      : const Color(0xFF1A1A2E);
  static const textSecondary = Color(0xFF94A3B8);

  static Color get background => _bg[themeNotifier.value]!;
  static Color get surface    => _sf[themeNotifier.value]!;
  static Color get divider    => _dv[themeNotifier.value]!;

  static const _bg = <AppThemeId, Color>{
    AppThemeId.base:     Color(0xFFF9F7F4),
    AppThemeId.lavender: Color(0xFFF5F3FF),
    AppThemeId.dark:     Color(0xFF1A1A2E),
  };
  static const _sf = <AppThemeId, Color>{
    AppThemeId.base:     Color(0xFFF2EFE9),
    AppThemeId.lavender: Color(0xFFEBE6F5),
    AppThemeId.dark:     Color(0xFF242444),
  };
  static const _dv = <AppThemeId, Color>{
    AppThemeId.base:     Color(0xFFE5E1D8),
    AppThemeId.lavender: Color(0xFFD9D1EC),
    AppThemeId.dark:     Color(0xFF363660),
  };

  static TextStyle get displayDate  => TextStyle(fontFamily: _font, fontSize: 28, fontWeight: FontWeight.w600, color: textPrimary, height: 1.2);
  static TextStyle get emotionLabel => TextStyle(fontFamily: _font, fontSize: 14, fontWeight: FontWeight.w500, color: textPrimary, height: 1.3);
  static TextStyle get bodyText     => TextStyle(fontFamily: _font, fontSize: 16, fontWeight: FontWeight.w400, color: textPrimary, height: 1.6);
  static TextStyle get calendarDay  => TextStyle(fontFamily: _font, fontSize: 13, fontWeight: FontWeight.w400, color: textPrimary, height: 1.0);
  static TextStyle get caption      => TextStyle(fontFamily: _font, fontSize: 12, fontWeight: FontWeight.w400, color: textPrimary, height: 1.4);

  static ThemeData themeDataFor(AppThemeId id) => ThemeData(
    scaffoldBackgroundColor: _bg[id]!,
    fontFamily: _font,
    colorScheme: ColorScheme.light(primary: _tp[id]!, surface: _sf[id]!),
  );

  static const _tp = <AppThemeId, Color>{
    AppThemeId.base:     Color(0xFF1A1A2E),
    AppThemeId.lavender: Color(0xFF1A1A2E),
    AppThemeId.dark:     Color(0xFFFFFFFF),
  };

  static ThemeData get theme => themeDataFor(AppThemeId.base);
}
