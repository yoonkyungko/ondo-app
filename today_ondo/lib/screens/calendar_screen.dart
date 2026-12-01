import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../data/app_locale.dart';
import '../data/emotion_data.dart';
import '../data/record_repository.dart';
import '../models/daily_record.dart';
import '../theme/app_theme.dart';
import 'detail_screen.dart';

class CalendarScreen extends StatefulWidget {
  final int refreshTick;
  const CalendarScreen({super.key, this.refreshTick = 0});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final _repository = RecordRepository();
  DateTime _focusedDay = DateTime.now();
  Map<String, DailyRecord> _monthRecords = {};

  @override
  void initState() {
    super.initState();
    localeNotifier.addListener(_onLocaleChanged);
    _loadMonth(_focusedDay);
  }

  void _onLocaleChanged() => setState(() {});

  @override
  void dispose() {
    localeNotifier.removeListener(_onLocaleChanged);
    super.dispose();
  }

  @override
  void didUpdateWidget(CalendarScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.refreshTick != oldWidget.refreshTick) _loadMonth(_focusedDay);
  }

  void _loadMonth(DateTime day) {
    setState(() {
      _monthRecords = _repository.getMonthRecords(day.year, day.month);
    });
  }

  EmotionLevel? get _topEmotion {
    if (_monthRecords.isEmpty) return null;
    final counts = <int, int>{};
    for (final r in _monthRecords.values) {
      counts[r.energyLevel] = (counts[r.energyLevel] ?? 0) + 1;
    }
    final topLevel = counts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
    return EmotionData.levels.firstWhere((e) => e.level == topLevel);
  }

  @override
  Widget build(BuildContext context) {
    final top = _topEmotion;
    final locale = S.isEn ? 'en_US' : 'ko_KR';
    return SafeArea(
      child: Column(
        children: [
          TableCalendar(
            locale: locale,
            firstDay: DateTime(2024, 1, 1),
            lastDay: DateTime(DateTime.now().year + 5, 12, 31),
            focusedDay: _focusedDay,
            headerStyle: HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
              titleTextStyle: AppTheme.emotionLabel,
              leftChevronIcon: Icon(Icons.chevron_left, color: AppTheme.textSecondary),
              rightChevronIcon: Icon(Icons.chevron_right, color: AppTheme.textSecondary),
            ),
            daysOfWeekStyle: DaysOfWeekStyle(
              weekdayStyle: AppTheme.calendarDay,
              weekendStyle: AppTheme.calendarDay,
            ),
            calendarStyle: CalendarStyle(
              defaultTextStyle: AppTheme.calendarDay,
              weekendTextStyle: AppTheme.calendarDay,
              outsideTextStyle: AppTheme.calendarDay.copyWith(color: AppTheme.textSecondary),
              todayDecoration: const BoxDecoration(),
              todayTextStyle: AppTheme.calendarDay,
              selectedDecoration: const BoxDecoration(),
              selectedTextStyle: AppTheme.calendarDay,
            ),
            onDaySelected: (selectedDay, focusedDay) {
              final record = _repository.getByDate(selectedDay);
              if (record == null) {
                final today = DateTime.now();
                final isToday = selectedDay.year == today.year &&
                    selectedDay.month == today.month &&
                    selectedDay.day == today.day;
                final isFuture = selectedDay.isAfter(today);
                final msg = isToday ? S.noToday : isFuture ? S.noFuture : S.noPast;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(msg),
                    duration: const Duration(seconds: 1),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
                setState(() => _focusedDay = focusedDay);
                return;
              }
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DetailScreen(date: selectedDay, record: record),
                ),
              );
              setState(() => _focusedDay = focusedDay);
            },
            onPageChanged: (focusedDay) {
              _focusedDay = focusedDay;
              _loadMonth(focusedDay);
            },
            calendarBuilders: CalendarBuilders(
              todayBuilder: (context, day, focusedDay) {
                return Center(
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppTheme.textPrimary, width: 1.5),
                    ),
                    child: Center(
                      child: Text('${day.day}', style: AppTheme.calendarDay),
                    ),
                  ),
                );
              },
              markerBuilder: (context, day, events) {
                final record = _monthRecords[RecordRepository.dateKey(day)];
                if (record == null) return null;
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
          ),
          Divider(color: AppTheme.divider),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                Text(
                  S.monthRecords(_monthRecords.length),
                  style: AppTheme.caption.copyWith(color: AppTheme.textSecondary),
                ),
                if (top != null) ...[
                  const SizedBox(width: 16),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: top.color),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    S.emotionLabel(top.level),
                    style: AppTheme.caption.copyWith(color: AppTheme.textSecondary),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
