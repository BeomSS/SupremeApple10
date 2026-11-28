import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ko.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ko'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In ko, this message translates to:
  /// **'천하제일 사과게임'**
  String get appTitle;

  /// No description provided for @appSubtitle.
  ///
  /// In ko, this message translates to:
  /// **'드래그해서 합이 10이 되게 만들어요!'**
  String get appSubtitle;

  /// No description provided for @classicMode.
  ///
  /// In ko, this message translates to:
  /// **'클래식 모드'**
  String get classicMode;

  /// No description provided for @classicModeDesc.
  ///
  /// In ko, this message translates to:
  /// **'120초 타임어택 · 랭킹 기록'**
  String get classicModeDesc;

  /// No description provided for @rankedMode.
  ///
  /// In ko, this message translates to:
  /// **'랭크 모드'**
  String get rankedMode;

  /// No description provided for @rankedModeDesc.
  ///
  /// In ko, this message translates to:
  /// **'60초 시작 · 보너스 시간 · 클리어 남은 시간 경쟁'**
  String get rankedModeDesc;

  /// No description provided for @rankedTimeBadge.
  ///
  /// In ko, this message translates to:
  /// **'60초+보너스'**
  String get rankedTimeBadge;

  /// No description provided for @practiceMode.
  ///
  /// In ko, this message translates to:
  /// **'연습 모드'**
  String get practiceMode;

  /// No description provided for @practiceModeDesc.
  ///
  /// In ko, this message translates to:
  /// **'시간 제한 없음 · 힌트 & 되돌리기'**
  String get practiceModeDesc;

  /// No description provided for @ranking.
  ///
  /// In ko, this message translates to:
  /// **'랭킹'**
  String get ranking;

  /// No description provided for @settings.
  ///
  /// In ko, this message translates to:
  /// **'설정'**
  String get settings;

  /// No description provided for @howToPlay.
  ///
  /// In ko, this message translates to:
  /// **'게임 방법'**
  String get howToPlay;

  /// No description provided for @score.
  ///
  /// In ko, this message translates to:
  /// **'점수'**
  String get score;

  /// No description provided for @bestScore.
  ///
  /// In ko, this message translates to:
  /// **'최고점수'**
  String get bestScore;

  /// No description provided for @time.
  ///
  /// In ko, this message translates to:
  /// **'시간'**
  String get time;

  /// No description provided for @combo.
  ///
  /// In ko, this message translates to:
  /// **'콤보'**
  String get combo;

  /// No description provided for @maxCombo.
  ///
  /// In ko, this message translates to:
  /// **'최대 콤보'**
  String get maxCombo;

  /// No description provided for @remainingMoves.
  ///
  /// In ko, this message translates to:
  /// **'남은 조합'**
  String get remainingMoves;

  /// No description provided for @sumLabel.
  ///
  /// In ko, this message translates to:
  /// **'합계'**
  String get sumLabel;

  /// No description provided for @reset.
  ///
  /// In ko, this message translates to:
  /// **'새 판'**
  String get reset;

  /// No description provided for @home.
  ///
  /// In ko, this message translates to:
  /// **'홈'**
  String get home;

  /// No description provided for @hint.
  ///
  /// In ko, this message translates to:
  /// **'힌트'**
  String get hint;

  /// No description provided for @undo.
  ///
  /// In ko, this message translates to:
  /// **'되돌리기'**
  String get undo;

  /// No description provided for @shuffle.
  ///
  /// In ko, this message translates to:
  /// **'셔플'**
  String get shuffle;

  /// No description provided for @finishPractice.
  ///
  /// In ko, this message translates to:
  /// **'연습 끝내기'**
  String get finishPractice;

  /// No description provided for @gameOverTitle.
  ///
  /// In ko, this message translates to:
  /// **'타임 업!'**
  String get gameOverTitle;

  /// No description provided for @perfectClearTitle.
  ///
  /// In ko, this message translates to:
  /// **'퍼펙트 클리어!!'**
  String get perfectClearTitle;

  /// No description provided for @noMoreMovesTitle.
  ///
  /// In ko, this message translates to:
  /// **'더 이상 조합이 없어요!'**
  String get noMoreMovesTitle;

  /// No description provided for @practiceCompleteTitle.
  ///
  /// In ko, this message translates to:
  /// **'연습 결과'**
  String get practiceCompleteTitle;

  /// No description provided for @newRecordBadge.
  ///
  /// In ko, this message translates to:
  /// **'신기록!'**
  String get newRecordBadge;

  /// No description provided for @applesCleared.
  ///
  /// In ko, this message translates to:
  /// **'지운 사과'**
  String get applesCleared;

  /// No description provided for @multiClears.
  ///
  /// In ko, this message translates to:
  /// **'3개+ 동시 제거'**
  String get multiClears;

  /// No description provided for @playAgain.
  ///
  /// In ko, this message translates to:
  /// **'다시 하기'**
  String get playAgain;

  /// No description provided for @backToHome.
  ///
  /// In ko, this message translates to:
  /// **'메인으로'**
  String get backToHome;

  /// No description provided for @localRankingTab.
  ///
  /// In ko, this message translates to:
  /// **'내 기록'**
  String get localRankingTab;

  /// No description provided for @gameCenterTab.
  ///
  /// In ko, this message translates to:
  /// **'Game Center'**
  String get gameCenterTab;

  /// No description provided for @noScoresYet.
  ///
  /// In ko, this message translates to:
  /// **'아직 클래식 기록이 없어요!\n첫 게임을 플레이해 보세요.'**
  String get noScoresYet;

  /// No description provided for @openGameCenter.
  ///
  /// In ko, this message translates to:
  /// **'Game Center 리더보드 열기'**
  String get openGameCenter;

  /// No description provided for @gameCenterSignedIn.
  ///
  /// In ko, this message translates to:
  /// **'Game Center 연결됨: {name}'**
  String gameCenterSignedIn(String name);

  /// No description provided for @gameCenterNotSignedIn.
  ///
  /// In ko, this message translates to:
  /// **'Game Center에 로그인하면 전 세계 점수를 겨룰 수 있어요!'**
  String get gameCenterNotSignedIn;

  /// No description provided for @gameCenterSignIn.
  ///
  /// In ko, this message translates to:
  /// **'Game Center 로그인'**
  String get gameCenterSignIn;

  /// No description provided for @gameCenterIosOnly.
  ///
  /// In ko, this message translates to:
  /// **'Android 글로벌 랭킹은 추후 업데이트로 지원 예정이에요.\n내 기록 탭에서 최고 점수를 확인할 수 있어요!'**
  String get gameCenterIosOnly;

  /// No description provided for @gameCenterUnavailable.
  ///
  /// In ko, this message translates to:
  /// **'현재 기기에서 Game Center를 열 수 없어요.\niPhone 설정 또는 App Store Connect 연결을 확인해 주세요.'**
  String get gameCenterUnavailable;

  /// No description provided for @soundEffects.
  ///
  /// In ko, this message translates to:
  /// **'효과음'**
  String get soundEffects;

  /// No description provided for @hapticFeedback.
  ///
  /// In ko, this message translates to:
  /// **'진동 (햅틱)'**
  String get hapticFeedback;

  /// No description provided for @showDragSum.
  ///
  /// In ko, this message translates to:
  /// **'드래그 합계 표시'**
  String get showDragSum;

  /// No description provided for @showDragSumDesc.
  ///
  /// In ko, this message translates to:
  /// **'드래그할 때 선택한 사과들의 합을 보여줘요'**
  String get showDragSumDesc;

  /// No description provided for @language.
  ///
  /// In ko, this message translates to:
  /// **'언어'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In ko, this message translates to:
  /// **'기기 설정'**
  String get languageSystem;

  /// No description provided for @languageKo.
  ///
  /// In ko, this message translates to:
  /// **'한국어'**
  String get languageKo;

  /// No description provided for @languageEn.
  ///
  /// In ko, this message translates to:
  /// **'English'**
  String get languageEn;

  /// No description provided for @close.
  ///
  /// In ko, this message translates to:
  /// **'닫기'**
  String get close;

  /// No description provided for @ok.
  ///
  /// In ko, this message translates to:
  /// **'확인'**
  String get ok;

  /// No description provided for @cancel.
  ///
  /// In ko, this message translates to:
  /// **'취소'**
  String get cancel;

  /// No description provided for @confirmResetTitle.
  ///
  /// In ko, this message translates to:
  /// **'새 판으로 시작할까요?'**
  String get confirmResetTitle;

  /// No description provided for @confirmResetMessage.
  ///
  /// In ko, this message translates to:
  /// **'현재 진행 중인 점수는 초기화됩니다.'**
  String get confirmResetMessage;

  /// No description provided for @confirmHomeTitle.
  ///
  /// In ko, this message translates to:
  /// **'메인 화면으로 나갈까요?'**
  String get confirmHomeTitle;

  /// No description provided for @confirmHomeMessage.
  ///
  /// In ko, this message translates to:
  /// **'현재 진행 중인 게임이 종료됩니다.'**
  String get confirmHomeMessage;

  /// No description provided for @howToRule1Title.
  ///
  /// In ko, this message translates to:
  /// **'1. 사각형으로 드래그'**
  String get howToRule1Title;

  /// No description provided for @howToRule1Body.
  ///
  /// In ko, this message translates to:
  /// **'원하는 사과들을 손가락으로 드래그해 네모 영역으로 감싸세요.'**
  String get howToRule1Body;

  /// No description provided for @howToRule2Title.
  ///
  /// In ko, this message translates to:
  /// **'2. 합이 정확히 10!'**
  String get howToRule2Title;

  /// No description provided for @howToRule2Body.
  ///
  /// In ko, this message translates to:
  /// **'선택한 사과 숫자의 합이 10이 되면 손을 떼는 순간 팡! 터집니다.'**
  String get howToRule2Body;

  /// No description provided for @howToRule3Title.
  ///
  /// In ko, this message translates to:
  /// **'3. 2개, 3개, 4개도 OK!'**
  String get howToRule3Title;

  /// No description provided for @howToRule3Body.
  ///
  /// In ko, this message translates to:
  /// **'예: 3+7, 2+3+5, 1+1+2+6처럼 빈칸을 포함해도 합이 10이면 점수가 올라요!'**
  String get howToRule3Body;

  /// No description provided for @howToRule4Title.
  ///
  /// In ko, this message translates to:
  /// **'4. 연속 콤보로 신나게!'**
  String get howToRule4Title;

  /// No description provided for @howToRule4Body.
  ///
  /// In ko, this message translates to:
  /// **'빠르게 연속으로 지우면 콤보 연출과 상쾌한 사운드가 이어집니다.'**
  String get howToRule4Body;

  /// No description provided for @practiceNoLimitBadge.
  ///
  /// In ko, this message translates to:
  /// **'시간 무제한'**
  String get practiceNoLimitBadge;

  /// No description provided for @classicTimeBadge.
  ///
  /// In ko, this message translates to:
  /// **'120초'**
  String get classicTimeBadge;

  /// No description provided for @scoreUnit.
  ///
  /// In ko, this message translates to:
  /// **'{count}점'**
  String scoreUnit(int count);

  /// No description provided for @comboBanner.
  ///
  /// In ko, this message translates to:
  /// **'{count} 콤보!'**
  String comboBanner(int count);

  /// No description provided for @multiAppleBanner.
  ///
  /// In ko, this message translates to:
  /// **'{count}개 동시!'**
  String multiAppleBanner(int count);

  /// No description provided for @noHintAvailable.
  ///
  /// In ko, this message translates to:
  /// **'남은 조합이 없어요! 셔플하거나 새 판을 시작해 보세요.'**
  String get noHintAvailable;

  /// No description provided for @deadlockNotice.
  ///
  /// In ko, this message translates to:
  /// **'더 이상 합이 10인 조합이 없어요!'**
  String get deadlockNotice;

  /// No description provided for @finishNow.
  ///
  /// In ko, this message translates to:
  /// **'결과 보기'**
  String get finishNow;

  /// No description provided for @remainingApples.
  ///
  /// In ko, this message translates to:
  /// **'남은 사과'**
  String get remainingApples;

  /// No description provided for @rankedClearTitle.
  ///
  /// In ko, this message translates to:
  /// **'랭크 클리어!!'**
  String get rankedClearTitle;

  /// No description provided for @rankedFailedTitle.
  ///
  /// In ko, this message translates to:
  /// **'클리어 실패'**
  String get rankedFailedTitle;

  /// No description provided for @rankedRemainingTime.
  ///
  /// In ko, this message translates to:
  /// **'클리어 남은 시간'**
  String get rankedRemainingTime;

  /// No description provided for @rankedNotClearedHint.
  ///
  /// In ko, this message translates to:
  /// **'모든 사과(170개)를 지워야 랭크 기록에 등록돼요!'**
  String get rankedNotClearedHint;

  /// No description provided for @rankedRequiresGameCenterTitle.
  ///
  /// In ko, this message translates to:
  /// **'Game Center 로그인 필요'**
  String get rankedRequiresGameCenterTitle;

  /// No description provided for @rankedRequiresGameCenterBody.
  ///
  /// In ko, this message translates to:
  /// **'랭크 모드는 공정한 기록 등록을 위해 Apple Game Center 로그인 후 플레이할 수 있어요.'**
  String get rankedRequiresGameCenterBody;

  /// No description provided for @rankedAndroidNotice.
  ///
  /// In ko, this message translates to:
  /// **'랭크 모드는 현재 iOS Game Center 전용으로 제공돼요.\nAndroid 글로벌 랭크 모드는 추후 업데이트 예정입니다!'**
  String get rankedAndroidNotice;

  /// No description provided for @bonusSecondsText.
  ///
  /// In ko, this message translates to:
  /// **'+{seconds}초'**
  String bonusSecondsText(String seconds);

  /// No description provided for @secondsUnit.
  ///
  /// In ko, this message translates to:
  /// **'{seconds}초'**
  String secondsUnit(String seconds);

  /// No description provided for @classicTab.
  ///
  /// In ko, this message translates to:
  /// **'클래식'**
  String get classicTab;

  /// No description provided for @rankedTab.
  ///
  /// In ko, this message translates to:
  /// **'랭크'**
  String get rankedTab;

  /// No description provided for @noRankedScoresYet.
  ///
  /// In ko, this message translates to:
  /// **'아직 랭크 클리어 기록이 없어요!\n170개 사과를 모두 지우고 남은 시간을 겨뤄보세요.'**
  String get noRankedScoresYet;

  /// No description provided for @openClassicLeaderboard.
  ///
  /// In ko, this message translates to:
  /// **'클래식 점수 리더보드'**
  String get openClassicLeaderboard;

  /// No description provided for @openRankedLeaderboard.
  ///
  /// In ko, this message translates to:
  /// **'랭크 남은 시간 리더보드'**
  String get openRankedLeaderboard;

  /// No description provided for @pausedTitle.
  ///
  /// In ko, this message translates to:
  /// **'일시정지'**
  String get pausedTitle;

  /// No description provided for @pausedMessage.
  ///
  /// In ko, this message translates to:
  /// **'준비가 되면 계속하기를 눌러 게임을 이어가세요.'**
  String get pausedMessage;

  /// No description provided for @resume.
  ///
  /// In ko, this message translates to:
  /// **'계속하기'**
  String get resume;

  /// No description provided for @playLandscape.
  ///
  /// In ko, this message translates to:
  /// **'가로로 플레이하기'**
  String get playLandscape;

  /// No description provided for @playLandscapeDesc.
  ///
  /// In ko, this message translates to:
  /// **'근본 17×10 보드 · 클래식 / 랭크 / 연습'**
  String get playLandscapeDesc;

  /// No description provided for @playPortrait.
  ///
  /// In ko, this message translates to:
  /// **'세로로 플레이하기'**
  String get playPortrait;

  /// No description provided for @playPortraitDesc.
  ///
  /// In ko, this message translates to:
  /// **'한 손 10×17 보드 · 클래식 / 랭크 / 연습'**
  String get playPortraitDesc;

  /// No description provided for @landscapeModeLabel.
  ///
  /// In ko, this message translates to:
  /// **'가로 모드 (17×10)'**
  String get landscapeModeLabel;

  /// No description provided for @portraitModeLabel.
  ///
  /// In ko, this message translates to:
  /// **'세로 모드 (10×17)'**
  String get portraitModeLabel;

  /// No description provided for @back.
  ///
  /// In ko, this message translates to:
  /// **'뒤로'**
  String get back;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ko'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ko':
      return AppLocalizationsKo();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
