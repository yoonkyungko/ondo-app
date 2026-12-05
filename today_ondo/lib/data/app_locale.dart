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

  static String get addPhoto          => _isEn ? 'Add'     : '추가';
  static String get camera            => _isEn ? 'Camera'  : '카메라';
  static String get gallery           => _isEn ? 'Gallery' : '갤러리';
  static String get photoLimitReached => _isEn
      ? 'Upgrade to Ondo Plus for up to 4 photos'
      : 'Ondo Plus로 사진을 최대 4장까지 추가할 수 있어요';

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

  static String get appLock           => _isEn ? 'App Lock'          : '앱 잠금';
  static String get appLockReason     => _isEn ? 'Unlock to access your emotion records.' : '감정 기록을 보려면 인증이 필요해요.';
  static String get appLockEnableReason => _isEn ? 'Authenticate to enable App Lock.' : '앱 잠금을 활성화하려면 인증이 필요해요.';
  static String get unlockBtn         => _isEn ? 'Unlock'            : '잠금 해제';
  static String get useBiometric      => _isEn ? 'Face ID / Touch ID' : 'Face ID / Touch ID';
  static String get emotionChart      => _isEn ? 'Emotion Chart'     : '감정 차트';
  static String get emotionChartDesc  => _isEn ? 'View your monthly emotion flow' : '월별 감정 흐름을 한눈에 확인해요';

  static String milestoneTitle(int days) => _isEn ? '$days-Day Streak!' : '$days일 연속 달성!';
  static String milestoneBodyFor(int days) {
    assert(days >= 30, 'milestoneBodyFor은 마일스톤 값(30, 100, 365)으로만 호출해야 합니다.');
    if (_isEn) {
      if (days >= 365) return "365 days. You know yourself a little better than you did a year ago.";
      if (days >= 100) return "Triple digits. Only those who know how hard it is to keep going really understand.";
      return "You've tended to your emotions for 30 days. That's actually a big deal.";
    }
    if (days >= 365) return '365일. 1년 전의 나보다 조금 더 나를 잘 아는 사람이 됐을 거예요.';
    if (days >= 100) return '세 자릿수. 지속하는 게 얼마나 어려운지 아는 사람만 알아요.';
    return '30일 동안 자신의 감정을 돌봤어요. 그게 꽤 대단한 일이에요.';
  }

  static String get streak            => _isEn ? 'Emotion Streak'    : '감정 스트릭';
  static String get streakCurrent     => _isEn ? 'Current Streak'    : '현재 연속';
  static String get streakBest        => _isEn ? 'Best Streak'       : '최장 기록';
  static String get streakDays        => _isEn ? 'days'              : '일';
  static String get streakLocked      => _isEn ? 'Track your streak with Ondo Plus' : 'Ondo Plus로 연속 기록을 확인해보세요';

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

  static String get cancelBtn          => _isEn ? 'Cancel'   : '취소';

  static String get backupNoRecord     => _isEn ? 'No records to export' : '내보낼 기록이 없어요';
  static String get backupConfirmTitle => _isEn ? 'Before you export'    : '내보내기 전 확인해주세요';
  static String get backupConfirmBody  => _isEn
      ? 'The exported file contains your emotion records and notes.\nStore it somewhere safe.'
      : '내보낸 파일에는 감정 기록과 메모가 포함됩니다.\n안전한 위치에 저장해주세요.';
  static String get backupExportBtn    => _isEn ? 'Export'   : '내보내기';
  static String get backupSuccess      => _isEn ? 'Records exported safely 🌿' : '기록이 안전하게 내보내졌어요 🌿';
  static String get backupSubject      => _isEn ? "Today's Ondo Backup"   : '오늘의 온도 백업';

  static String get importInvalidFile  => _isEn ? 'Invalid file format.'          : '파일 형식이 올바르지 않아요.';
  static String get importEmptyFile    => _isEn ? 'No records found in the backup.' : '백업 파일에 기록이 없어요.';
  static String get importOverwriteTitle => _isEn ? 'Overwrite Existing Records'  : '기존 기록 덮어쓰기';
  static String importOverwriteBody(int n) => _isEn
      ? '$n date(s) overlap with existing records.\nThose entries will be replaced with the backup.'
      : '${n}개의 날짜가 기존 기록과 겹칩니다.\n해당 날짜의 기록이 백업 내용으로 교체됩니다.';
  static String get importBtn          => _isEn ? 'Import'   : '가져오기';


  static String emotionLabel(int level) {
    if (_isEn) {
      const en = {5: 'Good', 4: 'Okay', 3: 'Meh', 2: 'Bad', 1: 'Hard'};
      return en[level] ?? '';
    }
    const ko = {5: '좋아', 4: '괜찮아', 3: '그냥 그래', 2: '별로야', 1: '힘들어'};
    return ko[level] ?? '';
  }

  // 저장된 서브 감정 텍스트를 현재 언어로 변환 (한/영 양방향)
  static String localizeDetailEmotion(String stored, int level) {
    const ko = <int, List<String>>{
      5: ['기뻐', '뿌듯해', '설레', '사랑스러워', '신나', '활기차', '황홀해', '감격스러워'],
      4: ['평온해', '만족해', '감사해', '여유로워', '편안해', '든든해', '차분해', '기대돼'],
      3: ['그냥 그래', '멍해', '지루해', '흐릿해', '복잡해', '무감각해', '애매해', '덤덤해'],
      2: ['피곤해', '답답해', '불안해', '외로워', '짜증나', '억울해', '초조해', '서운해'],
      1: ['무기력', '슬퍼', '화나', '공허해', '절망스러워', '두려워', '지쳐', '막막해'],
    };
    const en = <int, List<String>>{
      5: ['Joyful', 'Proud', 'Excited', 'Loving', 'Thrilled', 'Energetic', 'Ecstatic', 'Moved'],
      4: ['Peaceful', 'Satisfied', 'Grateful', 'Relaxed', 'Comfortable', 'Secure', 'Calm', 'Hopeful'],
      3: ['Just fine', 'Blank', 'Bored', 'Foggy', 'Complicated', 'Numb', 'Ambiguous', 'Indifferent'],
      2: ['Tired', 'Frustrated', 'Anxious', 'Lonely', 'Irritated', 'Wronged', 'Nervous', 'Hurt'],
      1: ['Lethargic', 'Sad', 'Angry', 'Empty', 'Hopeless', 'Fearful', 'Exhausted', 'Lost'],
    };
    final koList = ko[level] ?? [];
    final enList = en[level] ?? [];
    final koIdx = koList.indexOf(stored);
    if (koIdx != -1) return _isEn ? enList[koIdx] : stored;
    final enIdx = enList.indexOf(stored);
    if (enIdx != -1) return _isEn ? stored : koList[enIdx];
    return stored;
  }

  static List<String> detailEmotions(int level, {bool all = false}) {
    if (_isEn) {
      const en = <int, List<String>>{
        5: ['Joyful', 'Proud', 'Excited', 'Loving', 'Thrilled', 'Energetic', 'Ecstatic', 'Moved'],
        4: ['Peaceful', 'Satisfied', 'Grateful', 'Relaxed', 'Comfortable', 'Secure', 'Calm', 'Hopeful'],
        3: ['Just fine', 'Blank', 'Bored', 'Foggy', 'Complicated', 'Numb', 'Ambiguous', 'Indifferent'],
        2: ['Tired', 'Frustrated', 'Anxious', 'Lonely', 'Irritated', 'Wronged', 'Nervous', 'Hurt'],
        1: ['Lethargic', 'Sad', 'Angry', 'Empty', 'Hopeless', 'Fearful', 'Exhausted', 'Lost'],
      };
      final list = en[level] ?? [];
      return all ? list : list.take(4).toList();
    }
    const ko = <int, List<String>>{
      5: ['기뻐', '뿌듯해', '설레', '사랑스러워', '신나', '활기차', '황홀해', '감격스러워'],
      4: ['평온해', '만족해', '감사해', '여유로워', '편안해', '든든해', '차분해', '기대돼'],
      3: ['그냥 그래', '멍해', '지루해', '흐릿해', '복잡해', '무감각해', '애매해', '덤덤해'],
      2: ['피곤해', '답답해', '불안해', '외로워', '짜증나', '억울해', '초조해', '서운해'],
      1: ['무기력', '슬퍼', '화나', '공허해', '절망스러워', '두려워', '지쳐', '막막해'],
    };
    final list = ko[level] ?? [];
    return all ? list : list.take(4).toList();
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
