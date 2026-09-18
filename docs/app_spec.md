# 앱 구현 명세서

**프로젝트**: 오늘의 온도  
**작성일**: 2026-09-17  
**작성자**: 앱개발자  
**기반 문서**: pm_requirements.md, ux_design.md  
**런칭**: 2026-09-30 (D-13)

---

## 1. 프로젝트 구조

```
lib/
├── main.dart                    # 앱 진입점, Hive 초기화, 온보딩 분기
├── app.dart                     # MaterialApp, 라우터, 테마 정의
│
├── models/
│   ├── daily_record.dart        # DailyRecord 모델 + Hive 어댑터 (typeId: 0)
│   └── event_log.dart           # EventLog 모델 + Hive 어댑터 (typeId: 1)
│
├── data/
│   ├── record_repository.dart   # Hive CRUD 래퍼 (DailyRecord)
│   ├── event_repository.dart    # 이벤트 로그 저장
│   └── emotion_data.dart        # 감정 레이블·색상 정적 데이터
│
├── screens/
│   ├── home_screen.dart         # S-01: 오늘 기록
│   ├── calendar_screen.dart     # S-02: 월별 히트맵
│   ├── detail_screen.dart       # S-03: 일 상세 (읽기 전용)
│   └── onboarding_screen.dart   # 온보딩 2장 PageView
│
├── widgets/
│   ├── emotion_level_button.dart # 에너지 레벨 선택 버튼 (1단계)
│   ├── emotion_chip.dart         # 세부 감정 칩 (2단계)
│   └── save_button.dart          # 저장/수정 버튼 (상태별 텍스트+색상)
│
└── theme/
    └── app_theme.dart            # 컬러 팔레트, 텍스트 스타일 상수
```

**폴더 판단**: screens/widgets/data 3단 분리로 충분. D-13에서 Provider/Riverpod 상태관리 레이어 추가는 오버헤드. StatefulWidget + Repository 직접 호출로 간다.

> **라이선스 고지**: 별도 화면 불필요. Flutter 내장 `LicensePage` + `LicenseRegistry` 사용 (아래 §7 참고).

---

## 2. 패키지 의존성 (pubspec.yaml)

```yaml
dependencies:
  flutter:
    sdk: flutter

  # 로컬 DB
  hive: ^2.2.3
  hive_flutter: ^1.1.0

  # 캘린더 히트맵
  table_calendar: ^3.1.2

  # 햅틱 피드백은 Flutter SDK 내장 (HapticFeedback) — 별도 패키지 불필요

dev_dependencies:
  flutter_test:
    sdk: flutter
  hive_generator: ^2.0.1
  build_runner: ^2.4.9
  flutter_lints: ^3.0.0

flutter:
  fonts:
    - family: NotoSansKR
      fonts:
        - asset: assets/fonts/NotoSansKR-Regular.ttf    # w400
        - asset: assets/fonts/NotoSansKR-Medium.ttf     # w500
          weight: 500
        - asset: assets/fonts/NotoSansKR-SemiBold.ttf   # w600
          weight: 600
```

**제외 판단**:
- `google_fonts`: 로컬 번들링으로 대체. 오프라인 완전 동작 + 폰트 캐시 3~5MB 제거 + 첫 실행 지연 0ms.
- `provider` / `riverpod`: 3화면 앱에 상태관리 프레임워크는 과잉. StatefulWidget으로 충분, 추후 규모 커지면 도입.
- `intl`: 날짜 포맷은 `DateTime` + 수동 문자열 조합으로 처리. 패키지 추가 불필요.
- `path_provider`: hive_flutter가 내부적으로 처리.

---

## 3. 데이터 모델

### 3-1. DailyRecord

