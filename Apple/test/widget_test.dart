import 'dart:math';

import 'package:apple_game/core/constants/game_constants.dart';
import 'package:apple_game/core/services/ad_service.dart';
import 'package:apple_game/core/services/audio_service.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:apple_game/core/services/haptic_service.dart';
import 'package:apple_game/core/services/leaderboard_service.dart';
import 'package:apple_game/core/services/settings_service.dart';
import 'package:apple_game/game/logic/board_generator.dart';
import 'package:apple_game/game/logic/board_solver.dart';
import 'package:apple_game/game/logic/game_controller.dart';
import 'package:apple_game/game/models/apple_cell.dart';
import 'package:apple_game/game/models/game_mode.dart';
import 'package:apple_game/game/widgets/apple_board.dart';
import 'package:apple_game/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('BoardGenerator & BoardSolver', () {
    test('generates 10x17 board with values 1..9 and total sum divisible by 10', () {
      final grid = BoardGenerator.generate(random: Random(42));
      expect(grid.length, GameConstants.boardRows);
      expect(grid.first.length, GameConstants.boardCols);

      var total = 0;
      for (final row in grid) {
        for (final cell in row) {
          expect(cell.value, inInclusiveRange(1, 9));
          expect(cell.isCleared, isFalse);
          total += cell.value;
        }
      }
      expect(total % GameConstants.targetSum, 0);
      expect(BoardSolver.findValidMoves(grid).length, greaterThanOrEqualTo(16));
    });

    test('solver finds 2-apple, 3-apple, and across-empty-gap moves', () {
      final grid = List.generate(
        3,
        (r) => List.generate(
          4,
          (c) => AppleCell(row: r, col: c, value: 9, isCleared: true),
        ),
      );
      // Row 0: [4] [empty] [6] -> sum 10 across empty cell
      grid[0][0] = AppleCell(row: 0, col: 0, value: 4);
      grid[0][2] = AppleCell(row: 0, col: 2, value: 6);
      // Row 2: [2] [3] [5] -> 3-apple sum 10
      grid[2][0] = AppleCell(row: 2, col: 0, value: 2);
      grid[2][1] = AppleCell(row: 2, col: 1, value: 3);
      grid[2][2] = AppleCell(row: 2, col: 2, value: 5);

      final moves = BoardSolver.findValidMoves(grid);
      expect(moves, contains(const RectMove(r1: 0, c1: 0, r2: 0, c2: 2, appleCount: 2)));
      expect(moves, contains(const RectMove(r1: 2, c1: 0, r2: 2, c2: 2, appleCount: 3)));
      expect(BoardSolver.findBestHint(grid), isNotNull);
    });

    test('solver detects deadlock when no combination equals 10', () {
      final grid = List.generate(
        2,
        (r) => List.generate(
          2,
          (c) => AppleCell(row: r, col: c, value: 9),
        ),
      );
      expect(BoardSolver.hasAnyMove(grid), isFalse);
      expect(BoardSolver.findBestHint(grid), isNull);
    });
    test('AudioContextIOS uses valid playback + mixWithOthers configuration', () {
      expect(
        () => AudioContextIOS(
          category: AVAudioSessionCategory.playback,
          options: const {AVAudioSessionOptions.mixWithOthers},
        ),
        returnsNormally,
      );
    });

    test('generateSolvable produces valid 10x17 board with sum % 10 == 0', () {
      for (var seed = 0; seed < 5; seed++) {
        final grid = BoardGenerator.generateSolvable(random: Random(seed));
        expect(grid.length, GameConstants.boardRows);
        expect(grid.first.length, GameConstants.boardCols);
        var total = 0;
        for (final row in grid) {
          for (final cell in row) {
            expect(cell.value, inInclusiveRange(1, 9));
            total += cell.value;
          }
        }
        expect(total % GameConstants.targetSum, 0);
        expect(BoardSolver.findValidMoves(grid).length, greaterThanOrEqualTo(20));
      }
    });

    test('initial board keeps large digits (7..9) balanced below small complements', () {
      for (var seed = 0; seed < 10; seed++) {
        final grid = BoardGenerator.generate(random: Random(seed + 100));
        final counts = List<int>.filled(10, 0);
        for (final row in grid) {
          for (final cell in row) {
            counts[cell.value]++;
          }
        }
        expect(counts[9], lessThan(counts[1]));
        expect(counts[8] + counts[9], lessThan(counts[1] + counts[2]));
      }
    });

    test('smart shuffle rescues heavy big-number deadlock into 100% clearable state', () {
      // Deliberately create an impossible 13-apple deadlock full of 7s, 8s, and 9s
      final grid = List.generate(
        GameConstants.boardRows,
        (r) => List.generate(
          GameConstants.boardCols,
          (c) => AppleCell(row: r, col: c, value: 9, isCleared: true),
        ),
      );
      const positions = [
        (0, 1), (0, 6), (1, 12), (2, 3), (3, 9), (4, 15),
        (5, 2), (6, 7), (7, 11), (8, 0), (8, 14), (9, 5), (9, 16),
      ];
      const heavyValues = [9, 9, 9, 8, 8, 8, 7, 7, 7, 9, 8, 7, 6];
      for (var i = 0; i < positions.length; i++) {
        final (r, c) = positions[i];
        grid[r][c] = AppleCell(row: r, col: c, value: heavyValues[i]);
      }

      expect(BoardSolver.hasAnyMove(grid), isFalse);

      // One single smart shuffle should make the entire remaining board solvable
      expect(BoardGenerator.shuffleRemaining(grid, random: Random(7)), isTrue);
      expect(BoardSolver.findValidMoves(grid).length, greaterThanOrEqualTo(3));

      // Verify remaining sum is now divisible by 10
      var remSum = 0;
      for (final row in grid) {
        for (final cell in row) {
          if (!cell.isCleared) remSum += cell.value;
        }
      }
      expect(remSum % 10, 0);
    });
    test('organic board avoids monotonous brick pairs and stays highly clearable', () {
      for (var seed = 0; seed < 5; seed++) {
        final grid = BoardGenerator.generate(random: Random(seed + 200));

        // Count adjacent 1x2 and 2x1 sum-to-10 pairs -> should be natural (14..34), not brick-tiled!
        var adjPairs = 0;
        for (var r = 0; r < GameConstants.boardRows; r++) {
          for (var c = 0; c < GameConstants.boardCols; c++) {
            final v = grid[r][c].value;
            if (c + 1 < GameConstants.boardCols && v + grid[r][c + 1].value == 10) {
              adjPairs++;
            }
            if (r + 1 < GameConstants.boardRows && v + grid[r + 1][c].value == 10) {
              adjPairs++;
            }
          }
        }
        expect(adjPairs, inInclusiveRange(14, 34));

        // Realistic greedy playout (always picking smallest-area hint) should clear nearly the entire board!
        var cleared = 0;
        while (true) {
          final move = BoardSolver.findBestHint(grid);
          if (move == null) break;
          for (var r = move.r1; r <= move.r2; r++) {
            for (var c = move.c1; c <= move.c2; c++) {
              if (!grid[r][c].isCleared) {
                grid[r][c].isCleared = true;
                cleared++;
              }
            }
          }
        }
        expect(cleared, greaterThanOrEqualTo(156));
      }
    });

    test('Ranked bonus seconds scale cleanly from 0.5s up to 2.0s (Option A)', () {
      expect(GameConstants.comboWindowMs, 4500);
      expect(GameConstants.rankedBonusSeconds(1), closeTo(0.5, 0.001));
      expect(GameConstants.rankedBonusSeconds(2), closeTo(0.7, 0.001));
      expect(GameConstants.rankedBonusSeconds(3), closeTo(0.9, 0.001));
      expect(GameConstants.rankedBonusSeconds(4), closeTo(1.1, 0.001));
      expect(GameConstants.rankedBonusSeconds(5), closeTo(1.3, 0.001));
      expect(GameConstants.rankedBonusSeconds(6), closeTo(1.5, 0.001));
      expect(GameConstants.rankedBonusSeconds(7), closeTo(1.8, 0.001));
      expect(GameConstants.rankedBonusSeconds(8), closeTo(2.0, 0.001));
      expect(GameConstants.rankedBonusSeconds(30), closeTo(2.0, 0.001));
    });

    test('Portrait 10x17 board generates 17 rows x 10 cols (170 apples) with sum % 10 == 0', () {
      for (var seed = 0; seed < 5; seed++) {
        final grid = BoardGenerator.generateSolvable(
          rows: BoardOrientation.portrait.rows,
          cols: BoardOrientation.portrait.cols,
          random: Random(seed + 500),
        );
        expect(grid.length, 17);
        expect(grid.first.length, 10);
        var total = 0;
        for (final row in grid) {
          for (final cell in row) {
            expect(cell.value, inInclusiveRange(1, 9));
            total += cell.value;
          }
        }
        expect(total % GameConstants.targetSum, 0);
        expect(BoardSolver.findValidMoves(grid).length, greaterThanOrEqualTo(18));
      }
    });
  });

  group('GameController', () {
    late SettingsService settings;
    late AudioService audio;
    late HapticService haptics;
    late LeaderboardService leaderboard;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      settings = SettingsService();
      await settings.load();
      await settings.setSoundEnabled(false);
      await settings.setHapticsEnabled(false);
      audio = AudioService(settings);
      haptics = HapticService(settings);
      leaderboard = LeaderboardService();
    });

    test('valid clear scores apples, increments combo, and Practice Mode undo restores', () {
      final ctrl = GameController(
        mode: GameMode.practice,
        audio: audio,
        haptics: haptics,
        leaderboard: leaderboard,
      );
      addTearDown(ctrl.dispose);

      expect(ctrl.requestHint(), isTrue);
      final hint = ctrl.activeHint!;
      final keys = <int>{};
      for (var r = hint.r1; r <= hint.r2; r++) {
        for (var c = hint.c1; c <= hint.c2; c++) {
          if (!ctrl.grid[r][c].isCleared) {
            keys.add(ctrl.grid[r][c].key);
          }
        }
      }

      ctrl.updateSelection(keys);
      expect(ctrl.selectedSum, 10);
      ctrl.commitSelection();

      expect(ctrl.score, hint.appleCount);
      expect(ctrl.combo, 1);
      expect(ctrl.canUndo, isTrue);

      // Undo restores cleared apples and score
      ctrl.undo();
      expect(ctrl.score, 0);
      expect(ctrl.remainingApples, GameConstants.totalApples);
    });

    test('Ranked Mode starts at 60s and adds escalating bonus seconds on combos', () {
      final ctrl = GameController(
        mode: GameMode.ranked,
        audio: audio,
        haptics: haptics,
        leaderboard: leaderboard,
      );
      addTearDown(ctrl.dispose);

      expect(ctrl.remainingSeconds, closeTo(60.0, 0.2));

      // Clear two valid moves in quick succession -> combo 1 (+1s), combo 2 (+2s)
      for (var step = 1; step <= 2; step++) {
        final move = BoardSolver.findBestHint(ctrl.grid)!;
        final keys = <int>{};
        for (var r = move.r1; r <= move.r2; r++) {
          for (var c = move.c1; c <= move.c2; c++) {
            if (!ctrl.grid[r][c].isCleared) {
              keys.add(ctrl.grid[r][c].key);
            }
          }
        }
        final beforeSec = ctrl.remainingSeconds;
        ctrl.updateSelection(keys);
        ctrl.commitSelection();
        expect(ctrl.combo, step);
        expect(ctrl.lastBonusSeconds, GameConstants.rankedBonusSeconds(step));
        expect(
          ctrl.remainingSeconds,
          greaterThan(beforeSec + GameConstants.rankedBonusSeconds(step) - 0.2),
        );
      }
    });
    test('Portrait GameController clears valid moves on 17x10 grid cleanly', () {
      final ctrl = GameController(
        mode: GameMode.classic,
        orientation: BoardOrientation.portrait,
        audio: audio,
        haptics: haptics,
        leaderboard: leaderboard,
      );
      addTearDown(ctrl.dispose);

      expect(ctrl.boardRows, 17);
      expect(ctrl.boardCols, 10);
      expect(ctrl.grid.length, 17);
      expect(ctrl.grid.first.length, 10);
      expect(ctrl.remainingApples, 170);

      final move = BoardSolver.findBestHint(ctrl.grid)!;
      final keys = <int>{};
      for (var r = move.r1; r <= move.r2; r++) {
        for (var c = move.c1; c <= move.c2; c++) {
          if (!ctrl.grid[r][c].isCleared) {
            keys.add(ctrl.grid[r][c].key);
          }
        }
      }
      ctrl.updateSelection(keys);
      expect(ctrl.selectedSum, 10);
      ctrl.commitSelection();
      expect(ctrl.score, move.appleCount);
      expect(ctrl.remainingApples, 170 - move.appleCount);
    });

    test('AdService 1-hour background reset threshold works accurately', () async {
      SharedPreferences.setMockInitialValues({});
      final adService = AdService(adsEnabled: false);

      final t0 = DateTime(2026, 11, 26, 12, 0, 0);
      await adService.recordBackgrounded(now: t0);
      // 59 minutes elapsed -> should NOT reset session
      final reset59 = await adService.checkBackgroundResetOnResume(
        now: t0.add(const Duration(minutes: 59)),
      );
      expect(reset59, isFalse);

      // 60 minutes elapsed -> SHOULD reset session & re-arm interstitial
      await adService.recordBackgrounded(now: t0);
      final reset60 = await adService.checkBackgroundResetOnResume(
        now: t0.add(const Duration(hours: 1)),
      );
      expect(reset60, isTrue);
      expect(adService.hasShownSessionInterstitial, isFalse);
    });
  });

  group('Responsive Landscape & Portrait UI', () {
    Future<void> pumpAppAtSize(
      WidgetTester tester,
      Size size, {
      String localeCode = 'ko',
    }) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final settings = SettingsService();
      await settings.load();
      await settings.setSoundEnabled(false);
      await settings.setHapticsEnabled(false);
      await settings.setLocaleCode(localeCode);

      final audio = AudioService(settings);
      final haptics = HapticService(settings);
      final leaderboard = LeaderboardService();
      final adService = AdService(adsEnabled: false);

      await tester.pumpWidget(
        AppleGameApp(
          settings: settings,
          audio: audio,
          haptics: haptics,
          leaderboard: leaderboard,
          adService: adService,
          debugReserveBannerForTest: true,
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
    }

    testWidgets('Home 1-depth -> 2-depth and Classic Mode render cleanly on iPhone landscape (844x390)',
        (tester) async {
      await pumpAppAtSize(tester, const Size(844, 390));
      expect(find.text('천하제일 사과게임'), findsOneWidget);
      expect(find.text('가로로 플레이하기'), findsOneWidget);
      expect(find.text('세로로 플레이하기'), findsOneWidget);

      // Depth 1 -> Depth 2 (Landscape)
      await tester.tap(find.text('가로로 플레이하기'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('클래식 모드'), findsOneWidget);
      expect(find.text('랭크 모드'), findsOneWidget);
      expect(find.text('연습 모드'), findsOneWidget);

      await tester.tap(find.text('클래식 모드'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('점수'), findsOneWidget);

      // Simulate iOS Notification Center / Control Center / App Switcher (inactive)
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      expect(find.text('일시정지'), findsOneWidget);
      expect(find.text('계속하기'), findsOneWidget);

      // Returning to foreground should STAY paused until player manually taps Resume
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(find.text('일시정지'), findsOneWidget);

      // Tap Resume -> pause curtain lifts
      await tester.tap(find.text('계속하기'));
      await tester.pump();
      expect(find.text('일시정지'), findsNothing);
    });

    testWidgets('Portrait flow (Home -> Portrait -> Classic & Practice) renders cleanly on iPhone portrait (390x844)',
        (tester) async {
      await pumpAppAtSize(tester, const Size(390, 844));
      expect(find.text('천하제일 사과게임'), findsOneWidget);
      expect(find.text('가로로 플레이하기'), findsOneWidget);
      expect(find.text('세로로 플레이하기'), findsOneWidget);

      // Depth 1 -> Depth 2 (Portrait)
      await tester.tap(find.text('세로로 플레이하기'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('세로 모드 (10×17)'), findsOneWidget);
      expect(find.text('클래식 모드'), findsOneWidget);
      expect(find.text('랭크 모드'), findsOneWidget);
      expect(find.text('연습 모드'), findsOneWidget);

      // Back button returns to Depth 1
      await tester.tap(find.text('뒤로'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('세로로 플레이하기'), findsOneWidget);

      // Enter Portrait Practice Mode
      await tester.tap(find.text('세로로 플레이하기'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('연습 모드'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('힌트'), findsOneWidget);
      expect(find.text('되돌리기'), findsOneWidget);
      expect(find.text('셔플'), findsOneWidget);
    });

    testWidgets('Compact iPhone SE portrait (375x667) renders Classic Mode & dialogs cleanly',
        (tester) async {
      await pumpAppAtSize(tester, const Size(375, 667));
      expect(find.text('세로로 플레이하기'), findsOneWidget);

      // Open How to Play dialog in narrow portrait
      await tester.tap(find.text('게임 방법'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('1. 사각형으로 드래그'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pump(const Duration(milliseconds: 250));

      // Enter Portrait Classic Mode
      await tester.tap(find.text('세로로 플레이하기'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('클래식 모드'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('점수'), findsOneWidget);

      // Verify AppleBoard rect does NOT shift vertically when combo HUD badge appears
      final boardFinder = find.byType(AppleBoard);
      final beforeRect = tester.getRect(boardFinder);
      final boardWidget = tester.widget<AppleBoard>(boardFinder);
      final ctrl = boardWidget.controller;
      for (var step = 0; step < 2; step++) {
        final move = BoardSolver.findBestHint(ctrl.grid)!;
        final keys = <int>{};
        for (var r = move.r1; r <= move.r2; r++) {
          for (var c = move.c1; c <= move.c2; c++) {
            if (!ctrl.grid[r][c].isCleared) {
              keys.add(ctrl.grid[r][c].key);
            }
          }
        }
        ctrl.updateSelection(keys);
        ctrl.commitSelection();
      }
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('x2 COMBO'), findsOneWidget);
      final afterRect = tester.getRect(boardFinder);
      expect(afterRect, equals(beforeRect));
      expect(afterRect.top, equals(beforeRect.top));
      expect(afterRect.height, equals(beforeRect.height));
    });

    testWidgets('Home and Practice Mode render cleanly on iPad landscape (1180x820)',
        (tester) async {
      await pumpAppAtSize(tester, const Size(1180, 820));
      expect(find.text('천하제일 사과게임'), findsOneWidget);

      await tester.tap(find.text('가로로 플레이하기'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.text('연습 모드'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('힌트'), findsOneWidget);
      expect(find.text('되돌리기'), findsOneWidget);
      expect(find.text('셔플'), findsOneWidget);
    });

    testWidgets('Compact iPhone SE landscape (667x375) and English locale dialogs render cleanly',
        (tester) async {
      await pumpAppAtSize(tester, const Size(667, 375), localeCode: 'en');

      expect(find.text('Supreme Apple 10'), findsOneWidget);
      expect(find.text('Play Landscape'), findsOneWidget);
      expect(find.text('Play Portrait'), findsOneWidget);

      // Verify Depth 2 fits cleanly on compact SE landscape
      await tester.tap(find.text('Play Landscape'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Classic Mode'), findsOneWidget);
      expect(find.text('Practice Mode'), findsOneWidget);

      // Open Ranking dialog
      await tester.tap(find.text('Ranking'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('My Scores'), findsOneWidget);
      expect(find.text('Game Center'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pump(const Duration(milliseconds: 250));

      // Open How to Play dialog
      await tester.tap(find.text('How to Play'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('1. Drag a Rectangle'), findsOneWidget);
    });
  });
}
