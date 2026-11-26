import 'game_mode.dart';

/// Persisted record of a completed game session.
class ScoreRecord {
  const ScoreRecord({
    required this.score,
    required this.maxCombo,
    required this.multiClears,
    required this.mode,
    required this.playedAt,
    this.remainingTimeCs = 0,
  });

  /// Number of apples cleared (Classic/Practice score, or 170 for Ranked clear).
  final int score;
  final int maxCombo;
  final int multiClears;
  final GameMode mode;
  final DateTime playedAt;

  /// Remaining time in centiseconds (1/100s) upon clearing Ranked Mode.
  /// Matches Apple Game Center's "Elapsed Time - Hundredths of a Second" unit.
  final int remainingTimeCs;

  double get remainingSeconds => remainingTimeCs / 100.0;

  Map<String, dynamic> toJson() => {
    'score': score,
    'maxCombo': maxCombo,
    'multiClears': multiClears,
    'mode': mode.name,
    'playedAt': playedAt.toIso8601String(),
    'remainingTimeCs': remainingTimeCs,
  };

  factory ScoreRecord.fromJson(Map<String, dynamic> json) {
    final modeStr = json['mode'] as String?;
    final parsedMode = switch (modeStr) {
      'ranked' => GameMode.ranked,
      'practice' => GameMode.practice,
      _ => GameMode.classic,
    };
    return ScoreRecord(
      score: (json['score'] as num?)?.toInt() ?? 0,
      maxCombo: (json['maxCombo'] as num?)?.toInt() ?? 0,
      multiClears: (json['multiClears'] as num?)?.toInt() ?? 0,
      mode: parsedMode,
      playedAt: DateTime.tryParse(json['playedAt'] as String? ?? '') ??
          DateTime.now(),
      remainingTimeCs: (json['remainingTimeCs'] as num?)?.toInt() ?? 0,
    );
  }
}