```dart
// lib/models/daily_record.dart
import 'package:hive/hive.dart';

part 'daily_record.g.dart';

@HiveType(typeId: 0)
class DailyRecord extends HiveObject {
  // 키: 'yyyy-MM-dd' 형식 문자열 (Hive box key로 사용)

  @HiveField(0)
  final int energyLevel; // 1~5 (1=힘들어, 5=좋아)

  @HiveField(1)
  final List<String> detailEmotions; // 2단계 세부 감정 어휘 목록 (빈 리스트 가능)

  @HiveField(2)
  final String? note; // 텍스트 일기 (nullable)

  @HiveField(3)
  final DateTime createdAt;

  @HiveField(4)
  final DateTime updatedAt;

  DailyRecord({
    required this.energyLevel,
    required this.detailEmotions,
    this.note,
    required this.createdAt,
    required this.updatedAt,
  });

  DailyRecord copyWith({
    int? energyLevel,
    List<String>? detailEmotions,
    String? note,
    DateTime? updatedAt,
  }) {
    return DailyRecord(
      energyLevel: energyLevel ?? this.energyLevel,
      detailEmotions: detailEmotions ?? this.detailEmotions,
      note: note ?? this.note,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
```

### 3-2. EventLog

```dart
// lib/models/event_log.dart
import 'package:hive/hive.dart';

part 'event_log.g.dart';

@HiveType(typeId: 1)
class EventLog extends HiveObject {
  @HiveField(0)
  final String eventName; // 'app_first_open' | 'first_record_saved' | 'record_saved'

  @HiveField(1)
  final DateTime timestamp;

  @HiveField(2)
  final Map<String, String> properties; // 확장용 메타데이터 (현재는 비워도 됨)

  EventLog({
    required this.eventName,
    required this.timestamp,
    Map<String, String>? properties,
  }) : properties = properties ?? {};
}
```

**모델 판단**: photo 필드는 넣지 않음. v1.1에서 스키마 마이그레이션으로 추가. `detailEmotions`를 `List<String>`으로 저장해 어휘 변경에 유연하게 대응.

---

## 4. 로컬 DB 선택 근거 + 스키마

### Hive 선택 이유

| 항목 | Hive | sqflite |
|------|------|---------|
| 데이터 구조 | 키-값 (날짜 문자열 → 레코드) | 관계형 테이블 |
| 적합성 | 날짜당 1레코드, 조인 없음 → 키-값이 자연스러움 | 오버스펙 |
| 코드량 | 모델 직렬화 자동생성, CRUD 3줄 | SQL 쿼리 작성 필요 |
| 365건 성능 | 전체 로드 < 10ms (인메모리 캐시) | 충분하지만 불필요한 복잡도 |

**결론**: 관계형 구조가 필요해질 때 (통계 쿼리, 태그 조인 등) sqflite 마이그레이션 고려. 현재는 Hive.

### Hive 박스 구조

```
Box 이름         키                    값
─────────────────────────────────────────────────────
'records'       'yyyy-MM-dd'          DailyRecord 객체
'events'        자동 증가 인덱스       EventLog 객체
'prefs'         'onboarding_done'     bool
                'first_record_saved'  bool
```

### RecordRepository

```dart
// lib/data/record_repository.dart
import 'package:hive_flutter/hive_flutter.dart';
import '../models/daily_record.dart';

class RecordRepository {
  static const _boxName = 'records';

  Box<DailyRecord> get _box => Hive.box<DailyRecord>(_boxName);

  static String dateKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  DailyRecord? getByDate(DateTime date) => _box.get(dateKey(date));

  Future<void> save(DateTime date, DailyRecord record) =>
      _box.put(dateKey(date), record);

  // 월 전체 조회 (캘린더용)
  Map<String, DailyRecord> getMonthRecords(int year, int month) {
    final prefix = '$year-${month.toString().padLeft(2, '0')}-';
    return Map.fromEntries(
      _box.keys
          .where((k) => k.toString().startsWith(prefix))
          .map((k) => MapEntry(k.toString(), _box.get(k)!)),
    );
  }
}
```

---

## 5. 화면별 위젯 구조

### S-01. 홈 화면

