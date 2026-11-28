// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Supreme Apple 10';

  @override
  String get appSubtitle => 'Drag apples to make a sum of 10!';

  @override
  String get classicMode => 'Classic Mode';

  @override
  String get classicModeDesc => '120s Time Attack · Ranked';

  @override
  String get rankedMode => 'Ranked Mode';

  @override
  String get rankedModeDesc => '60s Start · Bonus Time · Clear Time Rank';

  @override
  String get rankedTimeBadge => '60s + Bonus';

  @override
  String get practiceMode => 'Practice Mode';

  @override
  String get practiceModeDesc => 'No Time Limit · Hints & Undo';

  @override
  String get ranking => 'Ranking';

  @override
  String get settings => 'Settings';

  @override
  String get howToPlay => 'How to Play';

  @override
  String get score => 'Score';

  @override
  String get bestScore => 'Best';

  @override
  String get time => 'Time';

  @override
  String get combo => 'Combo';

  @override
  String get maxCombo => 'Max Combo';

  @override
  String get remainingMoves => 'Moves';

  @override
  String get sumLabel => 'Sum';

  @override
  String get reset => 'New';

  @override
  String get home => 'Home';

  @override
  String get hint => 'Hint';

  @override
  String get undo => 'Undo';

  @override
  String get shuffle => 'Shuffle';

  @override
  String get finishPractice => 'Finish';

  @override
  String get gameOverTitle => 'Time\'s Up!';

  @override
  String get perfectClearTitle => 'Perfect Clear!!';

  @override
  String get noMoreMovesTitle => 'No More Moves!';

  @override
  String get practiceCompleteTitle => 'Practice Summary';

  @override
  String get newRecordBadge => 'NEW BEST!';

  @override
  String get applesCleared => 'Apples Cleared';

  @override
  String get multiClears => '3+ Multi Clears';

  @override
  String get playAgain => 'Play Again';

  @override
  String get backToHome => 'Main Menu';

  @override
  String get localRankingTab => 'My Scores';

  @override
  String get gameCenterTab => 'Game Center';

  @override
  String get noScoresYet =>
      'No Classic scores yet!\nPlay your first round to set a record.';

  @override
  String get openGameCenter => 'Open Game Center Leaderboard';

  @override
  String gameCenterSignedIn(String name) {
    return 'Connected to Game Center: $name';
  }

  @override
  String get gameCenterNotSignedIn =>
      'Sign in to Game Center to compete on global leaderboards!';

  @override
  String get gameCenterSignIn => 'Sign in to Game Center';

  @override
  String get gameCenterIosOnly =>
      'Android global leaderboards are planned for a future update.\nCheck your top runs under My Scores!';

  @override
  String get gameCenterUnavailable =>
      'Game Center is unavailable right now.\nPlease check iOS Game Center settings or App Store Connect setup.';

  @override
  String get soundEffects => 'Sound Effects';

  @override
  String get hapticFeedback => 'Haptics';

  @override
  String get showDragSum => 'Show Drag Sum';

  @override
  String get showDragSumDesc => 'Display the current total while dragging';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get languageKo => '한국어';

  @override
  String get languageEn => 'English';

  @override
  String get close => 'Close';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirmResetTitle => 'Start a fresh board?';

  @override
  String get confirmResetMessage => 'Your current game progress will be reset.';

  @override
  String get confirmHomeTitle => 'Return to main menu?';

  @override
  String get confirmHomeMessage => 'Your current game will end.';

  @override
  String get howToRule1Title => '1. Drag a Rectangle';

  @override
  String get howToRule1Body =>
      'Drag across the board to box in the apples you want to select.';

  @override
  String get howToRule2Title => '2. Make Exactly 10!';

  @override
  String get howToRule2Body =>
      'When the selected apples add up to 10, release to pop them!';

  @override
  String get howToRule3Title => '3. Any Count Works!';

  @override
  String get howToRule3Body =>
      '3+7, 2+3+5, or 1+1+2+6—even across empty gaps—any sum of 10 scores!';

  @override
  String get howToRule4Title => '4. Chain Combos!';

  @override
  String get howToRule4Body =>
      'Clear quickly in a row to build combos with bouncy animations and chimes.';

  @override
  String get practiceNoLimitBadge => 'UNLIMITED';

  @override
  String get classicTimeBadge => '120s';

  @override
  String scoreUnit(int count) {
    return '$count pts';
  }

  @override
  String comboBanner(int count) {
    return '$count COMBO!';
  }

  @override
  String multiAppleBanner(int count) {
    return '${count}x APPLE!';
  }

  @override
  String get noHintAvailable =>
      'No valid moves left! Try shuffling or starting a new board.';

  @override
  String get deadlockNotice => 'No valid 10-sum moves left!';

  @override
  String get finishNow => 'Finish';

  @override
  String get remainingApples => 'Left';

  @override
  String get rankedClearTitle => 'Ranked Clear!!';

  @override
  String get rankedFailedTitle => 'Clear Failed';

  @override
  String get rankedRemainingTime => 'Time Remaining';

  @override
  String get rankedNotClearedHint =>
      'Clear all 170 apples to submit a Ranked Clear Time!';

  @override
  String get rankedRequiresGameCenterTitle => 'Game Center Sign-In Required';

  @override
  String get rankedRequiresGameCenterBody =>
      'Ranked Mode requires Apple Game Center sign-in so your clear times compete fairly on the global leaderboard.';

  @override
  String get rankedAndroidNotice =>
      'Ranked Mode currently requires Apple Game Center on iOS.\nAndroid global ranked mode is planned for a future update!';

  @override
  String bonusSecondsText(String seconds) {
    return '+${seconds}s';
  }

  @override
  String secondsUnit(String seconds) {
    return '${seconds}s';
  }

  @override
  String get classicTab => 'Classic';

  @override
  String get rankedTab => 'Ranked';

  @override
  String get noRankedScoresYet =>
      'No Ranked clears yet!\nClear all 170 apples to record your remaining time.';

  @override
  String get openClassicLeaderboard => 'Classic Score Leaderboard';

  @override
  String get openRankedLeaderboard => 'Ranked Clear Time Leaderboard';

  @override
  String get pausedTitle => 'Paused';

  @override
  String get pausedMessage => 'Tap Resume whenever you\'re ready to continue.';

  @override
  String get resume => 'Resume';

  @override
  String get playLandscape => 'Play Landscape';

  @override
  String get playLandscapeDesc => 'Classic 17×10 · Classic / Ranked / Practice';

  @override
  String get playPortrait => 'Play Portrait';

  @override
  String get playPortraitDesc => 'Vertical 10×17 · Classic / Ranked / Practice';

  @override
  String get landscapeModeLabel => 'Landscape (17×10)';

  @override
  String get portraitModeLabel => 'Portrait (10×17)';

  @override
  String get back => 'Back';
}
