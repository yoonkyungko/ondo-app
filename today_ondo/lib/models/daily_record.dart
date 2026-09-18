import 'package:hive/hive.dart';

part 'daily_record.g.dart';

@HiveType(typeId: 0)
class DailyRecord extends HiveObject {
  @HiveField(0)
  final int energyLevel;

  @HiveField(1)
  final List<String> detailEmotions;

  @HiveField(2)
  final String? note;

  @HiveField(3)
  final DateTime createdAt;

  DailyRecord({
    required this.energyLevel,
    required this.detailEmotions,
    this.note,
    required this.createdAt,
  });
}