```
Scaffold
└── Column
    ├── _DateHeader                          # 날짜 텍스트 (오늘)
    ├── Divider
    ├── Text('오늘 기분이 어때?')               # caption 12sp
    ├── Row                                  # 에너지 레벨 버튼 5개
    │   └── EmotionLevelButton × 5           # 각 버튼: 컬러 + 레이블
    ├── AnimatedSize                         # 세부 감정 칩 슬라이드 인
    │   └── Wrap                             # EmotionChip × 4 (선택된 레벨의 어휘)
    ├── Divider
    ├── Expanded
    │   └── TextField                        # 일기 텍스트 입력
    └── SaveButton                           # 저장/수정 버튼
```

### S-02. 캘린더 화면

```
Scaffold
└── Column
    ├── TableCalendar                        # table_calendar 패키지
    │   └── calendarBuilders.markerBuilder   # 감정 색상 닷(dot) 커스텀 렌더
    └── _MonthSummary                        # 기록 카운트 + 최다 감정
```

### S-03. 일 상세 화면

```
Scaffold
├── AppBar                                   # 뒤로가기 + 날짜
└── SingleChildScrollView
    └── Column
        ├── _EmotionCard                     # 감정 레벨 카드 (배경 컬러 opacity 0.15)
        │   ├── Text(level label)
        │   └── Wrap(detail emotion chips)   # 읽기 전용
        └── Text(note)                       # bodyText 16sp, 줄간격 1.6
```

### 온보딩

```
Scaffold
└── PageView
    ├── _OnboardingPage1                     # 가치 제안 + 로컬 저장 안내
    └── _OnboardingPage2                     # 데이터 소멸 고지
```

---

## 6. 감정 히트맵 캘린더 구현

### 패키지: `table_calendar ^3.1.2`

커스텀 구현하지 않는 이유: table_calendar는 `calendarBuilders`로 날짜 셀 렌더링을 완전히 교체할 수 있어서, 닷 표시 로직만 추가하면 끝이다. 캘린더 그리드를 직접 그리면 D-13 일정에서 요일 오프셋, 리프 이어 등 엣지케이스를 직접 핸들해야 한다.

### 구현 방식

```dart
// calendar_screen.dart 핵심 부분

TableCalendar(
  firstDay: DateTime(2024, 1, 1),
  lastDay: DateTime(2027, 12, 31),
  focusedDay: _focusedDay,
  onDaySelected: (selectedDay, focusedDay) {
    final record = _repository.getByDate(selectedDay);
    if (record == null) return; // 기록 없는 날: 조용히 무시
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailScreen(date: selectedDay, record: record),
      ),
    );
    setState(() => _focusedDay = focusedDay);
  },
  onPageChanged: (focusedDay) {
    setState(() {
      _focusedDay = focusedDay;
      _monthRecords = _repository.getMonthRecords(
        focusedDay.year, focusedDay.month,
      );
    });
  },
  calendarBuilders: CalendarBuilders(
    markerBuilder: (context, day, events) {
      final key = RecordRepository.dateKey(day);
      final record = _monthRecords[key];
      if (record == null) return const SizedBox.shrink();
      return Positioned(
        bottom: 4,
        child: Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: EmotionData.levelColor(record.energyLevel),
          ),
        ),
      );
    },
  ),
  // 스타일: table_calendar CalendarStyle로 오늘 날짜 원형 테두리
  calendarStyle: CalendarStyle(
    todayDecoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: AppTheme.textPrimary, width: 1.5),
      color: Colors.transparent,
    ),
    todayTextStyle: const TextStyle(color: AppTheme.textPrimary),
    selectedDecoration: const BoxDecoration(), // 선택 없음
  ),
)
```

### 감정 색상 매핑

