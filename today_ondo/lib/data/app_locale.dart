import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

final localeNotifier = ValueNotifier<Locale>(const Locale('ko'));

void initLocale() {
  final code = Hive.box('prefs').get('locale', defaultValue: 'ko') as String;
  localeNotifier.value = Locale(code);
}

Future<void> setLocale(Locale locale) async {
  await Hive.box('prefs').put('locale', locale.languageCode);
  localeNotifier.value = locale;
}

bool get _isEn => localeNotifier.value.languageCode == 'en';

class S {
  static bool get isEn => _isEn;

  static String get appName        => _isEn ? "Today's Ondo" : '오늘의 온도';

  static String get today         => _isEn ? 'Today'     : '오늘';
  static String get calendar      => _isEn ? 'Calendar'  : '캘린더';
  static String get my            => _isEn ? 'My'        : '마이';

  static String get feelingNow    => _isEn ? 'How am I feeling right now?' : '지금 이 순간 내 감정은';
  static String get moreDetail    => _isEn ? 'Describe it more precisely'  : '조금 더 정확하게 표현해볼까요?';
  static String get diaryHint     => _isEn ? 'How was your day? (optional)' : '오늘 어떤 하루였어? (선택사항)';
  static String get save          => _isEn ? 'Save'  : '저장하기';
  static String get editBtn       => _isEn ? 'Edit'  : '수정하기';

  static String get totalRecords  => _isEn ? 'Total Records' : '총 기록';
  static String get noRecord      => _isEn ? 'Write your first entry today' : '오늘 첫 기록을 남겨봐요';
  static String get emotionStats  => _isEn ? 'Emotion Stats' : '감정 통계';
  static String get noRecordYet   => _isEn ? 'No records yet' : '아직 기록이 없어요';

  static String get premium       => _isEn ? 'Premium'      : '프리미엄';
  static String get removeAds     => _isEn ? 'Remove Ads'   : '광고 제거';
  static String get removeAdsDesc => _isEn ? 'Record without ads with one purchase' : '한 번 구매로 광고 없이 기록해요';
  static String get adFreeActive  => _isEn ? 'Ad-free experience active' : '광고 없는 화면을 사용 중이에요';

  static String get premiumTheme       => _isEn ? 'Premium Themes'          : '프리미엄 테마';
  static String get premiumThemeDesc   => _isEn ? 'Unlock 2 exclusive color themes' : '2가지 프리미엄 컬러 테마 잠금 해제';
  static String get premiumThemeActive => _isEn ? 'Premium themes unlocked' : '프리미엄 테마 사용 중이에요';

  static String get exportImage       => _isEn ? 'Monthly Export'   : '월간 기록 내보내기';
  static String get exportImageDesc   => _isEn ? 'Save this month as a shareable image' : '이번 달 감정을 이미지로 내보내요';
  static String get exportImageActive => _isEn ? 'Export unlocked' : '내보내기 사용 중이에요';

  static String get aiInsights        => _isEn ? 'AI Insights'      : 'AI 감정 인사이트';
  static String get aiInsightsDesc    => _isEn ? 'Monthly emotional pattern analysis · subscription' : '이번 달 감정 패턴 AI 분석 · 월 구독';
  static String get aiInsightsActive  => _isEn ? 'AI Insights active' : 'AI 인사이트 사용 중이에요';

  static String get generateInsights   => _isEn ? 'Generate Insights'   : '인사이트 보기';
  static String get insightsLoading    => _isEn ? 'Analyzing your emotions…' : '감정을 분석하는 중이에요…';
  static String get insightsError      => _isEn ? 'Something went wrong. Please try again.' : '인사이트 생성에 실패했어요. 다시 시도해주세요.';
  static String get insightsNoRecord   => _isEn ? 'No records this month.' : '이번 달 기록이 없어요.';
  static String get shareImage         => _isEn ? 'Share'              : '공유하기';
  static String get exportPreviewTitle => _isEn ? 'Monthly Record'     : '월간 기록';

