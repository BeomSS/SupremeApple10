import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/constants/game_constants.dart';
import '../../core/services/audio_service.dart';
import '../../core/services/haptic_service.dart';
import '../../core/services/leaderboard_service.dart';
import '../models/apple_cell.dart';
import '../models/game_mode.dart';
import '../models/score_record.dart';
import 'board_generator.dart';
import 'board_solver.dart';

/// Reason why a game session ended.
enum GameEndReason {
  timeUp,
  perfectClear,
  noMoreMoves,
  practiceFinished,
}

/// Snapshot of a cleared move for Practice Mode undo and visual effects.
class ClearEvent {
  const ClearEvent({
    required this.cells,
    required this.combo,
    required this.applesCleared,
    this.bonusSeconds = 0.0,
  });

  final List<AppleCell> cells;
  final int combo;
  final int applesCleared;
  final double bonusSeconds;
}

/// Core state manager for Classic, Ranked, and Practice gameplay.
class GameController extends ChangeNotifier {
  GameController({
    required this.mode,
    this.orientation = BoardOrientation.landscape,
    required this._audio,
    required this._haptics,
    required this._leaderboard,
  }) {
    _startNewBoard(playStartSfx: false);
  }

  final GameMode mode;
  final BoardOrientation orientation;
  final AudioService _audio;
  final HapticService _haptics;
  final LeaderboardService _leaderboard;

  int get boardRows => orientation.rows;
  int get boardCols => orientation.cols;

  late List<List<AppleCell>> _grid;
  final List<List<AppleCell>> _undoStack = [];

  int _score = 0;
  int _combo = 0;
  int _maxCombo = 0;
  int _multiClears = 0;
  int _availableMoveCount = 0;
  int _remainingApples = GameConstants.totalApples;

  double _remainingSeconds = GameConstants.classicDurationSeconds.toDouble();
  int _lastTickSecond = GameConstants.classicDurationSeconds;
  double _lastBonusSeconds = 0.0;
  int _bonusFlashRevision = 0;
  DateTime? _lastClearTime;
  int _pausedComboElapsedMs = 0;
  double _comboRemainingFraction = 0.0;

  bool _isPaused = false;
  bool _isGameOver = false;
  bool _isNewBest = false;
  GameEndReason? _endReason;

  // Selection state during drag
  final Set<int> _selectedKeys = {};
  int _selectedSum = 0;

  // Brief shake keys on invalid release
  final Set<int> _invalidShakeKeys = {};
  Timer? _shakeTimer;

  // Active Practice Mode hint
  RectMove? _activeHint;

  // Latest clear event for board particle/combo animations
  ClearEvent? _lastClearEvent;
  int _clearEventRevision = 0;

  Timer? _loopTimer;
  bool _disposed = false;

  int get _initialDurationSeconds => mode == GameMode.ranked
      ? GameConstants.rankedDurationSeconds
      : GameConstants.classicDurationSeconds;

  bool get isTimedMode => mode == GameMode.classic || mode == GameMode.ranked;

  // Public getters
  List<List<AppleCell>> get grid => _grid;
  int get score => _score;
  int get combo => _combo;
  int get maxCombo => _maxCombo;
  int get multiClears => _multiClears;
  int get availableMoveCount => _availableMoveCount;
  int get remainingApples => _remainingApples;
  double get remainingSeconds => _remainingSeconds;
  int get remainingTimeCs => (_remainingSeconds * 100).round();
  double get lastBonusSeconds => _lastBonusSeconds;
  int get bonusFlashRevision => _bonusFlashRevision;
  double get timeFraction =>
      (_remainingSeconds / _initialDurationSeconds).clamp(0.0, 1.0);
  bool get isOvertimeBonus =>
      mode == GameMode.ranked && _remainingSeconds > _initialDurationSeconds;
  double get comboRemainingFraction => _comboRemainingFraction;
  bool get isPaused => _isPaused;
  bool get isGameOver => _isGameOver;
  bool get isNewBest => _isNewBest;
  GameEndReason? get endReason => _endReason;
  bool get isDeadlocked =>
      !_isGameOver && _remainingApples > 0 && _availableMoveCount == 0;
  bool get isUrgentTime =>
      isTimedMode &&
      !_isGameOver &&
      _remainingSeconds <= GameConstants.urgentTimeThresholdSeconds;

