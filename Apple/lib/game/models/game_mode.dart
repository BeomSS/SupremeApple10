/// Supported gameplay modes.
enum GameMode {
  /// Original 120-second time attack mode with local & Game Center score ranking.
  classic,

  /// Game Center-exclusive 60s time-rush mode with combo bonus seconds;
  /// clearing all 170 apples ranks players by remaining time.
  ranked,

  /// Untimed practice mode with hints, undo, and shuffle support.
  practice,
}
