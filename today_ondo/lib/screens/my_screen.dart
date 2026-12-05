import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../data/app_locale.dart';
import '../data/app_lock_service.dart';
import '../data/backup_service.dart';
import '../data/notification_service.dart';
import '../data/emotion_data.dart';
import '../data/plus_service.dart';
import '../data/record_repository.dart';
import '../data/streak_service.dart';
import '../data/theme_service.dart';
import '../models/daily_record.dart';
import '../theme/app_theme.dart';

class MyScreen extends StatefulWidget {
  final VoidCallback onImported;
  const MyScreen({super.key, required this.onImported});

  @override
  State<MyScreen> createState() => _MyScreenState();
}

class _MyScreenState extends State<MyScreen> {
  bool _showStats = false;
  ({int current, int best})? _cachedStreak;
  int _lastStreakBoxLen = -1;

  Box<DailyRecord> get _box => Hive.box<DailyRecord>('records');

  Future<void> _showSettingsSheet(BuildContext ctx) async {
    const themeColors = <AppThemeId, Color>{
      AppThemeId.base:     Color(0xFFF2EFE9),
      AppThemeId.lavender: Color(0xFFEBE6F5),
      AppThemeId.dark:     Color(0xFF242444),
    };

    await showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (_, setSheet) {
          String themeName(AppThemeId id) => switch (id) {
            AppThemeId.base     => S.isEn ? 'Default'  : '기본',
            AppThemeId.lavender => S.isEn ? 'Lavender' : '라벤더',
            AppThemeId.dark     => S.isEn ? 'Dark'     : '다크',
          };

          return Container(
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 48),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(S.settings, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 24),
                  Text(S.language, style: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8))),
                  const SizedBox(height: 10),
                  Row(children: [
                    _SettingChip(
                      label: '한국어',
                      isSelected: !S.isEn,
                      onTap: () async {
                        await setLocale(const Locale('ko'));
                        setSheet(() {});
                      },
                    ),
                    const SizedBox(width: 10),
                    _SettingChip(
                      label: 'English',
                      isSelected: S.isEn,
                      onTap: () async {
                        await setLocale(const Locale('en'));
                        setSheet(() {});
                      },
                    ),
                  ]),
                  const SizedBox(height: 20),
                  Text(S.theme, style: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8))),
                  const SizedBox(height: 10),
                  Row(
                    children: AppThemeId.values.asMap().entries.map((entry) {
                      final id = entry.value;
                      final isFirst = entry.key == 0;
                      final isSelected = themeNotifier.value == id;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(left: isFirst ? 0 : 8),
                          child: GestureDetector(
                            onTap: () {
                              setTheme(id);
                              setSheet(() {});
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: isSelected ? AppTheme.textPrimary : AppTheme.surface,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isSelected ? AppTheme.textPrimary : AppTheme.divider,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Container(
                                    width: 12,
                                    height: 12,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: themeColors[id],
                                      border: Border.all(color: const Color(0xFFCCC8BE), width: 0.5),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    themeName(id),
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: isSelected ? AppTheme.background : AppTheme.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  Text(S.notification,
                      style: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8))),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(S.notifReminder,
                          style: TextStyle(fontSize: 15, color: AppTheme.textPrimary)),
                      Switch.adaptive(
                        value: NotificationService.isEnabled,
                        activeColor: AppTheme.textPrimary,
                        onChanged: (v) async {
                          if (v) {
                            final granted = await NotificationService.requestPermission();
                            if (!granted) { setSheet(() {}); return; }
                            await NotificationService.enable(
                              NotificationService.savedHour,
                              NotificationService.savedMinute,
                            );
                          } else {
                            await NotificationService.disable();
                          }
                          setSheet(() {});
                        },
                      ),
                    ],
                  ),
                  if (NotificationService.isEnabled) ...[
                    const SizedBox(height: 4),
                    GestureDetector(
                      onTap: () async {
                        final tod = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay(
                            hour: NotificationService.savedHour,
                            minute: NotificationService.savedMinute,
                          ),
                        );
                        if (tod == null) return;
                        await NotificationService.updateTime(tod.hour, tod.minute);
                        setSheet(() {});
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(S.notifTime,
                                style: TextStyle(fontSize: 15, color: AppTheme.textPrimary)),
                            Row(
                              children: [
                                Text(
                                  '${NotificationService.savedHour.toString().padLeft(2, '0')}:${NotificationService.savedMinute.toString().padLeft(2, '0')}',
                                  style: const TextStyle(fontSize: 15, color: Color(0xFF94A3B8)),
                                ),
                                const SizedBox(width: 4),
                                const Icon(Icons.chevron_right, size: 16, color: Color(0xFF94A3B8)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  Text(S.appLock, style: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8))),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(S.appLock, style: TextStyle(fontSize: 15, color: AppTheme.textPrimary)),
                      Switch.adaptive(
                        value: AppLockService.isEnabled,
                        activeColor: AppTheme.textPrimary,
                        onChanged: (v) async {
                          if (v) {
                            final ok = await AppLockService.authenticate(S.appLockEnableReason);
                            if (!ok) { setSheet(() {}); return; }
                          }
                          await AppLockService.setEnabled(v);
                          setSheet(() {});
                        },
                      ),
                    ],
                  ),
                  if (AppLockService.isEnabled) ...[
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(S.useBiometric,
                            style: TextStyle(fontSize: 14, color: AppTheme.textSecondary)),
                        Switch.adaptive(
                          value: AppLockService.isBiometricEnabled,
                          activeColor: AppTheme.textPrimary,
                          onChanged: (v) async {
                            await AppLockService.setBiometricEnabled(v);
                            setSheet(() {});
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      AppLockService.isBiometricEnabled
                          ? (S.isEn
                              ? 'Face ID or PIN required to open the app.'
                              : 'Face ID/PIN 인증 후 앱이 열려요.')
                          : (S.isEn
                              ? 'App screen is hidden, but unlocks with a tap.'
                              : '화면만 가려지고 버튼으로 바로 열려요.'),
                      style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8), height: 1.5),
                    ),
                  ],
                  const SizedBox(height: 24),
                  Divider(color: AppTheme.divider),
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(ctx);
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) showLicensePage(
                          context: context,
                          applicationName: '오늘의 온도',
                          applicationVersion: '1.0.0',
                        );
                      });
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(S.license, style: TextStyle(fontSize: 15, color: AppTheme.textPrimary)),
                          const Icon(Icons.chevron_right, color: Color(0xFF94A3B8), size: 18),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  int get _totalCount => _box.length;

  ({int current, int best}) get _streak {
    final len = _box.length;
    if (_cachedStreak != null && len == _lastStreakBoxLen) return _cachedStreak!;
    _lastStreakBoxLen = len;
    _cachedStreak = _computeStreak();
    return _cachedStreak!;
  }

  ({int current, int best}) _computeStreak() {
    if (_box.isEmpty) return (current: 0, best: 0);
    final repo = RecordRepository();
    return (current: repo.currentStreak, best: repo.bestStreak);
  }

  Map<int, int> get _emotionCounts {
    final counts = <int, int>{};
    for (final r in _box.values) {
      counts[r.energyLevel] = (counts[r.energyLevel] ?? 0) + 1;
    }
    return counts;
  }

  @override
  Widget build(BuildContext context) {
    final counts = _emotionCounts;
    final total = _totalCount;

    final streak = _streak;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(S.my, style: AppTheme.displayDate),
              IconButton(
                icon: Icon(Icons.settings_outlined, color: AppTheme.textSecondary, size: 20),
                onPressed: () => _showSettingsSheet(context),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _StatCard(count: total),
          const SizedBox(height: 10),
          _StreakCard(current: streak.current, best: streak.best),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () => setState(() => _showStats = !_showStats),
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(S.emotionStats, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                        Icon(
                          _showStats ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                          color: AppTheme.textSecondary,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),
                if (_showStats) ...[
                  Divider(height: 1, color: AppTheme.divider),
                  if (total > 0)
                    _EmotionStats(counts: counts, total: total)
                  else
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(S.noRecordYet, style: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8))),
                    ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(S.dataManage, style: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8))),
          const SizedBox(height: 10),
          _Tile(
            icon: Icons.upload_outlined,
            title: S.exportData,
            subtitle: S.exportDesc,
            onTap: () async {
              await BackupService.export(context);
            },
          ),
          const SizedBox(height: 10),
          _Tile(
            icon: Icons.download_outlined,
            title: S.importData,
            subtitle: S.importDesc,
            onTap: () async {
              final result = await BackupService.import(context);
              if (!mounted) return;
              if (result.error != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(result.error!), behavior: SnackBarBehavior.floating),
                );
              } else if (result.count > 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(S.importedCount(result.count)), behavior: SnackBarBehavior.floating),
                );
                widget.onImported();
                setState(() {});
              }
            },
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final int count;
  const _StatCard({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(S.totalRecords, style: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8))),
          const SizedBox(height: 8),
          if (count == 0)
            Text(S.noRecord, style: const TextStyle(fontSize: 15, color: Color(0xFF94A3B8)))
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('$count',
                    style: TextStyle(fontSize: 40, fontWeight: FontWeight.w600, color: AppTheme.textPrimary, height: 1.0)),
                const SizedBox(width: 6),
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(S.isEn ? ' days' : '일',
                      style: TextStyle(fontSize: 16, color: AppTheme.textPrimary)),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _StreakCard extends StatelessWidget {
  final int current;
  final int best;
  const _StreakCard({required this.current, required this.best});

  @override
  Widget build(BuildContext context) {
    final isPlus = PlusService.isActive;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: isPlus
          ? Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(S.streakCurrent, style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
                        const SizedBox(height: 2),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('$current',
                                style: TextStyle(fontSize: 36, fontWeight: FontWeight.w600, color: AppTheme.textPrimary, height: 1.0)),
                            const SizedBox(width: 4),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 5),
                              child: Text(S.streakDays, style: TextStyle(fontSize: 15, color: AppTheme.textPrimary)),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(width: 14),
                    Row(
                      children: StreakMilestoneService.milestones.map((m) {
                          final unlocked = best >= m;
                          return Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: Opacity(
                              opacity: unlocked ? 1.0 : 0.25,
                              child: Column(
                                children: [
                                  Text(StreakMilestoneService.emoji(m), style: const TextStyle(fontSize: 18)),
                                  const SizedBox(height: 2),
                                  Text('${m}${S.streakDays}',
                                      style: TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                const SizedBox(width: 24),
                Container(width: 1, height: 48, color: AppTheme.divider),
                const SizedBox(width: 24),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(S.streakBest, style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
                    const SizedBox(height: 2),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('$best',
                            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w600, color: AppTheme.textPrimary, height: 1.0)),
                        const SizedBox(width: 3),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(S.streakDays, style: TextStyle(fontSize: 13, color: AppTheme.textPrimary)),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            )
          : Row(
              children: [
                const Text('🔥', style: TextStyle(fontSize: 28)),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(S.streak, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 2),
                      Text(S.streakLocked, style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
                    ],
                  ),
                ),
                const Icon(Icons.lock_outline, size: 16, color: Color(0xFF94A3B8)),
              ],
            ),
    );
  }
}

class _EmotionStats extends StatelessWidget {
  final Map<int, int> counts;
  final int total;
  const _EmotionStats({required this.counts, required this.total});

  List<int> _roundedPcts() {
    final raw = EmotionData.levels.map((e) => (counts[e.level] ?? 0) / total * 100).toList();
    final floors = raw.map((p) => p.floor()).toList();
    final deficit = 100 - floors.reduce((a, b) => a + b);
    final order = List.generate(floors.length, (i) => i)
      ..sort((a, b) => (raw[b] - floors[b]).compareTo(raw[a] - floors[a]));
    for (var i = 0; i < deficit; i++) floors[order[i]]++;
    return floors;
  }

  @override
  Widget build(BuildContext context) {
    final pcts = _roundedPcts();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(
        children: EmotionData.levels.asMap().entries.map((entry) {
          final e = entry.value;
          final count = counts[e.level] ?? 0;
          final ratio = count / total;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${EmotionData.emoji(e.level)} ${S.emotionLabel(e.level)}',
                      style: TextStyle(fontSize: 13, color: AppTheme.textPrimary),
                    ),
                    Text(
                      '${pcts[entry.key]}%  ($count${S.isEn ? 'd' : '일'})',
                      style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: ratio,
                    minHeight: 6,
                    backgroundColor: AppTheme.divider,
                    valueColor: AlwaysStoppedAnimation<Color>(e.color),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  const _Tile({required this.icon, required this.title, required this.subtitle, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, size: 22, color: AppTheme.textPrimary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Color(0xFF94A3B8), size: 18),
          ],
        ),
      ),
    );
  }
}

class _SettingChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  const _SettingChip({required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.textPrimary : AppTheme.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isSelected ? AppTheme.textPrimary : AppTheme.divider),
        ),
        child: Text(
          label,
          style: TextStyle(fontSize: 13, color: isSelected ? AppTheme.background : AppTheme.textPrimary),
        ),
      ),
    );
  }
}