  Set<int> get selectedKeys => _selectedKeys;
  int get selectedSum => _selectedSum;
  Set<int> get invalidShakeKeys => _invalidShakeKeys;
  RectMove? get activeHint => _activeHint;
  bool get canUndo =>
      mode == GameMode.practice && _undoStack.isNotEmpty && !_isGameOver;
  bool get canShuffle =>
      mode == GameMode.practice && _remainingApples >= 2 && !_isGameOver;

  ClearEvent? get lastClearEvent => _lastClearEvent;
  int get clearEventRevision => _clearEventRevision;

  void startGame() {
    _startNewBoard(playStartSfx: true);
  }

  void _startNewBoard({required bool playStartSfx}) {
    _loopTimer?.cancel();
    _shakeTimer?.cancel();

    _grid = mode == GameMode.ranked
        ? BoardGenerator.generateSolvable(rows: boardRows, cols: boardCols)
        : BoardGenerator.generate(rows: boardRows, cols: boardCols);
    _undoStack.clear();
    _score = 0;
    _combo = 0;
    _maxCombo = 0;
    _multiClears = 0;
    _remainingApples = orientation.totalApples;
    _remainingSeconds = _initialDurationSeconds.toDouble();
    _lastTickSecond = _initialDurationSeconds;
    _lastBonusSeconds = 0.0;
    _lastClearTime = null;
    _pausedComboElapsedMs = 0;
    _comboRemainingFraction = 0.0;
    _isPaused = false;
    _isGameOver = false;
    _isNewBest = false;
    _endReason = null;
    _selectedKeys.clear();
    _selectedSum = 0;
    _invalidShakeKeys.clear();
    _activeHint = null;
    _lastClearEvent = null;

    _recomputeAvailableMoves();

    if (playStartSfx) {
      _audio.playStart();
    }

    _startLoopTimer();
    notifyListeners();
  }

  /// Pauses countdown & combo timers and cancels any active drag selection.
  void pause() {
    if (_isPaused || _isGameOver) return;
    _isPaused = true;
    _loopTimer?.cancel();
    if (_combo > 0 && _lastClearTime != null) {
      _pausedComboElapsedMs =
          DateTime.now().difference(_lastClearTime!).inMilliseconds;
    } else {
      _pausedComboElapsedMs = 0;
    }
    _selectedKeys.clear();
    _selectedSum = 0;
    notifyListeners();
  }

  /// Resumes countdown & combo timers cleanly after user explicitly unpauses.
  void resume() {
    if (!_isPaused || _isGameOver) return;
    _isPaused = false;
    if (_combo > 0) {
      _lastClearTime = DateTime.now().subtract(
        Duration(milliseconds: _pausedComboElapsedMs),
      );
    }
    _startLoopTimer();
    notifyListeners();
  }

