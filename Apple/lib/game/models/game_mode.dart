import 'package:flutter/services.dart';

import '../../core/constants/game_constants.dart';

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

/// Supported board orientations (identical 170-apple total for fair shared rankings).
enum BoardOrientation {
  /// Original Fruit Box landscape layout (17 columns x 10 rows).
  landscape,

  /// Rotated portrait layout (10 columns x 17 rows).
  portrait,
}

extension BoardOrientationX on BoardOrientation {
  int get cols => this == BoardOrientation.landscape
      ? GameConstants.boardCols
      : GameConstants.boardRows;

  int get rows => this == BoardOrientation.landscape
      ? GameConstants.boardRows
      : GameConstants.boardCols;

  int get totalApples => rows * cols;

  List<DeviceOrientation> get preferredDeviceOrientations =>
      this == BoardOrientation.landscape
          ? const [
              DeviceOrientation.landscapeLeft,
              DeviceOrientation.landscapeRight,
            ]
          : const [
              DeviceOrientation.portraitUp,
            ];

  Future<void> applyDeviceOrientation() {
    return SystemChrome.setPreferredOrientations(preferredDeviceOrientations);
  }

  static Future<void> allowAllOrientations() {
    return SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }
}
