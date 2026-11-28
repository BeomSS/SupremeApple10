// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => '천하제일 사과게임';

  @override
  String get appSubtitle => '드래그해서 합이 10이 되게 만들어요!';

  @override
  String get classicMode => '클래식 모드';

  @override
  String get classicModeDesc => '120초 타임어택 · 랭킹 기록';

  @override
  String get rankedMode => '랭크 모드';

  @override
  String get rankedModeDesc => '60초 시작 · 보너스 시간 · 클리어 남은 시간 경쟁';

  @override
  String get rankedTimeBadge => '60초+보너스';

  @override
  String get practiceMode => '연습 모드';

  @override
  String get practiceModeDesc => '시간 제한 없음 · 힌트 & 되돌리기';

  @override
  String get ranking => '랭킹';

  @override
  String get settings => '설정';

  @override
  String get howToPlay => '게임 방법';

  @override
  String get score => '점수';

  @override
  String get bestScore => '최고점수';

  @override
  String get time => '시간';

  @override
  String get combo => '콤보';

  @override
  String get maxCombo => '최대 콤보';

  @override
  String get remainingMoves => '남은 조합';

  @override
  String get sumLabel => '합계';

  @override
  String get reset => '새 판';

  @override
  String get home => '홈';

  @override
  String get hint => '힌트';

  @override
  String get undo => '되돌리기';

  @override
  String get shuffle => '셔플';

  @override
  String get finishPractice => '연습 끝내기';

  @override
  String get gameOverTitle => '타임 업!';

  @override
  String get perfectClearTitle => '퍼펙트 클리어!!';

  @override
  String get noMoreMovesTitle => '더 이상 조합이 없어요!';

  @override
  String get practiceCompleteTitle => '연습 결과';

  @override
  String get newRecordBadge => '신기록!';

  @override
  String get applesCleared => '지운 사과';

  @override
  String get multiClears => '3개+ 동시 제거';

  @override
  String get playAgain => '다시 하기';

  @override
  String get backToHome => '메인으로';

  @override
  String get localRankingTab => '내 기록';

  @override
  String get gameCenterTab => 'Game Center';

  @override
  String get noScoresYet => '아직 클래식 기록이 없어요!\n첫 게임을 플레이해 보세요.';

  @override
  String get openGameCenter => 'Game Center 리더보드 열기';

  @override
  String gameCenterSignedIn(String name) {
    return 'Game Center 연결됨: $name';
  }

  @override
  String get gameCenterNotSignedIn => 'Game Center에 로그인하면 전 세계 점수를 겨룰 수 있어요!';

  @override
  String get gameCenterSignIn => 'Game Center 로그인';

  @override
  String get gameCenterIosOnly =>
      'Android 글로벌 랭킹은 추후 업데이트로 지원 예정이에요.\n내 기록 탭에서 최고 점수를 확인할 수 있어요!';

  @override
  String get gameCenterUnavailable =>
      '현재 기기에서 Game Center를 열 수 없어요.\niPhone 설정 또는 App Store Connect 연결을 확인해 주세요.';

  @override
  String get soundEffects => '효과음';

  @override
  String get hapticFeedback => '진동 (햅틱)';

  @override
  String get showDragSum => '드래그 합계 표시';

  @override
  String get showDragSumDesc => '드래그할 때 선택한 사과들의 합을 보여줘요';

  @override
  String get language => '언어';

  @override
  String get languageSystem => '기기 설정';

  @override
  String get languageKo => '한국어';

  @override
  String get languageEn => 'English';

  @override
  String get close => '닫기';

  @override
  String get ok => '확인';

  @override
  String get cancel => '취소';

  @override
  String get confirmResetTitle => '새 판으로 시작할까요?';

  @override
  String get confirmResetMessage => '현재 진행 중인 점수는 초기화됩니다.';

  @override
  String get confirmHomeTitle => '메인 화면으로 나갈까요?';

  @override
  String get confirmHomeMessage => '현재 진행 중인 게임이 종료됩니다.';

  @override
  String get howToRule1Title => '1. 사각형으로 드래그';

  @override
  String get howToRule1Body => '원하는 사과들을 손가락으로 드래그해 네모 영역으로 감싸세요.';

  @override
  String get howToRule2Title => '2. 합이 정확히 10!';

  @override
  String get howToRule2Body => '선택한 사과 숫자의 합이 10이 되면 손을 떼는 순간 팡! 터집니다.';

  @override
  String get howToRule3Title => '3. 2개, 3개, 4개도 OK!';

  @override
  String get howToRule3Body =>
      '예: 3+7, 2+3+5, 1+1+2+6처럼 빈칸을 포함해도 합이 10이면 점수가 올라요!';

  @override
  String get howToRule4Title => '4. 연속 콤보로 신나게!';

  @override
  String get howToRule4Body => '빠르게 연속으로 지우면 콤보 연출과 상쾌한 사운드가 이어집니다.';

  @override
  String get practiceNoLimitBadge => '시간 무제한';

  @override
  String get classicTimeBadge => '120초';

  @override
  String scoreUnit(int count) {
    return '$count점';
  }

  @override
  String comboBanner(int count) {
    return '$count 콤보!';
  }

  @override
  String multiAppleBanner(int count) {
    return '$count개 동시!';
  }

  @override
  String get noHintAvailable => '남은 조합이 없어요! 셔플하거나 새 판을 시작해 보세요.';

  @override
  String get deadlockNotice => '더 이상 합이 10인 조합이 없어요!';

  @override
  String get finishNow => '결과 보기';

  @override
  String get remainingApples => '남은 사과';

  @override
  String get rankedClearTitle => '랭크 클리어!!';

  @override
  String get rankedFailedTitle => '클리어 실패';

  @override
  String get rankedRemainingTime => '클리어 남은 시간';

  @override
  String get rankedNotClearedHint => '모든 사과(170개)를 지워야 랭크 기록에 등록돼요!';

  @override
  String get rankedRequiresGameCenterTitle => 'Game Center 로그인 필요';

  @override
  String get rankedRequiresGameCenterBody =>
      '랭크 모드는 공정한 기록 등록을 위해 Apple Game Center 로그인 후 플레이할 수 있어요.';

  @override
  String get rankedAndroidNotice =>
      '랭크 모드는 현재 iOS Game Center 전용으로 제공돼요.\nAndroid 글로벌 랭크 모드는 추후 업데이트 예정입니다!';

  @override
  String bonusSecondsText(String seconds) {
    return '+$seconds초';
  }

  @override
  String secondsUnit(String seconds) {
    return '$seconds초';
  }

  @override
  String get classicTab => '클래식';

  @override
  String get rankedTab => '랭크';

  @override
  String get noRankedScoresYet =>
      '아직 랭크 클리어 기록이 없어요!\n170개 사과를 모두 지우고 남은 시간을 겨뤄보세요.';

  @override
  String get openClassicLeaderboard => '클래식 점수 리더보드';

  @override
  String get openRankedLeaderboard => '랭크 남은 시간 리더보드';

  @override
  String get pausedTitle => '일시정지';

  @override
  String get pausedMessage => '준비가 되면 계속하기를 눌러 게임을 이어가세요.';

  @override
  String get resume => '계속하기';

  @override
  String get playLandscape => '가로로 플레이하기';

  @override
  String get playLandscapeDesc => '근본 17×10 보드 · 클래식 / 랭크 / 연습';

  @override
  String get playPortrait => '세로로 플레이하기';

  @override
  String get playPortraitDesc => '한 손 10×17 보드 · 클래식 / 랭크 / 연습';

  @override
  String get landscapeModeLabel => '가로 모드 (17×10)';

  @override
  String get portraitModeLabel => '세로 모드 (10×17)';

  @override
  String get back => '뒤로';
}
