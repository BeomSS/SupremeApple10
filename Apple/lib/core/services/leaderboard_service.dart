import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../game/models/game_mode.dart';
import '../../game/models/score_record.dart';
import '../constants/game_constants.dart';

/// Status snapshot for Apple Game Center (iOS).
class GameCenterStatus {
  const GameCenterStatus({
    required this.supported,
    required this.authenticated,
    this.displayName,
    this.entitlementMissing = false,
    this.error,
  });

  final bool supported;
  final bool authenticated;
  final String? displayName;
  final bool entitlementMissing;
  final String? error;
}

/// Manages local ranking persistence (Classic & Ranked) and native Apple Game Center.
class LeaderboardService extends ChangeNotifier {
  static const String _keyClassicRecords = 'leaderboard_classic_records_v1';
  static const String _keyRankedRecords = 'leaderboard_ranked_records_v1';
  static const String _keyPracticeBest = 'leaderboard_practice_best_v1';

  static const MethodChannel _channel = MethodChannel(
    GameConstants.gameCenterChannel,
  );

  List<ScoreRecord> _classicRecords = [];
  List<ScoreRecord> _rankedRecords = [];
  int _practiceBest = 0;
  GameCenterStatus _gameCenterStatus = const GameCenterStatus(
    supported: false,
    authenticated: false,
  );

  List<ScoreRecord> get classicRecords => List.unmodifiable(_classicRecords);
  List<ScoreRecord> get rankedRecords => List.unmodifiable(_rankedRecords);
  int get classicBestScore =>
      _classicRecords.isEmpty ? 0 : _classicRecords.first.score;
  int get rankedBestTimeCs =>
      _rankedRecords.isEmpty ? 0 : _rankedRecords.first.remainingTimeCs;
  double get rankedBestSeconds => rankedBestTimeCs / 100.0;
  int get practiceBestScore => _practiceBest;
  GameCenterStatus get gameCenterStatus => _gameCenterStatus;

  bool get isIos => !kIsWeb && Platform.isIOS;

  Future<void> init() async {
    if (isIos) {
      _channel.setMethodCallHandler(_handleNativeCallback);
    }
    await _loadLocalRecords();
  }

  Future<dynamic> _handleNativeCallback(MethodCall call) async {
    if (call.method == 'onAuthChanged' && call.arguments is Map) {
      final raw = Map<String, dynamic>.from(call.arguments as Map);
      _gameCenterStatus = _parseStatus(raw);
      notifyListeners();
    }
  }

  Future<void> _loadLocalRecords() async {
    final prefs = await SharedPreferences.getInstance();
    _classicRecords = _decodeRecords(prefs.getString(_keyClassicRecords))
      ..sort((a, b) {
        final scoreCmp = b.score.compareTo(a.score);
        if (scoreCmp != 0) return scoreCmp;
        return b.playedAt.compareTo(a.playedAt);
      });

    _rankedRecords = _decodeRecords(prefs.getString(_keyRankedRecords))
      ..sort((a, b) {
        final timeCmp = b.remainingTimeCs.compareTo(a.remainingTimeCs);
        if (timeCmp != 0) return timeCmp;
        return b.playedAt.compareTo(a.playedAt);
      });

    _practiceBest = prefs.getInt(_keyPracticeBest) ?? 0;
    notifyListeners();
  }

