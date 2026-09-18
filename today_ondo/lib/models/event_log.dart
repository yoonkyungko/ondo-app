import 'package:hive/hive.dart';

part 'event_log.g.dart';

@HiveType(typeId: 1)
class EventLog extends HiveObject {
  @HiveField(0)
  final String eventName;

  @HiveField(1)
  final DateTime timestamp;

  @HiveField(2)
  final String? osVersion;

  EventLog({
    required this.eventName,
    required this.timestamp,
    this.osVersion,
  });
}