```dart
// lib/data/emotion_data.dart
import 'package:flutter/material.dart';

class EmotionData {
  static const levels = [
    EmotionLevel(level: 5, label: '좋아',     color: Color(0xFFFF8A65)),
    EmotionLevel(level: 4, label: '괜찮아',   color: Color(0xFF81C784)),
    EmotionLevel(level: 3, label: '그냥 그래', color: Color(0xFFC8BFB0)),
    EmotionLevel(level: 2, label: '별로야',   color: Color(0xFF7986CB)),
    EmotionLevel(level: 1, label: '힘들어',   color: Color(0xFFBA68C8)),
  ];

  static const detailEmotions = {
    5: ['기뻐', '뿌듯해', '설레', '사랑스러워'],
    4: ['평온해', '만족해', '감사해', '여유로워'],
    3: ['그냥 그래', '멍해', '지루해', '흐릿해'],
    2: ['피곤해', '답답해', '불안해', '외로워'],
    1: ['무기력해', '슬퍼', '화나', '공허해'],
  };

  static Color levelColor(int level) =>
      levels.firstWhere((e) => e.level == level).color;

  static String levelLabel(int level) =>
      levels.firstWhere((e) => e.level == level).label;
}

class EmotionLevel {
  final int level;
  final String label;
  final Color color;
  const EmotionLevel({required this.level, required this.label, required this.color});
}
```

---

## 7. 라이선스 고지

Flutter 내장 `LicensePage` 사용 — 별도 화면 구현 불필요.

```dart
// main.dart — Hive 초기화 후, runApp 전에 등록
import 'package:flutter/foundation.dart';

LicenseRegistry.addLicense(() async* {
  yield LicenseEntryWithLineBreaks(
    ['Noto Sans KR'],
    'Copyright 2022 The Noto Project Authors\n'
    'Licensed under the SIL Open Font License, Version 1.1\n'
    'https://scripts.sil.org/OFL',
  );
});
```

```dart
// 홈 화면 또는 캘린더 화면 AppBar action으로 진입점 추가
IconButton(
  icon: const Icon(Icons.info_outline),
  onPressed: () => showLicensePage(
    context: context,
    applicationName: '앱이름',
    applicationVersion: '1.0.0',
  ),
)
```

Flutter가 사용 중인 모든 패키지 라이선스를 자동 수집해서 표시하고, Noto Sans KR은 위에서 수동 추가한 항목이 합산됩니다.

---

## 8. 이벤트 트래킹 구현 (구 §7)

### 저장 방식

Hive `'events'` 박스에 `EventLog` 객체를 추가(add). 서버 전송 없음. 향후 CSV export 시 이 박스를 읽으면 된다.

```dart
// lib/data/event_repository.dart
import 'package:hive_flutter/hive_flutter.dart';
import '../models/event_log.dart';

class EventRepository {
  static const _boxName = 'events';
  static const _prefsBoxName = 'prefs';

  Box<EventLog> get _box => Hive.box<EventLog>(_boxName);
  Box get _prefs => Hive.box(_prefsBoxName);

  Future<void> _log(String eventName, [Map<String, String>? props]) async {
    await _box.add(EventLog(
      eventName: eventName,
      timestamp: DateTime.now(),
      properties: props,
    ));
  }

  // 최초 실행 시 1회 (main.dart 또는 OnboardingScreen 완료 시점에서 호출)
  Future<void> logFirstOpen() async {
    if (_prefs.get('first_open_logged') == true) return;
    await _log('app_first_open', {'os_version': Platform.operatingSystemVersion});
    await _prefs.put('first_open_logged', true);
  }

  // 첫 기록 저장 시 1회
  Future<void> logFirstRecordSaved() async {
    if (_prefs.get('first_record_saved') == true) return;
    await _log('first_record_saved');
    await _prefs.put('first_record_saved', true);
  }

  // 기록 저장할 때마다
  Future<void> logRecordSaved() async {
    await _log('record_saved');
  }

  // 디버깅용: 전체 이벤트 조회
  List<EventLog> allEvents() => _box.values.toList();
}
```

### 호출 위치

```dart
// HomeScreen의 저장 버튼 핸들러에서:
Future<void> _onSave() async {
  // 1. 레코드 저장
  await _recordRepo.save(today, record);

  // 2. 이벤트 로깅
  await _eventRepo.logRecordSaved();
  await _eventRepo.logFirstRecordSaved(); // 내부에서 중복 체크

  // 3. UI 피드백
  HapticFeedback.lightImpact();
  setState(() => _isSaved = true);
  await Future.delayed(const Duration(seconds: 1));
  setState(() => _isSaved = false);
}
```

