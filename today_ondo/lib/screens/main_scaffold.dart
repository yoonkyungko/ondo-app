import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../data/ad_service.dart';
import '../data/app_locale.dart';
import '../data/iap_service.dart';
import '../theme/app_theme.dart';
import 'calendar_screen.dart';
import 'home_screen.dart';
import 'my_screen.dart';

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _tabIndex = 0;
  int _calendarTick = 0;
  int _homeTick = 0;
  BannerAd? _bannerAd;
  bool _isBannerLoaded = false;

  @override
  void initState() {
    super.initState();
    if (!AdService.isAdFree) {
      _loadBanner();
      AdService.loadInterstitial();
    }
    IAPService.instance.onPurchased = _onAdRemoved;
    IAPService.instance.onThemePurchased = _onThemePurchased;
  }

  void _loadBanner() {
    final ad = AdService.createBanner(
      onLoaded: () { if (mounted) setState(() => _isBannerLoaded = true); },
      onFailed: () {},
    );
    ad.load();
    _bannerAd = ad;
  }

  void _onAdRemoved() {
    _bannerAd?.dispose();
    AdService.disposeInterstitial();
    if (mounted) setState(() { _bannerAd = null; _isBannerLoaded = false; });
  }

  void _onThemePurchased() {
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(
        localeNotifier.value.languageCode == 'en'
            ? 'Themes unlocked! Choose one in Settings.'
            : '테마가 잠금 해제됐어요! 설정에서 선택해보세요.',
      ),
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 3),
    ));
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    AdService.disposeInterstitial();
    IAPService.instance.onPurchased = null;
    IAPService.instance.onThemePurchased = null;
    super.dispose();
  }

  void _onImported() => setState(() { _calendarTick++; _homeTick++; });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: IndexedStack(
        index: _tabIndex,
        children: [
          HomeScreen(refreshTick: _homeTick),
          CalendarScreen(refreshTick: _calendarTick),
          MyScreen(onImported: _onImported),
        ],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_isBannerLoaded && _bannerAd != null && !AdService.isAdFree)
            SizedBox(
              height: _bannerAd!.size.height.toDouble(),
              width: double.infinity,
              child: AdWidget(ad: _bannerAd!),
            ),
          BottomNavigationBar(
            currentIndex: _tabIndex,
            onTap: (i) => setState(() {
              if (i == 1 && _tabIndex != 1) _calendarTick++;
              _tabIndex = i;
            }),
            backgroundColor: AppTheme.background,
            selectedItemColor: AppTheme.textPrimary,
            unselectedItemColor: AppTheme.textSecondary,
            elevation: 0,
            items: [
              BottomNavigationBarItem(
                icon: const Icon(Icons.today_outlined),
                label: S.today,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.calendar_month_outlined),
                label: S.calendar,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.person_outline),
                label: S.my,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
