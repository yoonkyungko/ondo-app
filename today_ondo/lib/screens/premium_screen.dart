import 'package:flutter/material.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import '../data/ad_service.dart';
import '../data/emotion_data.dart';
import '../data/app_locale.dart';
import '../data/iap_service.dart';
import '../data/plus_service.dart';
import '../data/theme_service.dart';
import '../theme/app_theme.dart';
import 'chart_screen.dart';
import 'export_preview_screen.dart';

class PremiumScreen extends StatefulWidget {
  const PremiumScreen({super.key});

  @override
  State<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends State<PremiumScreen> {
  String _adPrice = '';
  String _themePrice = '';
  String _plusPrice = '\$1.99';
  String _plusYearlyPrice = '\$12.99';

  @override
  void initState() {
    super.initState();
    localeNotifier.addListener(_onLocaleChanged);
    _loadPrices();
    IAPService.instance.onRestoreEmpty = () {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(S.isEn ? 'No purchases to restore.' : '복원할 구매 내역이 없어요.'),
        behavior: SnackBarBehavior.floating,
      ));
    };
    IAPService.instance.onRestoreSuccess = () {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(S.isEn ? 'Purchases restored!' : '구매 내역이 복원됐어요!'),
        behavior: SnackBarBehavior.floating,
      ));
    };
    IAPService.instance.onPlusPurchased = () {
      if (mounted) setState(() {});
    };
    IAPService.instance.onThemePurchased = () {
      if (mounted) setState(() {});
    };
  }

  Future<void> _loadPrices() async {
    try {
      final res = await InAppPurchase.instance.queryProductDetails({
        IAPService.productId,
        IAPService.themeProductId,
        IAPService.plusProductId,
        IAPService.plusYearlyProductId,
      });
      if (!mounted) return;
      setState(() {
        for (final p in res.productDetails) {
          if (p.id == IAPService.productId) _adPrice = p.price;
          if (p.id == IAPService.themeProductId) _themePrice = p.price;
          if (p.id == IAPService.plusProductId) _plusPrice = p.price;
          if (p.id == IAPService.plusYearlyProductId) _plusYearlyPrice = p.price;
        }
      });
    } catch (_) {}
  }

  void _onLocaleChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    localeNotifier.removeListener(_onLocaleChanged);
    IAPService.instance.onRestoreEmpty = null;
    IAPService.instance.onRestoreSuccess = null;
    IAPService.instance.onPlusPurchased = null;
    IAPService.instance.onThemePurchased = null;
    super.dispose();
  }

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
            if (_adPrice.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppTheme.background, borderRadius: BorderRadius.circular(10)),
                child: Text(
                  S.isEn ? '$_adPrice · One-time purchase.' : '$_adPrice · 1회 구매, 평생 적용.',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8), height: 1.6),
                ),
              ),
            ],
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
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _ThemePreview(
                  name: S.isEn ? 'Lavender' : '라벤더',
                  bg: const Color(0xFFF5F3FF),
                  surface: const Color(0xFFEBE6F5),
                  textColor: const Color(0xFF1A1A2E),
                )),
                const SizedBox(width: 10),
                Expanded(child: _ThemePreview(
                  name: S.isEn ? 'Dark' : '다크',
                  bg: const Color(0xFF1A1A2E),
                  surface: const Color(0xFF242444),
                  textColor: const Color(0xFFFFFFFF),
                )),
              ],
            ),
            if (_themePrice.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppTheme.background, borderRadius: BorderRadius.circular(10)),
                child: Text(
                  S.isEn ? '$_themePrice · One-time purchase.' : '$_themePrice · 1회 구매, 평생 적용.',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8), height: 1.6),
                ),
              ),
            ],
            const SizedBox(height: 20),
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
    bool isYearly = true;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheet) => SafeArea(
          child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(S.isEn ? 'Ondo Plus' : '오늘의 온도 플러스',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),
              Row(children: [
                _FeatureTile(
                  icon: Icons.photo_library_outlined,
                  label: S.isEn ? 'Up to 4 Photos' : '사진 최대 4장',
                  subtitle: S.isEn ? 'per entry' : '기록당',
                ),
                const SizedBox(width: 8),
                _FeatureTile(
                  icon: Icons.emoji_emotions_outlined,
                  label: S.isEn ? 'Detail Emotions ×8' : '세부감정 8가지',
                  subtitle: S.isEn ? 'Thrilled · Secure · Numb…' : '신나 · 편안해 · 복잡해…',
                ),
              ]),
              const SizedBox(height: 8),
              Row(children: [
                _FeatureTile(
                  icon: Icons.bar_chart_rounded,
                  label: S.isEn ? 'Emotion Chart' : '월간 감정 차트',
                  subtitle: S.isEn ? 'monthly flow' : '한달 감정 흐름',
                ),
                const SizedBox(width: 8),
                _FeatureTile(
                  icon: Icons.local_fire_department_outlined,
                  label: S.isEn ? 'Streak' : '감정 스트릭',
                  subtitle: S.isEn ? 'consecutive days' : '연속 기록',
                ),
              ]),
              const SizedBox(height: 8),
              Row(children: [
                _FeatureTile(
                  icon: Icons.ios_share,
                  label: S.isEn ? 'Share as Image' : '이미지로 공유',
                  subtitle: S.isEn ? 'monthly summary' : '월간 기록 이미지',
                ),
                const SizedBox(width: 8),
                Expanded(child: SizedBox()),
              ]),
              const SizedBox(height: 28),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setSheet(() => isYearly = false),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: !isYearly ? AppTheme.textPrimary : AppTheme.background,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: !isYearly ? AppTheme.textPrimary : AppTheme.divider,
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              S.isEn ? 'Monthly' : '월간',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: !isYearly ? AppTheme.background : AppTheme.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$_plusPrice/${S.isEn ? 'mo' : '월'}',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: !isYearly ? AppTheme.background : AppTheme.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setSheet(() => isYearly = true),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              color: isYearly ? AppTheme.textPrimary : AppTheme.background,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isYearly ? AppTheme.textPrimary : AppTheme.divider,
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  S.isEn ? 'Yearly' : '연간',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: isYearly ? AppTheme.background : AppTheme.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '$_plusYearlyPrice/${S.isEn ? 'yr' : '년'}',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: isYearly ? AppTheme.background : AppTheme.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Positioned(
                            top: -10,
                            right: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFF8BB4A8),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                S.isEn ? 'SAVE 46%' : '46% 절약',
                                style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppTheme.background, borderRadius: BorderRadius.circular(10)),
                child: Text(
                  isYearly
                      ? (S.isEn
                          ? '$_plusYearlyPrice/year · Renews annually. Cancel anytime in App Store settings.'
                          : '$_plusYearlyPrice/년 · 매년 자동 결제됩니다. 언제든지 App Store 설정에서 취소할 수 있어요.')
                      : (S.isEn
                          ? '$_plusPrice/month · Renews monthly. Cancel anytime in App Store settings.'
                          : '$_plusPrice/월 · 매월 자동 결제됩니다. 언제든지 App Store 설정에서 취소할 수 있어요.'),
                  style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8), height: 1.6),
                ),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () async {
                  Navigator.pop(context);
                  final ok = isYearly
                      ? await IAPService.instance.buyPlusYearly()
                      : await IAPService.instance.buyPlus();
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
                    child: Text(
                      S.isEn ? 'Subscribe' : '구독하기',
                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                    ),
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
        ),
      ),
    );
  }

  List<Widget> _buildContent() {
    final activeItems = <Widget>[
      if (AdService.isAdFree)
        _PremiumRow(icon: Icons.block_outlined, title: S.removeAds, active: true),
      if (PlusService.isActive) ...[
        _PremiumRow(
          icon: Icons.emoji_emotions_outlined,
          title: S.isEn ? '8 Emotions per Level' : '레벨당 감정 8가지',
          active: true,
        ),
        _PremiumRow(
          icon: Icons.local_fire_department_outlined,
          title: S.isEn ? 'Emotion Streak' : '감정 스트릭',
          active: true,
        ),
        _PremiumRow(
          icon: Icons.show_chart,
          title: S.emotionChart,
          active: true,
          onTap: () {
            final now = DateTime.now();
            Navigator.push(context, MaterialPageRoute(
              builder: (_) => ChartScreen(year: now.year, month: now.month),
            ));
          },
        ),
        _PremiumRow(
          icon: Icons.image_outlined,
          title: S.exportImage,
          active: true,
          onTap: () {
            final now = DateTime.now();
            Navigator.push(context, MaterialPageRoute(
              builder: (_) => ExportPreviewScreen(year: now.year, month: now.month),
            ));
          },
        ),
      ],
    ];

    final purchasableItems = <Widget>[
      if (!AdService.isAdFree)
        _PremiumRow(
          icon: Icons.block_outlined,
          title: S.removeAds,
          subtitle: _adPrice.isNotEmpty ? '${S.removeAdsDesc} · $_adPrice' : S.removeAdsDesc,
          onTap: () => _showAdRemoveSheet(context),
        ),
      if (!PlusService.isActive)
        _PremiumRow(
          icon: Icons.auto_awesome_outlined,
          title: 'Ondo Plus',
          subtitle: S.isEn
              ? '$_plusYearlyPrice/yr or $_plusPrice/mo · Photos, Chart, Export'
              : '$_plusYearlyPrice/년 또는 $_plusPrice/월 · 사진, 감정 차트, 내보내기',
          onTap: () => _showPlusPurchaseSheet(context),
        ),
    ];

    return [
      if (activeItems.isNotEmpty) ...[
        Text(S.isEn ? 'Using Premium' : '사용 중인 프리미엄',
            style: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8))),
        const SizedBox(height: 10),
        _SectionCard(items: activeItems),
        const SizedBox(height: 20),
      ],
      if (purchasableItems.isNotEmpty) ...[
        Text(S.premium, style: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8))),
        const SizedBox(height: 10),
        _SectionCard(items: purchasableItems),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        children: [
          Text(S.premium, style: AppTheme.displayDate),
          const SizedBox(height: 24),
          ..._buildContent(),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final List<Widget> items;
  const _SectionCard({required this.items});

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      children.add(items[i]);
      if (i < items.length - 1) {
        children.add(Divider(height: 1, color: AppTheme.divider, indent: 16));
      }
    }
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(children: children),
    );
  }
}

