import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../data/app_locale.dart';
import '../data/emotion_data.dart';
import '../data/notification_service.dart';
import '../theme/app_theme.dart';
import 'main_scaffold.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onCta() async {
    if (_page == 0) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      await _requestNotificationThenProceed();
    }
  }

  Future<void> _requestNotificationThenProceed() async {
    final allow = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(S.notifPermTitle,
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
        content: Text(S.notifPermBody,
            style: TextStyle(fontSize: 14, color: AppTheme.textSecondary, height: 1.6)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(S.notifSkip,
                style: const TextStyle(color: Color(0xFF94A3B8))),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(S.notifAllow,
                style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );

    if (allow == true) {
      final granted = await NotificationService.requestPermission();
      if (granted) await NotificationService.enable(21, 0);
    }

    await Hive.box('prefs').put('onboarding_done', true);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const MainScaffold()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (i) => setState(() => _page = i),
                children: const [_Page1(), _Page2()],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [0, 1].map((i) => Container(
                      width: 6,
                      height: 6,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _page == i ? AppTheme.textPrimary : AppTheme.divider,
                      ),
                    )).toList(),
                  ),
                  const SizedBox(height: 20),
                  GestureDetector(
                    onTap: _onCta,
                    child: Container(
                      width: double.infinity,
                      height: 52,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: AppTheme.textPrimary,
                      ),
                      child: Center(
                        child: Text(
                          _page == 0 ? '다음' : '첫 기록 남기기',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Page1 extends StatelessWidget {
  const _Page1();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Spacer(),
          Wrap(
            spacing: 8,
            children: EmotionData.levels.map((e) => Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: e.color.withValues(alpha: 0.7),
              ),
            )).toList(),
          ),
          const SizedBox(height: 40),
          Text(
            '여기서 쓴 감정은,\n여기서만 머뭅니다.',
            style: AppTheme.displayDate.copyWith(height: 1.4),
          ),
          const SizedBox(height: 16),
          Text(
            '서버에 올라가지 않습니다. 광고 알고리즘이 읽지 않습니다.\n내 감정 기록은 오직 내 기기 안에 있습니다.',
            style: AppTheme.bodyText.copyWith(color: AppTheme.textSecondary),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}

class _Page2 extends StatelessWidget {
  const _Page2();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Spacer(),
          Text(
            '기록이 쌓이면,\n나를 보는 눈이 생깁니다.',
            style: AppTheme.displayDate.copyWith(height: 1.4),
          ),
          const SizedBox(height: 16),
          Text(
            '매일 기록한 감정이 캘린더에 색으로 채워집니다.\n한 달을 펼치면 내 감정의 흐름이 한눈에 보여요.',
            style: AppTheme.bodyText.copyWith(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: AppTheme.surface,
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _InfoRow('📱', '기록은 이 기기에 저장돼요. 앱 삭제 시 기록도 함께 사라져요.'),
                SizedBox(height: 12),
                _InfoRow('📤', '마이 탭에서 기록을 내보내고 가져올 수 있어요.'),
                SizedBox(height: 12),
                _InfoRow('✏️', '감정과 텍스트, 당일 수정 가능해요.'),
              ],
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String icon;
  final String text;
  const _InfoRow(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(icon, style: const TextStyle(fontSize: 16)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: AppTheme.caption.copyWith(color: AppTheme.textSecondary),
          ),
        ),
      ],
    );
  }
}