---

## 8. 핵심 화면 코드 — 홈 화면 전체

```dart
// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/emotion_data.dart';
import '../data/event_repository.dart';
import '../data/record_repository.dart';
import '../models/daily_record.dart';
import '../theme/app_theme.dart';
import '../widgets/emotion_chip.dart';
import '../widgets/emotion_level_button.dart';
import '../widgets/save_button.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _recordRepo = RecordRepository();
  final _eventRepo = EventRepository();
  final _textController = TextEditingController();

  final _today = DateTime.now();
  int? _selectedLevel;
  final Set<String> _selectedDetails = {};
  bool _isSaved = false;
  bool _hasExistingRecord = false;

  @override
  void initState() {
    super.initState();
    _loadTodayRecord();
  }

  void _loadTodayRecord() {
    final record = _recordRepo.getByDate(_today);
    if (record != null) {
      setState(() {
        _selectedLevel = record.energyLevel;
        _selectedDetails.addAll(record.detailEmotions);
        _textController.text = record.note ?? '';
        _hasExistingRecord = true;
      });
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    const weekdays = ['월', '화', '수', '목', '금', '토', '일'];
    final weekday = weekdays[date.weekday - 1];
    return '${date.month}월 ${date.day}일 ${weekday}요일';
  }

  void _onLevelSelected(int level) {
    setState(() {
      if (_selectedLevel == level) {
        // 같은 버튼 재탭 → 선택 해제
        _selectedLevel = null;
        _selectedDetails.clear();
      } else {
        _selectedLevel = level;
        _selectedDetails.clear(); // 레벨 변경 시 세부 감정 초기화
      }
    });
  }

  void _onDetailToggled(String emotion) {
    setState(() {
      if (_selectedDetails.contains(emotion)) {
        _selectedDetails.remove(emotion);
      } else {
        _selectedDetails.add(emotion);
      }
    });
  }

  Future<void> _onSave() async {
    if (_selectedLevel == null) return;

    final record = DailyRecord(
      energyLevel: _selectedLevel!,
      detailEmotions: _selectedDetails.toList(),
      note: _textController.text.trim().isEmpty ? null : _textController.text.trim(),
      createdAt: _hasExistingRecord
          ? (_recordRepo.getByDate(_today)?.createdAt ?? DateTime.now())
          : DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await _recordRepo.save(_today, record);
    await _eventRepo.logRecordSaved();
    await _eventRepo.logFirstRecordSaved();

    HapticFeedback.lightImpact();

    setState(() {
      _isSaved = true;
      _hasExistingRecord = true;
    });

    await Future.delayed(const Duration(seconds: 1));
    if (mounted) setState(() => _isSaved = false);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: AppTheme.background,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),
                Text(
                  _formatDate(_today),
                  style: AppTheme.displayDate,
                ),
                const SizedBox(height: 16),
                const Divider(color: AppTheme.divider),
                const SizedBox(height: 20),
                Text(
                  '오늘 기분이 어때?',
                  style: AppTheme.caption.copyWith(color: AppTheme.textSecondary),
                ),
                const SizedBox(height: 16),
                // 에너지 레벨 버튼 5개
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: EmotionData.levels.map((level) {
                    final isSelected = _selectedLevel == level.level;
                    final hasSelection = _selectedLevel != null;
                    return EmotionLevelButton(
                      level: level,
                      isSelected: isSelected,
                      isDimmed: hasSelection && !isSelected,
                      onTap: () => _onLevelSelected(level.level),
                    );
                  }).toList(),
                ),
                // 세부 감정 칩 (선택 레벨 있을 때만 표시)
                AnimatedSize(
                  duration: const Duration(milliseconds: 150),
                  curve: Curves.easeOut,
                  child: _selectedLevel == null
                      ? const SizedBox.shrink()
                      : Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: (EmotionData.detailEmotions[_selectedLevel] ?? [])
                                .map((emotion) => EmotionChip(
                                      label: emotion,
                                      isSelected: _selectedDetails.contains(emotion),
                                      color: EmotionData.levelColor(_selectedLevel!),
                                      onTap: () => _onDetailToggled(emotion),
                                    ))
                                .toList(),
                          ),
                        ),
                ),
                const SizedBox(height: 20),
                const Divider(color: AppTheme.divider),
                const SizedBox(height: 12),
                // 텍스트 입력
                Expanded(
                  child: TextField(
                    controller: _textController,
                    maxLines: null,
                    expands: true,
                    textAlignVertical: TextAlignVertical.top,
                    style: AppTheme.bodyText,
                    decoration: InputDecoration(
                      hintText: '오늘 어떤 하루였어? (선택사항)',
                      hintStyle: AppTheme.caption.copyWith(color: AppTheme.textSecondary),
                      border: InputBorder.none,
                      filled: true,
                      fillColor: AppTheme.surface,
                      contentPadding: const EdgeInsets.all(12),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // 저장 버튼
                SaveButton(
                  isEnabled: _selectedLevel != null,
                  isSaved: _isSaved,
                  isExisting: _hasExistingRecord,
                  color: _selectedLevel != null
                      ? EmotionData.levelColor(_selectedLevel!)
                      : AppTheme.divider,
                  onTap: _onSave,
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
```

