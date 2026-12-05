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

  int get currentStreak {
    final keys = _box.keys.cast<String>().toList()..sort();
    if (keys.isEmpty) return 0;
    final today = DateTime.now();
    final todayKey = dateKey(today);
    final yesterdayKey = dateKey(today.subtract(const Duration(days: 1)));
    DateTime? checkDate = keys.contains(todayKey)
        ? today
        : keys.contains(yesterdayKey)
            ? today.subtract(const Duration(days: 1))
            : null;
    if (checkDate == null) return 0;
    var count = 0;
    while (true) {
      if (!keys.contains(dateKey(checkDate!))) break;
      count++;
      checkDate = checkDate.subtract(const Duration(days: 1));
    }
    return count;
  }

  int get bestStreak {
    final keys = _box.keys.cast<String>().toList()..sort();
    if (keys.isEmpty) return 0;
    var best = 1, run = 1;
    for (var i = 1; i < keys.length; i++) {
      final diff = DateTime.parse(keys[i]).difference(DateTime.parse(keys[i - 1])).inDays;
      if (diff == 1) { run++; if (run > best) best = run; }
      else run = 1;
    }
    return best;
  }

  Map<String, DailyRecord> getMonthRecords(int year, int month) {
    final prefix = '$year-${month.toString().padLeft(2, '0')}-';
    return Map.fromEntries(
      _box.keys
          .where((k) => k.toString().startsWith(prefix))
          .map((k) => MapEntry(k.toString(), _box.get(k)!)),
    );
  }
}