  void _startLoopTimer() {
    _loopTimer?.cancel();
    const tickMs = 50;
    _loopTimer = Timer.periodic(const Duration(milliseconds: tickMs), (_) {
      if (_disposed || _isGameOver || _isPaused) return;

      var shouldNotify = false;

      // Update combo decay gauge
      if (_combo > 0 && _lastClearTime != null) {
        final elapsed = DateTime.now().difference(_lastClearTime!).inMilliseconds;
        if (elapsed >= GameConstants.comboWindowMs) {
          _combo = 0;
          _comboRemainingFraction = 0.0;
          shouldNotify = true;
        } else {
          _comboRemainingFraction =
              1.0 - (elapsed / GameConstants.comboWindowMs);
          shouldNotify = true;
        }
      }

      // Update countdown in Classic & Ranked modes
      if (isTimedMode) {
        _remainingSeconds = (_remainingSeconds - tickMs / 1000.0).clamp(
          0.0,
          999.99,
        );
        final wholeSecond = _remainingSeconds.ceil();
        if (wholeSecond != _lastTickSecond) {
          _lastTickSecond = wholeSecond;
          if (wholeSecond > 0 && wholeSecond <= 10) {
            _audio.playTick();
          }
        }
        shouldNotify = true;

        if (_remainingSeconds <= 0.0) {
          _finishGame(GameEndReason.timeUp);
          return;
        }
      }

      if (shouldNotify) {
        notifyListeners();
      }
    });
  }

  /// Updates currently selected apple keys during a drag gesture.
  void updateSelection(Set<int> newKeys) {
    if (_isGameOver || _isPaused) return;
    if (setEquals(_selectedKeys, newKeys)) return;

    final grew = newKeys.length > _selectedKeys.length;
    _selectedKeys
      ..clear()
      ..addAll(newKeys);

    var sum = 0;
    for (final key in _selectedKeys) {
      final r = key ~/ 100;
      final c = key % 100;
      final cell = _grid[r][c];
      if (!cell.isCleared) {
        sum += cell.value;
      }
    }
    _selectedSum = sum;

    if (grew) {
      _haptics.onSelectTick();
      _audio.playSelect();
    }
    notifyListeners();
  }

  /// Commits the current drag selection on pointer up.
  void commitSelection() {
    if (_isGameOver || _isPaused) return;
    if (_selectedKeys.isEmpty) return;

    final selectedCells = <AppleCell>[];
    var sum = 0;
    for (final key in _selectedKeys) {
      final r = key ~/ 100;
      final c = key % 100;
      final cell = _grid[r][c];
      if (!cell.isCleared) {
        selectedCells.add(cell);
        sum += cell.value;
      }
    }

    _selectedKeys.clear();
    _selectedSum = 0;

    if (selectedCells.isEmpty) {
      notifyListeners();
      return;
    }

    if (sum == GameConstants.targetSum && selectedCells.length >= 2) {
      _applyValidClear(selectedCells);
    } else if (selectedCells.length >= 2 || sum > GameConstants.targetSum) {
      _audio.playFail();
      _haptics.onClearFail();
      _invalidShakeKeys
        ..clear()
        ..addAll(selectedCells.map((c) => c.key));
      _shakeTimer?.cancel();
      _shakeTimer = Timer(const Duration(milliseconds: 260), () {
        if (_disposed) return;
        _invalidShakeKeys.clear();
        notifyListeners();
      });
      notifyListeners();
    } else {
      notifyListeners();
    }
  }

  void cancelSelection() {
    if (_selectedKeys.isEmpty) return;
    _selectedKeys.clear();
    _selectedSum = 0;
    notifyListeners();
  }

  void _applyValidClear(List<AppleCell> clearedCells) {
    if (mode == GameMode.practice) {
      _undoStack.add(clearedCells.map((c) => c.copy()).toList());
    }

    for (final cell in clearedCells) {
      cell.isCleared = true;
    }

    final count = clearedCells.length;
    _score += count;
    _remainingApples -= count;
    if (count >= 3) {
      _multiClears += 1;
    }

    // Update combo chain
    final now = DateTime.now();
    if (_lastClearTime != null &&
        now.difference(_lastClearTime!).inMilliseconds <=
            GameConstants.comboWindowMs) {
      _combo += 1;
    } else {
      _combo = 1;
    }
    _lastClearTime = now;
    _comboRemainingFraction = 1.0;
    if (_combo > _maxCombo) {
      _maxCombo = _combo;
    }

    // Ranked mode: add tight combo-scaled bonus seconds on every clear
    var bonusSeconds = 0.0;
    if (mode == GameMode.ranked) {
      bonusSeconds = GameConstants.rankedBonusSeconds(_combo);
      _remainingSeconds = (_remainingSeconds + bonusSeconds).clamp(0.0, 999.99);
      _lastBonusSeconds = bonusSeconds;
      _bonusFlashRevision += 1;
    }

    // Clear hint after any successful move
    _activeHint = null;

    // Emit visual clear event
    _lastClearEvent = ClearEvent(
      cells: clearedCells.map((c) => c.copy()).toList(),
      combo: _combo,
      applesCleared: count,
      bonusSeconds: bonusSeconds,
    );
    _clearEventRevision += 1;

    _audio.playPop(_combo);
    _haptics.onClearSuccess(applesCleared: count, combo: _combo);

    _recomputeAvailableMoves();

    if (_remainingApples == 0) {
      _finishGame(GameEndReason.perfectClear);
      return;
    }

    notifyListeners();
  }