### AppTheme 상수

```dart
// lib/theme/app_theme.dart
import 'package:flutter/material.dart';

class AppTheme {
  static const _font = 'NotoSansKR';

  // 컬러
  static const background    = Color(0xFFF9F7F4);
  static const surface       = Color(0xFFF2EFE9);
  static const textPrimary   = Color(0xFF1A1A2E);
  static const textSecondary = Color(0xFF94A3B8);
  static const divider       = Color(0xFFE5E1D8);

  // 텍스트 스타일 (Noto Sans KR 로컬 번들)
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
```

### EmotionLevelButton 위젯

```dart
// lib/widgets/emotion_level_button.dart
import 'package:flutter/material.dart';
import '../data/emotion_data.dart';
import '../theme/app_theme.dart';

class EmotionLevelButton extends StatelessWidget {
  final EmotionLevel level;
  final bool isSelected;
  final bool isDimmed;
  final VoidCallback onTap;

  const EmotionLevelButton({
    super.key,
    required this.level,
    required this.isSelected,
    required this.isDimmed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 150),
        opacity: isDimmed ? 0.4 : 1.0,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isSelected ? level.color.withValues(alpha: 0.2) : AppTheme.surface,
            border: Border.all(
              color: isSelected ? level.color : AppTheme.divider,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _emoji(level.level),
                style: const TextStyle(fontSize: 18),
              ),
              Text(
                level.label,
                style: AppTheme.caption.copyWith(
                  fontSize: 10,
                  color: isSelected ? level.color : AppTheme.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 이모지는 디자이너 커스텀 아이콘 제공 전 임시 사용
  // ponytail: OS별 이모지 렌더링 차이 있음, 디자이너 에셋 수령 후 Image.asset으로 교체
  String _emoji(int level) {
    switch (level) {
      case 5: return '😊';
      case 4: return '🙂';
      case 3: return '😐';
      case 2: return '😕';
      case 1: return '😞';
      default: return '😐';
    }
  }
}
```

### EmotionChip 위젯

```dart
// lib/widgets/emotion_chip.dart
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class EmotionChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;

  const EmotionChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: isSelected ? color.withValues(alpha: 0.15) : AppTheme.surface,
          border: Border.all(
            color: isSelected ? color : AppTheme.divider,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: AppTheme.emotionLabel.copyWith(
            fontSize: 13,
            color: isSelected ? color : AppTheme.textSecondary,
          ),
        ),
      ),
    );
  }
}
```

### SaveButton 위젯

