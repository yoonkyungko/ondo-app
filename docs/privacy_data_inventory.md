# 오늘의 온도 — 수집 데이터 인벤토리

코드 근거: `today_ondo/lib/models/daily_record.dart`, `event_log.dart`, `lib/data/record_repository.dart`, `event_repository.dart`, `pubspec.yaml` (2026-09-19 기준)

## 표

| 데이터 항목 | 저장/전송 위치 | 용도 | PII 여부 |
|---|---|---|---|
| energyLevel (에너지/감정 레벨, int) | 로컬 저장 (Hive `records` 박스, `DailyRecord`) | 감정 기록 캘린더 표시 | 민감정보 소지 — 건강/심리상태로 해석될 수 있음 |
| detailEmotions (세부 감정 태그 목록) | 로컬 저장 (Hive `records`) | 감정 기록 상세 | 민감정보 소지 |
| note (자유 기록 텍스트, nullable) | 로컬 저장 (Hive `records`) | 일기 본문 | PII 가능성 높음 — 사용자가 실명/장소 등 자유 입력 가능 |
| createdAt (기록 날짜) | 로컬 저장 (Hive `records`) | 날짜별 기록 매칭 | 아님 |
| onboarding_done, first_open_logged, first_record_saved (플래그) | 로컬 저장 (Hive `prefs` 박스) | 온보딩/최초 실행 여부 판단 | 아님 |
| eventName (이벤트명: app_first_open / first_record_saved / record_saved) | 로컬 저장 (Hive `events` 박스) + 외부 전송 (Firebase Analytics `logEvent`) | 사용 로그 | 아님 |
| timestamp (이벤트 발생 시각) | 로컬 저장 (Hive `events` 박스) | 사용 로그 | 아님 |
| osVersion (OS 버전 문자열, `Platform.operatingSystemVersion`) | 로컬 저장 (Hive `events` 박스), app_first_open 이벤트에 한해 함께 저장 — **Firebase로는 파라미터 미전송** (코드상 `_fa(eventName)`만 호출, params 없음) | 최초 실행 환경 기록 | 기기정보 — 단독으로는 PII 아님 |
| Firebase Analytics 자동 수집 항목 (App Instance ID, 기기 모델, OS, 앱 버전, 대략적 지역, 세션 정보 등) | 외부 전송 (Firebase SDK가 `firebase_analytics` 의존성 포함만으로 자동 수집·전송, 코드에서 명시적으로 호출하지 않음) | Google 애널리틱스 기본 제공 지표 | 기기 식별자 포함 가능 — 방침에 반드시 명시 필요 |

## 코드에서 확인되지 않은 것 (명시적으로 "수집 안 함")
- 로그인/회원가입, 이메일, 전화번호 등 계정 정보 없음
- 위치정보 API 호출 없음
- 광고 식별자(IDFA/GAID) 직접 수집 코드 없음 (`google_mobile_ads` 등 광고 SDK 의존성 없음)
- 카메라/사진/연락처 등 권한 요청 코드 없음

## 카피라이터에게 확인 포인트
1. `note` 필드는 사용자가 자유 텍스트로 무엇이든 적을 수 있어 PII 유입 가능성이 가장 높음 — "이용자가 자발적으로 입력하는 정보" 문구로 커버 필요.
2. `energyLevel`/`detailEmotions`는 개인정보보호법상 민감정보(건강·심리 관련)로 다뤄질 여지가 있음 — 법무 검토 권고.
3. Firebase Analytics는 코드의 3개 커스텀 이벤트 외에도 SDK 자체가 기기 식별자 등을 자동 수집·해외 서버(Google) 전송함 — "제3자 제공/국외 이전" 조항 누락되지 않도록 확인.
