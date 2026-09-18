import 'package:flutter/material.dart';

class AppTheme {
  static const _font = 'NotoSansKR';

  static const background    = Color(0xFFF9F7F4);
  static const surface       = Color(0xFFF2EFE9);
  static const textPrimary   = Color(0xFF1A1A2E);
  static const textSecondary = Color(0xFF94A3B8);
  static const divider       = Color(0xFFE5E1D8);

  static const displayDate  = TextStyle(fontFamily: _font, fontSize: 28, fontWeight: FontWeight.w600, color: textPrimary, height: 1.2);
  static const emotionLabel = TextStyle(fontFamily: _font, fontSize: 14, fontWeight: FontWeight.w500, color: textPrimary, height: 1.3);
  static const bodyText     = TextStyle(fontFamily: _font, fontSize: 16, fontWeight: FontWeight.w400, color: textPrimary, height: 1.6);
  static const calendarDay  = TextStyle(fontFamily: _font, fontSize: 13, fontWeight: FontWeight.w400, color: textPrimary, height: 1.0);
  static const caption      = TextStyle(fontFamily: _font, fontSize: 12, fontWeight: FontWeight.w400, color: textPrimary, height: 1.4);

  static ThemeData get theme => ThemeData(
    scaffoldBackgroundColor: background,
    fontFamily: _font,
    colorScheme: const ColorScheme.light(
      primary: textPrimary,
      surface: surface,
    ),
  );
}
