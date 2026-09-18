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

  Map<String, DailyRecord> getMonthRecords(int year, int month) {
    final prefix = '$year-${month.toString().padLeft(2, '0')}-';
    return Map.fromEntries(
      _box.keys
          .where((k) => k.toString().startsWith(prefix))
          .map((k) => MapEntry(k.toString(), _box.get(k)!)),
    );
  }
}
