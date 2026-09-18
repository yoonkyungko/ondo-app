import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'data/event_repository.dart';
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
    Firebase.initializeApp().catchError((_) {}), // config 파일 없으면 무시
  ]);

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
    return MaterialApp(
      title: '오늘의 온도',
      theme: AppTheme.theme,
      home: onboardingDone ? const MainScaffold() : const OnboardingScreen(),
    );
  }
}