  /// Practice Mode: highlight an easy sum-to-10 move.
  bool requestHint() {
    if (mode != GameMode.practice || _isGameOver) return false;
    final hint = BoardSolver.findBestHint(_grid);
    if (hint == null) {
      _audio.playFail();
      return false;
    }
    _activeHint = hint;
    _audio.playHint();
    _haptics.onButtonTap();
    notifyListeners();
    return true;
  }

  /// Practice Mode: undo the last cleared move.
  void undo() {
    if (!canUndo) return;
    final last = _undoStack.removeLast();
    for (final snapshot in last) {
      final cell = _grid[snapshot.row][snapshot.col];
      cell.isCleared = false;
      cell.value = snapshot.value;
    }
    _score = (_score - last.length).clamp(0, GameConstants.totalApples);
    _remainingApples += last.length;
    if (last.length >= 3 && _multiClears > 0) {
      _multiClears -= 1;
    }
    _combo = 0;
    _comboRemainingFraction = 0.0;
    _activeHint = null;
    _audio.playButton();
    _haptics.onButtonTap();
    _recomputeAvailableMoves();
    notifyListeners();
  }

  /// Practice Mode: shuffle remaining uncleared apples.
  void shuffleRemaining() {
    if (!canShuffle) return;
    BoardGenerator.shuffleRemaining(_grid);
    _activeHint = null;
    _combo = 0;
    _comboRemainingFraction = 0.0;
    _audio.playStart();
    _haptics.onButtonTap();
    _recomputeAvailableMoves();
    notifyListeners();
  }

  /// Finishes the current game manually (deadlock finish or Finish button in Practice).
  void finishEarly() {
    if (_isGameOver) return;
    if (mode == GameMode.practice) {
      _finishGame(GameEndReason.practiceFinished);
    } else {
      _finishGame(GameEndReason.noMoreMoves);
    }
  }

  Future<void> _finishGame(GameEndReason reason) async {
    if (_isGameOver) return;
    _isGameOver = true;
    _endReason = reason;
    _loopTimer?.cancel();
    _selectedKeys.clear();
    _selectedSum = 0;
    _activeHint = null;

    _audio.playGameOver();
    _haptics.onGameOver();
    notifyListeners();

    final record = ScoreRecord(
      score: _score,
      maxCombo: _maxCombo,
      multiClears: _multiClears,
      mode: mode,
      playedAt: DateTime.now(),
      remainingTimeCs: mode == GameMode.ranked &&
              reason == GameEndReason.perfectClear
          ? remainingTimeCs
          : 0,
    );
    final isNewBest = await _leaderboard.recordGameResult(record);
    if (!_disposed) {
      _isNewBest = isNewBest;
      notifyListeners();
    }
  }

  void _recomputeAvailableMoves() {
    _availableMoveCount = BoardSolver.findValidMoves(_grid).length;
  }

  @override
  void dispose() {
    _disposed = true;
    _loopTimer?.cancel();
    _shakeTimer?.cancel();
    super.dispose();
  }
}
