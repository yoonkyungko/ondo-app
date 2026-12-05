import 'package:hive_flutter/hive_flutter.dart';

class StreakMilestoneService {
  static const milestones = [30, 100, 365];
  static Box get _box => Hive.box('prefs');

  static List<int> get achieved {
    final raw = _box.get('streak_milestones') as List?;
    return raw?.cast<int>() ?? [];
  }

  static String emoji(int days) {
    if (days >= 365) return '🌟';
    if (days >= 100) return '💎';
    if (days >= 30) return '✨';
    return '🔥';
  }

  /// 새로 달성한 마일스톤 중 가장 높은 것 반환. 없으면 null.
  static Future<int?> checkNew(int currentStreak) async {
    final done = Set<int>.from(achieved);
    final newOnes = milestones.where((m) => currentStreak >= m && !done.contains(m)).toList();
    if (newOnes.isEmpty) return null;
    final highest = newOnes.reduce((a, b) => a > b ? a : b);
    await _box.put('streak_milestones', [...done, ...newOnes]);
    return highest;
  }
}
