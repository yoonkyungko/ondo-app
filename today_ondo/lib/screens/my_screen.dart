import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../data/ad_service.dart';
import '../data/app_locale.dart';
import '../data/backup_service.dart';
import '../data/notification_service.dart';
import '../data/emotion_data.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import '../data/iap_service.dart';
import '../data/plus_service.dart';
import '../data/theme_service.dart';
import '../models/daily_record.dart';
import '../theme/app_theme.dart';
import 'export_preview_screen.dart';
import 'insights_screen.dart';

class MyScreen extends StatefulWidget {
  final VoidCallback onImported;
  const MyScreen({super.key, required this.onImported});

  @override
  State<MyScreen> createState() => _MyScreenState();
}

class _MyScreenState extends State<MyScreen> {
  bool _showStats = false;

  @override
  void initState() {
    super.initState();
    IAPService.instance.onRestoreEmpty = () {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(S.isEn ? 'No purchases to restore.' : '복원할 구매 내역이 없어요.'),
        behavior: SnackBarBehavior.floating,
      ));
    };
    IAPService.instance.onPlusPurchased = () {
      if (mounted) setState(() {});
    };
  }

  @override
  void dispose() {
    IAPService.instance.onRestoreEmpty = null;
    IAPService.instance.onPlusPurchased = null;
    super.dispose();
  }

  Box<DailyRecord> get _box => Hive.box<DailyRecord>('records');

  Future<void> _showAdRemoveSheet(BuildContext context) async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(S.isEn ? 'No Ads' : '광고 없는 오늘의 온도',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text(
              S.isEn
                  ? 'One purchase removes all ads forever.\nFocus on recording.'
                  : '한 번 구매로 모든 광고가 사라져요.\n기록에 집중할 수 있는 조용한 화면을 경험해보세요.',
              style: const TextStyle(fontSize: 14, color: Color(0xFF94A3B8), height: 1.6),
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: () async {
                Navigator.pop(context);
                final ok = await IAPService.instance.buy();
                if (!ok && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(S.cantBuy), behavior: SnackBarBehavior.floating),
                  );
                }
              },
              child: Container(
                width: double.infinity,
                height: 52,
                decoration: BoxDecoration(
                  color: AppTheme.textPrimary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(S.buyBtn,
                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                ),
              ),
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () async {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(S.isEn ? 'Checking purchase history...' : '구매 내역을 확인하는 중...'),
                  duration: const Duration(seconds: 3),
                  behavior: SnackBarBehavior.floating,
                ));
                await IAPService.instance.restore();
              },
              child: Center(
                child: Text(S.restoreBtn,
                    style: const TextStyle(fontSize: 14, color: Color(0xFF94A3B8), decoration: TextDecoration.underline)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showThemePurchaseSheet(BuildContext context) async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(S.premiumTheme,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text(
              S.isEn
                  ? 'Unlock Lavender & Sage themes.\nChange the look of your app anytime.'
                  : '라벤더, 세이지 테마를 잠금 해제해요.\n언제든 앱의 색감을 바꿀 수 있어요.',
              style: const TextStyle(fontSize: 14, color: Color(0xFF94A3B8), height: 1.6),
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: () async {
                Navigator.pop(context);
                final ok = await IAPService.instance.buyThemes();
                if (!ok && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(S.cantBuy), behavior: SnackBarBehavior.floating),
                  );
                }
              },
              child: Container(
                width: double.infinity,
                height: 52,
                decoration: BoxDecoration(
                  color: AppTheme.textPrimary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(S.buyBtn,
                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                ),
              ),
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () async {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(S.isEn ? 'Checking purchase history...' : '구매 내역을 확인하는 중...'),
                  duration: const Duration(seconds: 3),
                  behavior: SnackBarBehavior.floating,
                ));
                await IAPService.instance.restore();
              },
              child: Center(
                child: Text(S.restoreBtn,
                    style: const TextStyle(fontSize: 14, color: Color(0xFF94A3B8), decoration: TextDecoration.underline)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showPlusPurchaseSheet(BuildContext context) async {
    String priceLabel = '\$3.99';
    try {
      final res = await InAppPurchase.instance
          .queryProductDetails({IAPService.plusProductId});
      if (res.productDetails.isNotEmpty) {
        priceLabel = res.productDetails.first.price;
      }
    } catch (_) {}
    if (!mounted) return;

    await showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(S.isEn ? 'Ondo Plus' : '오늘의 온도 플러스',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text(
              S.isEn
                  ? '• Monthly record image export\n• AI emotion insights'
                  : '• 월간 기록 이미지 내보내기\n• AI 감정 인사이트',
              style: const TextStyle(fontSize: 14, color: Color(0xFF94A3B8), height: 1.7),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.background,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                S.isEn
                    ? '$priceLabel/month · Renews automatically every month. Cancel anytime in App Store settings.'
                    : '$priceLabel/월 · 매월 자동으로 결제됩니다. 언제든지 App Store 설정에서 취소할 수 있어요.',
                style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8), height: 1.6),
              ),
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: () async {
                Navigator.pop(context);
                final ok = await IAPService.instance.buyPlus();
                if (!ok && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(S.cantBuy), behavior: SnackBarBehavior.floating),
                  );
                }
              },
              child: Container(
                width: double.infinity,
                height: 52,
                decoration: BoxDecoration(
                  color: AppTheme.textPrimary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(S.buyBtn,
                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                ),
              ),
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () async {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(S.isEn ? 'Checking purchase history...' : '구매 내역을 확인하는 중...'),
                  duration: const Duration(seconds: 3),
                  behavior: SnackBarBehavior.floating,
                ));
                await IAPService.instance.restore();
              },
              child: Center(
                child: Text(S.restoreBtn,
                    style: const TextStyle(fontSize: 14, color: Color(0xFF94A3B8), decoration: TextDecoration.underline)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showSettingsSheet(BuildContext ctx) async {
    const themeColors = <AppThemeId, Color>{
      AppThemeId.base:     Color(0xFFF2EFE9),
      AppThemeId.lavender: Color(0xFFEBE6F5),
      AppThemeId.dark:     Color(0xFF242444),
    };

    await showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (_, setSheet) {
          String themeName(AppThemeId id) => switch (id) {
            AppThemeId.base     => S.isEn ? 'Default'  : '기본',
            AppThemeId.lavender => S.isEn ? 'Lavender' : '라벤더',
            AppThemeId.dark     => S.isEn ? 'Dark'     : '다크',
          };

          return Padding(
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
                    final isLocked = id != AppThemeId.base && !isPremiumThemeUnlocked;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(left: isFirst ? 0 : 8),
                        child: GestureDetector(
                          onTap: () {
                            if (isLocked) {
                              Navigator.pop(ctx);
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                if (mounted) _showThemePurchaseSheet(context);
                              });
                              return;
                            }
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
                                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                                  Container(
                                    width: 12,
                                    height: 12,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: themeColors[id],
                                      border: Border.all(color: const Color(0xFFCCC8BE), width: 0.5),
                                    ),
                                  ),
                                  if (isLocked)
                                    const Padding(
                                      padding: EdgeInsets.only(left: 4),
                                      child: Icon(Icons.lock_outline, size: 11, color: Color(0xFF94A3B8)),
                                    ),
                                ]),
                                const SizedBox(height: 4),
                                Text(
                                  themeName(id),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isSelected ? Colors.white : AppTheme.textPrimary,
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
                        context: ctx,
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
                const SizedBox(height: 24),
                Divider(color: AppTheme.divider),
                GestureDetector(
                  onTap: () {
                    Navigator.pop(ctx);
                    showLicensePage(
                      context: ctx,
                      applicationName: '오늘의 온도',
                      applicationVersion: '1.0.0',
                    );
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
          );
        },
      ),
    );
  }

  int get _totalCount => _box.length;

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
          Text(S.premium, style: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8))),
          const SizedBox(height: 10),
          _Tile(
            icon: AdService.isAdFree ? Icons.check_circle_outline : Icons.block_outlined,
            title: S.removeAds,
            subtitle: AdService.isAdFree ? S.adFreeActive : S.removeAdsDesc,
            onTap: AdService.isAdFree ? null : () => _showAdRemoveSheet(context),
          ),
          const SizedBox(height: 10),
          _Tile(
            icon: isPremiumThemeUnlocked ? Icons.palette : Icons.palette_outlined,
            title: S.premiumTheme,
            subtitle: isPremiumThemeUnlocked ? S.premiumThemeActive : S.premiumThemeDesc,
            onTap: isPremiumThemeUnlocked ? null : () => _showThemePurchaseSheet(context),
          ),
          const SizedBox(height: 10),
          _Tile(
            icon: PlusService.isActive ? Icons.image_outlined : Icons.image_outlined,
            title: S.exportImage,
            subtitle: PlusService.isActive ? S.exportImageActive : S.exportImageDesc,
            onTap: PlusService.isActive
                ? () {
                    final now = DateTime.now();
                    Navigator.push(context, MaterialPageRoute(
                      builder: (_) => ExportPreviewScreen(year: now.year, month: now.month),
                    ));
                  }
                : () => _showPlusPurchaseSheet(context),
          ),
          const SizedBox(height: 10),
          _Tile(
            icon: PlusService.isActive ? Icons.auto_awesome : Icons.auto_awesome_outlined,
            title: S.aiInsights,
            subtitle: PlusService.isActive ? S.aiInsightsActive : S.aiInsightsDesc,
            onTap: PlusService.isActive
                ? () {
                    final now = DateTime.now();
                    Navigator.push(context, MaterialPageRoute(
                      builder: (_) => InsightsScreen(year: now.year, month: now.month),
                    ));
                  }
                : () => _showPlusPurchaseSheet(context),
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
          style: TextStyle(fontSize: 13, color: isSelected ? Colors.white : AppTheme.textPrimary),
        ),
      ),
    );
  }
}
