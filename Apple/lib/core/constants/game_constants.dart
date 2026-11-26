/// Core gameplay & platform constants for Apple Game.
class GameConstants {
  const GameConstants._();

  /// Original Fruit Box grid dimensions (Landscape: 17 columns x 10 rows = 170 apples).
  static const int boardCols = 17;
  static const int boardRows = 10;
  static const int totalApples = boardCols * boardRows;

  /// Target sum required to clear selected apples.
  static const int targetSum = 10;

  /// Classic mode duration in seconds (original 2 minutes).
  static const int classicDurationSeconds = 120;

  /// Ranked mode starting duration in seconds (1 minute time-rush with tight bonus time).
  static const int rankedDurationSeconds = 60;

  /// Combo chain window in milliseconds (clearing again within 4s increments combo).
  static const int comboWindowMs = 4000;

  /// Countdown warning threshold in seconds.
  static const int urgentTimeThresholdSeconds = 15;

  /// Tight, skill-based bonus seconds added per clear in Ranked Mode:
  /// - 1st clear: +0.2s
  /// - 2nd consecutive: +0.3s
  /// - 3rd consecutive: +0.4s
  /// - 4th consecutive: +0.5s
  /// - 5th consecutive: +0.6s
  /// - 6th consecutive: +0.7s
  /// - 7th consecutive: +0.8s
  /// - 8th+ consecutive: +1.0s
  static double rankedBonusSeconds(int combo) {
    if (combo >= 8) return 1.0;
    if (combo <= 1) return 0.2;
    return ((combo + 1) / 10.0); // 2->0.3, 3->0.4, 4->0.5, 5->0.6, 6->0.7, 7->0.8
  }

  /// Apple Game Center leaderboard ID for Classic Mode (highest apple score).
  static const String iosClassicLeaderboardId = 'apple_game_classic_high_score';

  /// Apple Game Center leaderboard ID for Ranked Mode
  /// (remaining time in hundredths of a second upon full clear).
  static const String iosRankedLeaderboardId = 'apple_game_ranked_clear_time';

  /// Method channel name shared with native iOS GameKit bridge.
  static const String gameCenterChannel = 'com.applegame.ten/game_center';

  /// Maximum number of local ranking records saved per mode.
  static const int maxLocalRecords = 20;
}