class _PremiumRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool active;
  final VoidCallback? onTap;
  const _PremiumRow({required this.icon, required this.title, this.subtitle, this.active = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppTheme.textPrimary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(subtitle!, style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
                  ],
                ],
              ),
            ),
            if (active && onTap == null)
              Icon(Icons.check, size: 16, color: AppTheme.textSecondary)
            else
              const Icon(Icons.chevron_right, size: 18, color: Color(0xFF94A3B8)),
          ],
        ),
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? subtitle;
  const _FeatureTile({required this.icon, required this.label, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: AppTheme.background,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, size: 24, color: AppTheme.textPrimary),
            const SizedBox(height: 6),
            Text(label, style: TextStyle(fontSize: 12, color: AppTheme.textPrimary, fontWeight: FontWeight.w500), textAlign: TextAlign.center),
            if (subtitle != null) ...[
              const SizedBox(height: 2),
              Text(subtitle!, style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8)), textAlign: TextAlign.center),
            ],
          ],
        ),
      ),
    );
  }
}

class _ThemePreview extends StatelessWidget {
  final String name;
  final Color bg;
  final Color surface;
  final Color textColor;
  const _ThemePreview({required this.name, required this.bg, required this.surface, required this.textColor});

  @override
  Widget build(BuildContext context) {
    final levels = EmotionData.levels.reversed.toList();
    return Container(
      decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(12)),
      padding: const EdgeInsets.all(10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            S.isEn ? 'How am I feeling?' : '오늘의 감정은?',
            style: TextStyle(fontSize: 7, color: textColor.withValues(alpha: 0.5)),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: levels.asMap().entries.map((entry) {
              final selected = entry.key == 2;
              return Container(
                width: 26, height: 26,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(6),
                  border: selected ? Border.all(color: textColor, width: 1.5) : null,
                ),
                child: Center(child: Text(EmotionData.emoji(entry.value.level), style: const TextStyle(fontSize: 13))),
              );
            }).toList(),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Container(width: 5, height: 5, decoration: const BoxDecoration(color: Color(0xFF8BB4A8), shape: BoxShape.circle)),
                  const SizedBox(width: 4),
                  Text(S.isEn ? 'Peaceful' : '평온해', style: TextStyle(fontSize: 8, color: textColor, fontWeight: FontWeight.w500)),
                ]),
                const SizedBox(height: 2),
                Text(
                  S.isEn ? 'Just another ordinary day...' : '오늘도 무난하게 지나간 것 같아...',
                  style: TextStyle(fontSize: 7, color: textColor.withValues(alpha: 0.45), height: 1.4),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(name, style: TextStyle(fontSize: 9, color: textColor.withValues(alpha: 0.4))),
        ],
      ),
    );
  }
}