  static String get notification    => _isEn ? 'Notifications'    : '알림';
  static String get notifReminder   => _isEn ? 'Daily Reminder'   : '매일 리마인더';
  static String get notifTime       => _isEn ? 'Reminder Time'    : '알림 시간';
  static String get notifPermTitle  => _isEn ? 'Stay in touch with yourself' : '매일 나와 대화해봐요';
  static String get notifPermBody   => _isEn ? 'Get daily reminders to record your emotions.' : '감정 기록 리마인더를 보내드릴게요.';
  static String get notifAllow      => _isEn ? 'Allow'            : '알림 받기';
  static String get notifSkip       => _isEn ? 'Not Now'          : '나중에';

  static String get dataManage    => _isEn ? 'Data'          : '데이터 관리';
  static String get exportData    => _isEn ? 'Export Data'   : '데이터 내보내기';
  static String get exportDesc    => _isEn ? 'Save all records as a JSON file' : '전체 기록을 JSON 파일로 저장해요';
  static String get importData    => _isEn ? 'Import Data'   : '데이터 가져오기';
  static String get importDesc    => _isEn ? 'Restore from backup file' : '백업 파일에서 기록을 복원해요';

  static String get noToday       => _isEn ? 'No record for today yet'  : '아직 기록이 없어요';
  static String get noFuture      => _isEn ? "Can't record yet"         : '아직 기록할 수 없어요';
  static String get noPast        => _isEn ? 'No record for this day'   : '기록이 없는 날이에요';

  static String get settings      => _isEn ? 'Settings'   : '설정';
  static String get language      => _isEn ? 'Language'   : '언어';
  static String get theme         => _isEn ? 'Theme'      : '테마';
  static String get license       => _isEn ? 'Licenses'   : '라이선스';
  static String get buyBtn        => _isEn ? 'Purchase'   : '구매하기';
  static String get restoreBtn    => _isEn ? 'Restore Purchase' : '구매 복원';
  static String get cantBuy       => _isEn ? 'Purchase unavailable' : '현재 구매를 진행할 수 없어요.';

  static String monthRecords(int n) =>
      _isEn ? 'Records: $n days' : '이번 달 기록: $n일';

  static String importedCount(int n) =>
      _isEn ? 'Imported $n records.' : '$n개의 기록을 가져왔어요.';


  static String emotionLabel(int level) {
    if (_isEn) {
      const en = {5: 'Good', 4: 'Okay', 3: 'Meh', 2: 'Bad', 1: 'Hard'};
      return en[level] ?? '';
    }
    const ko = {5: '좋아', 4: '괜찮아', 3: '그냥 그래', 2: '별로야', 1: '힘들어'};
    return ko[level] ?? '';
  }

  static List<String> detailEmotions(int level) {
    if (_isEn) {
      const en = <int, List<String>>{
        5: ['Joyful', 'Proud', 'Excited', 'Loving'],
        4: ['Peaceful', 'Satisfied', 'Grateful', 'Relaxed'],
        3: ['Just fine', 'Blank', 'Bored', 'Foggy'],
        2: ['Tired', 'Frustrated', 'Anxious', 'Lonely'],
        1: ['Lethargic', 'Sad', 'Angry', 'Empty'],
      };
      return en[level] ?? [];
    }
    const ko = <int, List<String>>{
      5: ['기뻐', '뿌듯해', '설레', '사랑스러워'],
      4: ['평온해', '만족해', '감사해', '여유로워'],
      3: ['그냥 그래', '멍해', '지루해', '흐릿해'],
      2: ['피곤해', '답답해', '불안해', '외로워'],
      1: ['무기력', '슬퍼', '화나', '공허해'],
    };
    return ko[level] ?? [];
  }

  static String formatDate(DateTime date) {
    if (_isEn) {
      const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return '${months[date.month - 1]} ${date.day}, ${weekdays[date.weekday - 1]}';
    }
    const weekdays = ['월', '화', '수', '목', '금', '토', '일'];
    return '${date.month}월 ${date.day}일 ${weekdays[date.weekday - 1]}요일';
  }
}