  List<ScoreRecord> _decodeRecords(String? raw) {
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(ScoreRecord.fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }

  /// Saves a finished session and returns true if it set a new personal best.
  Future<bool> recordGameResult(ScoreRecord record) async {
    final prefs = await SharedPreferences.getInstance();

    if (record.mode == GameMode.practice) {
      final isNewBest = record.score > _practiceBest && record.score > 0;
      if (isNewBest) {
        _practiceBest = record.score;
        await prefs.setInt(_keyPracticeBest, _practiceBest);
        notifyListeners();
      }
      return isNewBest;
    }

    if (record.mode == GameMode.ranked) {
      // Only full board clears (all 170 apples) qualify for Ranked Clear Time!
      if (record.score < GameConstants.totalApples ||
          record.remainingTimeCs <= 0) {
        return false;
      }

      final prevBestCs = rankedBestTimeCs;
      final isNewBest = record.remainingTimeCs > prevBestCs;

      _rankedRecords = [..._rankedRecords, record]
        ..sort((a, b) {
          final timeCmp = b.remainingTimeCs.compareTo(a.remainingTimeCs);
          if (timeCmp != 0) return timeCmp;
          return b.playedAt.compareTo(a.playedAt);
        });
      if (_rankedRecords.length > GameConstants.maxLocalRecords) {
        _rankedRecords = _rankedRecords.sublist(
          0,
          GameConstants.maxLocalRecords,
        );
      }

      await prefs.setString(
        _keyRankedRecords,
        jsonEncode(_rankedRecords.map((r) => r.toJson()).toList()),
      );
      notifyListeners();

      if (isIos) {
        await submitRankedTimeToGameCenter(record.remainingTimeCs);
      }
      return isNewBest;
    }

    // Classic mode
    final prevBest = classicBestScore;
    final isNewBest = record.score > prevBest && record.score > 0;

    if (record.score > 0) {
      _classicRecords = [..._classicRecords, record]
        ..sort((a, b) {
          final scoreCmp = b.score.compareTo(a.score);
          if (scoreCmp != 0) return scoreCmp;
          return b.playedAt.compareTo(a.playedAt);
        });
      if (_classicRecords.length > GameConstants.maxLocalRecords) {
        _classicRecords = _classicRecords.sublist(
          0,
          GameConstants.maxLocalRecords,
        );
      }

      await prefs.setString(
        _keyClassicRecords,
        jsonEncode(_classicRecords.map((r) => r.toJson()).toList()),
      );
      notifyListeners();

      if (isIos) {
        await submitClassicScoreToGameCenter(record.score);
      }
    }

    return isNewBest;
  }

  Future<GameCenterStatus> refreshGameCenterStatus() async {
    if (!isIos) {
      _gameCenterStatus = const GameCenterStatus(
        supported: false,
        authenticated: false,
      );
      return _gameCenterStatus;
    }
    try {
      final res = await _channel
          .invokeMapMethod<String, dynamic>('getStatus')
          .timeout(const Duration(seconds: 3));
      _gameCenterStatus = _parseStatus(res);
    } catch (_) {
      _gameCenterStatus = const GameCenterStatus(
        supported: true,
        authenticated: false,
      );
    }
    notifyListeners();
    return _gameCenterStatus;
  }

  Future<GameCenterStatus> authenticateGameCenter({
    required bool interactive,
  }) async {
    if (!isIos) {
      return _gameCenterStatus;
    }
    try {
      final res = await _channel
          .invokeMapMethod<String, dynamic>(
            'authenticate',
            {'interactive': interactive},
          )
          .timeout(const Duration(seconds: 4));
      _gameCenterStatus = _parseStatus(res);
    } catch (_) {
      _gameCenterStatus = const GameCenterStatus(
        supported: true,
        authenticated: false,
      );
    }
    notifyListeners();
    return _gameCenterStatus;
  }

  Future<bool> submitClassicScoreToGameCenter(int score) async {
    if (!isIos || score <= 0) return false;
    try {
      final ok = await _channel
          .invokeMethod<bool>('submitScore', {
            'leaderboardId': GameConstants.iosClassicLeaderboardId,
            'score': score,
          })
          .timeout(const Duration(seconds: 4));
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> submitRankedTimeToGameCenter(int remainingTimeCs) async {
    if (!isIos || remainingTimeCs <= 0) return false;
    try {
      final ok = await _channel
          .invokeMethod<bool>('submitScore', {
            'leaderboardId': GameConstants.iosRankedLeaderboardId,
            'score': remainingTimeCs,
          })
          .timeout(const Duration(seconds: 4));
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> showGameCenterLeaderboard({
    GameMode mode = GameMode.classic,
  }) async {
    if (!isIos) return false;
    final leaderboardId = mode == GameMode.ranked
        ? GameConstants.iosRankedLeaderboardId
        : GameConstants.iosClassicLeaderboardId;
    try {
      final ok = await _channel
          .invokeMethod<bool>('showLeaderboard', {
            'leaderboardId': leaderboardId,
          })
          .timeout(const Duration(seconds: 5));
      await refreshGameCenterStatus();
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }

  GameCenterStatus _parseStatus(Map<String, dynamic>? map) {
    if (map == null) {
      return const GameCenterStatus(supported: true, authenticated: false);
    }
    return GameCenterStatus(
      supported: map['supported'] as bool? ?? true,
      authenticated: map['authenticated'] as bool? ?? false,
      displayName: map['displayName'] as String?,
      entitlementMissing: map['entitlementMissing'] as bool? ?? false,
      error: map['error'] as String?,
    );
  }
}
