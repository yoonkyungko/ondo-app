import 'package:hive_flutter/hive_flutter.dart';

class PlusService {
  static Box get _box => Hive.box('prefs');

  // 갱신일로부터 35일 이내면 활성 (월구독 + 5일 여유)
  static bool get isActive {
    if (!(_box.get('plus_active', defaultValue: false) as bool)) return false;
    final raw = _box.get('plus_renewed_at') as String?;
    if (raw == null) return false;
    return DateTime.now().difference(DateTime.parse(raw)).inDays < 35;
  }

  static Future<void> setActive() async {
    await _box.put('plus_active', true);
    await _box.put('plus_renewed_at', DateTime.now().toIso8601String());
  }

  static Future<void> setInactive() => _box.put('plus_active', false);
}
