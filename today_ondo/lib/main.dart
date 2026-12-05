import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'data/app_locale.dart';
import 'data/event_repository.dart';
import 'data/iap_service.dart';
import 'data/notification_service.dart';
import 'data/theme_service.dart';
import 'models/daily_record.dart';
import 'models/event_log.dart';
import 'screens/main_scaffold.dart';
import 'screens/onboarding_screen.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  Hive.registerAdapter(DailyRecordAdapter());
  Hive.registerAdapter(EventLogAdapter());

  await Future.wait([
    Hive.openBox<DailyRecord>('records'),
    Hive.openBox<EventLog>('events'),
    Hive.openBox('prefs'),
  ]);

  initLocale();
  initTheme();

  await Future.wait([
    initializeDateFormatting('ko_KR'),
    initializeDateFormatting('en_US'),
  ]);

  try {
    await Firebase.initializeApp();
  } catch (_) {}

  await Future.wait([
    MobileAds.instance.initialize(),
    NotificationService.init(),
  ]);
  IAPService.instance.init();
  IAPService.instance.silentRestore();

  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(
      ['Noto Sans KR'],
      'Copyright 2022 The Noto Project Authors\n'
      'Licensed under the SIL Open Font License, Version 1.1\n'
      'https://scripts.sil.org/OFL',
    );
  });

  await EventRepository().logFirstOpen();

  runApp(const OndoApp());
}

class OndoApp extends StatelessWidget {
  const OndoApp({super.key});

  @override
  Widget build(BuildContext context) {
    final onboardingDone = Hive.box('prefs').get('onboarding_done') == true;
    return ValueListenableBuilder<AppThemeId>(
      valueListenable: themeNotifier,
      builder: (context, themeId, _) => ValueListenableBuilder<Locale>(
        valueListenable: localeNotifier,
        builder: (context, locale, _) => MaterialApp(
          title: '오늘의 온도',
          debugShowCheckedModeBanner: false,
          locale: locale,
          theme: AppTheme.themeDataFor(themeId),
          themeMode: themeId == AppThemeId.dark ? ThemeMode.dark : ThemeMode.light,
          home: onboardingDone ? MainScaffold() : const OnboardingScreen(),
        ),
      ),
    );
  }
}