```dart
// lib/widgets/save_button.dart
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SaveButton extends StatelessWidget {
  final bool isEnabled;
  final bool isSaved;
  final bool isExisting;
  final Color color;
  final VoidCallback onTap;

  const SaveButton({
    super.key,
    required this.isEnabled,
    required this.isSaved,
    required this.isExisting,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isEnabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        height: 52,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: isEnabled ? color : AppTheme.divider,
        ),
        child: Center(
          child: isSaved
              ? const Icon(Icons.check, color: Colors.white)
              : Text(
                  isExisting ? '수정하기' : '저장하기',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        ),
      ),
    );
  }
}
```

---

## 9. D-13 스프린트 계획

**D-0 = 2026-09-30 (앱스토어 제출일)**  
우선순위: P0 완성 → P1 완성 → 온보딩 → QA. 화면 3개 + 온보딩이라 D-13이면 충분하지만 스토어 심사 2~3일을 반드시 확보해야 한다.

| 날짜 | D-day | 작업 | 완료 기준 |
|------|-------|------|---------|
| 9/17 (수) | D-13 | 프로젝트 셋업 (Flutter create, pubspec, Hive 초기화, AppTheme) | `flutter run` 성공, 빈 화면 표시 |
| 9/18 (목) | D-12 | 모델 + hive_generator 코드생성, RecordRepository, EventRepository | Unit 수준 저장/로드 동작 확인 |
| 9/19 (금) | D-11 | EmotionLevelButton + EmotionChip + EmotionData 정적 데이터 | 감정 버튼 5개 렌더, 탭 반응 |
| 9/20 (토) | D-10 | HomeScreen 전체 (저장 포함, 이벤트 트래킹 포함) | 저장 후 재실행 시 데이터 유지 |
| 9/21 (일) | D-9  | CalendarScreen (table_calendar 연동, 닷 렌더링) | 월 탐색, 닷 색상 표시 |
| 9/22 (월) | D-8  | DetailScreen, 하단 탭바 네비게이션 연결 | 3화면 플로우 완성 |
| 9/23 (화) | D-7  | 온보딩 2장 (PageView), onboarding_done 분기 | 첫 설치 시 온보딩, 이후 홈 직진입 |
| 9/24 (수) | D-6  | 전체 플로우 통합 테스트, 엣지케이스 (기록 없는 날 탭, 당일 수정) | 크래시 없음 |
| 9/25 (목) | D-5  | iOS / Android 빌드 각각 확인, 해상도 대응 | 두 플랫폼 실기기 또는 시뮬레이터 동작 |
| 9/26 (금) | D-4  | QA: 감정 선택 플로우, 저장 피드백, 햅틱, 캘린더 전월 탐색 | QA 체크리스트 항목 전부 통과 |
| 9/27 (토) | D-3  | **앱스토어 Connect + Google Play Console 제출** | 심사 접수 완료 |
| 9/28 (일) | D-2  | 심사 중 — 버그 픽스 대기, 스토어 메타데이터 (스크린샷, 설명) 준비 | — |
| 9/29 (월) | D-1  | 심사 승인 확인, 출시 예약 or 수동 출시 준비 | — |
| 9/30 (화) | D-0  | **출시** | — |

**리스크 완충**: D-6(9/24)에 버퍼 하루 배치. iOS 심사가 평균 24~48시간이지만 D-3 제출로 D-1 승인을 기대. 거절 시 D-2에 재제출해도 D-0 출시 가능.

---

## 기술적 트레이드오프 메모

1. **상태관리 없음**: StatefulWidget + Repository 직접 호출. 화면 3개에서는 충분. v1.1 기능 추가 시 Riverpod 도입 검토.
2. **이모지 사용**: 디자이너 커스텀 아이콘 에셋 수령 전 임시. OS별 이모지 렌더 차이는 알고 있으나 D-13에서 에셋 대기 비용이 더 크다.
3. **월간 기록 전체 로드**: `getMonthRecords`가 box 전체 scan. 365건에서 < 1ms라 문제없음. 수만 건이 쌓이면 인덱싱 필요.
4. **Pretendard 보류**: Noto Sans KR로 출시, v1.1에서 Pretendard 교체. 폰트 감 차이는 있지만 D-13에서 로컬 폰트 번들링 시간을 기능에 쓰는 게 맞다.
