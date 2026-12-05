import 'package:hive_flutter/hive_flutter.dart';

class PlusService {
  static Box get _box => Hive.box('prefs');

  static bool get isActive {
    if (_box.get('plus_active', defaultValue: false) != true) return false;
    final renewedAt = _box.get('plus_renewed_at') as String?;
    if (renewedAt == null) return false;
    final renewed = DateTime.tryParse(renewedAt);
    if (renewed == null) return false;
    final isYearly = _box.get('plus_yearly', defaultValue: false) == true;
    return DateTime.now().difference(renewed).inDays <= (isYearly ? 382 : 37);
  }

  static Future<void> setActive({bool yearly = false}) async {
    await _box.put('plus_active', true);
    await _box.put('plus_renewed_at', DateTime.now().toIso8601String());
    await _box.put('plus_yearly', yearly);
  }

  static Future<void> setInactive() => _box.put('plus_active', false);
}
