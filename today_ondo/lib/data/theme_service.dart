import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

enum AppThemeId { base, lavender, dark }

final themeNotifier = ValueNotifier<AppThemeId>(AppThemeId.base);

void initTheme() {
  final name = Hive.box('prefs').get('theme', defaultValue: 'base') as String;
  themeNotifier.value = AppThemeId.values.firstWhere(
    (t) => t.name == name,
    orElse: () => AppThemeId.base,
  );
}

Future<void> setTheme(AppThemeId id) async {
  await Hive.box('prefs').put('theme', id.name);
  themeNotifier.value = id;
}

bool get isPremiumThemeUnlocked =>
    Hive.box('prefs').get('theme_unlocked', defaultValue: false) as bool;

Future<void> setThemeUnlocked() =>
    Hive.box('prefs').put('theme_unlocked', true);
