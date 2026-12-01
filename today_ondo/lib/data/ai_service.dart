import 'dart:convert';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:http/http.dart' as http;
import 'app_locale.dart';
import 'plus_service.dart';

export 'plus_service.dart' show PlusService;

class InsightData {
  final String weekly;
  final String monthly;
  final String encouragement;
  const InsightData({required this.weekly, required this.monthly, required this.encouragement});
}

class AiService {
  // ponytail: API 키 클라이언트 노출 — 추후 서버 프록시로 교체 필요
  static const _apiKey = String.fromEnvironment('ANTHROPIC_KEY', defaultValue: '');
  static const _apiUrl = 'https://api.anthropic.com/v1/messages';

  static bool get isActive => PlusService.isActive;

  static const sundayQuotesKo = [
    '오늘의 작은 감사가 내일의 큰 행복이 돼요.',
    '완벽하지 않아도 괜찮아요. 오늘도 잘 버텼잖아요.',
    '나를 돌보는 것도 중요한 일이에요.',
    '힘든 날이 있었기에 좋은 날이 더 빛나요.',
    '지금 이 순간, 충분히 잘하고 있어요.',
    '감정을 기록한다는 건 나를 사랑한다는 거예요.',
    '작은 행복을 발견하는 눈이 삶을 풍요롭게 해요.',
  ];

  static const sundayQuotesEn = [
    'Small gratitude today grows into big happiness tomorrow.',
    "It's okay not to be perfect. You made it through today.",
    'Taking care of yourself is important work.',
    'Hard days make the good ones shine brighter.',
    'Right now, you are doing just fine.',
    'Recording your emotions is an act of self-love.',
    'The eye that finds small joys makes life rich.',
  ];

  static String? get sundayQuote {
    if (DateTime.now().weekday != DateTime.sunday) return null;
    final quotes = S.isEn ? sundayQuotesEn : sundayQuotesKo;
    final idx = DateTime.now().day % quotes.length;
    return quotes[idx];
  }

  /// weeklyData: 주차별 감정 분포 [{level: count}, ...]
  static Future<InsightData?> generateInsights({
    required Map<int, int> emotionCounts,
    required int totalDays,
    required List<String> memoSamples,
    required List<Map<int, int>> weeklyData,
  }) async {
    if (_apiKey.isEmpty) {
      return InsightData(
        weekly: S.isEn
            ? 'Week 1–2 had more good days, while week 3 felt heavier. That rhythm is totally normal.'
            : '1~2주차에 좋은 날이 많았고, 3주차에는 조금 무거운 날들이 있었어요. 그런 흐름은 자연스러운 거예요.',
        monthly: S.isEn
            ? 'Overall you logged $totalDays days this month — that consistency is something to be proud of.'
            : '이번 달 $totalDays일을 기록했어요. 꾸준히 나를 돌아본 한 달이었어요.',
        encouragement: S.isEn
            ? 'Next month, keep noticing the small moments — they add up.'
            : '다음 달도 작은 순간들을 놓치지 마요. 그게 쌓여서 나를 만들어가요.',
      );
    }

    final labelMap = S.isEn
        ? {5: 'Good', 4: 'Okay', 3: 'Meh', 2: 'Bad', 1: 'Hard'}
        : {5: '좋아', 4: '괜찮아', 3: '그냥 그래', 2: '별로야', 1: '힘들어'};

    String weekSummary(Map<int, int> w) => w.entries
        .where((e) => e.value > 0)
        .map((e) => '${labelMap[e.key]}×${e.value}')
        .join(' ');

    final weeklySummary = weeklyData.asMap().entries
        .where((e) => e.value.isNotEmpty)
        .map((e) => '${e.key + 1}주차: ${weekSummary(e.value)}')
        .join(', ');

    final distribution = emotionCounts.entries
        .where((e) => e.value > 0)
        .map((e) => '${labelMap[e.key]}:${e.value}일')
        .join(' ');

    final memos = memoSamples.take(5).join(' / ');

    final prompt = S.isEn
        ? '''Emotion record for $totalDays days.
Monthly: $distribution
Weekly: $weeklySummary
${memos.isNotEmpty ? 'Notes: $memos' : ''}

Write 3 short paragraphs for a 20-30s woman, warm and empathetic tone:
[WEEKLY] 2 sentences about the weekly emotional flow pattern.
[MONTHLY] 2 sentences about the overall monthly pattern.
[NEXT] 1 encouraging sentence for next month.
Label each paragraph with [WEEKLY], [MONTHLY], [NEXT]. Under 150 words total.'''
        : '''이번 달 $totalDays일 감정 기록.
월간: $distribution
주간: $weeklySummary
${memos.isNotEmpty ? '메모: $memos' : ''}

20-30대 여성에게 공감가는 따뜻한 톤으로 아래 3섹션을 작성해주세요:
[WEEKLY] 주간별 감정 흐름 패턴 2문장.
[MONTHLY] 이번 달 전체 감정 패턴 2문장.
[NEXT] 다음 달을 위한 응원 1문장.
각 단락은 [WEEKLY], [MONTHLY], [NEXT] 태그로 시작. 총 120자 이내.''';

    try {
      final response = await http
          .post(
            Uri.parse(_apiUrl),
            headers: {
              'Content-Type': 'application/json',
              'x-api-key': _apiKey,
              'anthropic-version': '2023-06-01',
            },
            body: jsonEncode({
              'model': 'claude-haiku-4-5-20251001',
              'max_tokens': 400,
              'messages': [
                {'role': 'user', 'content': prompt}
              ],
            }),
          )
          .timeout(const Duration(seconds: 20));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final text = (data['content'] as List).first['text'] as String;
        final result = _parse(text);
        if (result != null) {
          try { await FirebaseAnalytics.instance.logEvent(name: 'ai_insights_success'); } catch (_) {}
        }
        return result;
      }
    } catch (e) {
      try {
        await FirebaseAnalytics.instance.logEvent(
          name: 'ai_insights_error',
          parameters: {'error': e.toString().substring(0, 100)},
        );
      } catch (_) {}
    }
    return null;
  }

  static InsightData? _parse(String text) {
    String extract(String tag) {
      final start = text.indexOf('[$tag]');
      if (start == -1) return '';
      final content = text.substring(start + tag.length + 2).trim();
      final nextTag = RegExp(r'\[(?:WEEKLY|MONTHLY|NEXT)\]').firstMatch(content);
      return (nextTag != null ? content.substring(0, nextTag.start) : content).trim();
    }

    final weekly = extract('WEEKLY');
    final monthly = extract('MONTHLY');
    final next = extract('NEXT');
    if (weekly.isEmpty && monthly.isEmpty) return null;
    return InsightData(weekly: weekly, monthly: monthly, encouragement: next);
  }
}
