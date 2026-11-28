import 'dart:math';

import '../../core/constants/game_constants.dart';
import '../models/apple_cell.dart';
import 'board_solver.dart';

/// Generates organic, non-monotonous, 100%-clearable 17x10 Apple Game boards
/// using Forward-Gap Carving + Independent Playout Quality Selection.
///
/// How Forward-Gap Carving works:
/// 1. Starts with all 170 cells marked as "still on board" (`unassigned`).
/// 2. Repeatedly picks a random anchor cell and carves an obstacle-free
///    2-, 3-, or 4-cell rectangle (crossing over already-carved empty gaps!)
///    until all 170 cells are assigned sum-to-10 tuples.
///    - Because ~70% of groups span across earlier empty gaps rather than
///      rigidly tiling side-by-side dominoes, the board looks and plays
///      100% organically with zero repetitive "[2][2][3][3]" brick stripes.
///    - By construction, the carving sequence is a guaranteed 170/170 clear path.
/// 3. Samples multiple organic carved boards, enforces natural adjacent-pair
///    density (not too barren, not trivially packed), and selects the board
///    with the highest independent casual-play clear rate.
class BoardGenerator {
  const BoardGenerator._();

  static const List<List<int>> _weightedPairs = [
    [1, 9],
    [2, 8],
    [2, 8],
    [3, 7],
    [3, 7],
    [4, 6],
    [4, 6],
    [4, 6],
    [5, 5],
    [5, 5],
  ];

  static const List<List<int>> _weightedTriples = [
    [1, 1, 8],
    [1, 2, 7],
    [1, 2, 7],
    [1, 3, 6],
    [1, 3, 6],
    [1, 4, 5],
    [1, 4, 5],
    [2, 2, 6],
    [2, 3, 5],
    [2, 3, 5],
    [2, 4, 4],
    [3, 3, 4],
  ];

  static const List<List<int>> _weightedQuads = [
    [1, 1, 2, 6],
    [1, 1, 3, 5],
    [1, 1, 4, 4],
    [1, 2, 2, 5],
    [1, 2, 3, 4],
    [1, 2, 3, 4],
    [1, 3, 3, 3],
    [2, 2, 2, 4],
    [2, 2, 3, 3],
  ];

  /// Generates an organic, non-monotonous, 100%-clearable board (10x17 or 17x10).
  static List<List<AppleCell>> generate({
    int rows = GameConstants.boardRows,
    int cols = GameConstants.boardCols,
    Random? random,
  }) {
    return generateSolvable(rows: rows, cols: cols, random: random);
  }

  /// Generates a 100%-clearable organic board via Forward-Gap Carving and picks
  /// the most playable candidate under an independent casual greedy playout.
  static List<List<AppleCell>> generateSolvable({
    int rows = GameConstants.boardRows,
    int cols = GameConstants.boardCols,
    Random? random,
  }) {
    final rng = random ?? Random();

    List<int>? bestValues;
    var bestScore = -1;

    for (var attempt = 0; attempt < 24; attempt++) {
      final candidate = _carveOrganicSolvableBoard(rng, rows: rows, cols: cols);
      final adjPairs = _countAdjacentPairs(candidate, rows: rows, cols: cols);

      // Avoid both barren boards and overly easy brick-packed boards
      if (adjPairs < 14 || adjPairs > 34) {
        continue;
      }
      if (!_hasHealthyDigitBalance(candidate)) {
        continue;
      }

      final casualCleared = _simulateCasualPlayout(
        candidate,
        rows: rows,
        cols: cols,
      );
      if (casualCleared > bestScore) {
        bestScore = casualCleared;
        bestValues = candidate;
        if (casualCleared >= (rows * cols) - 4) {
          break;
        }
      }
    }

    final finalValues =
        bestValues ?? _carveOrganicSolvableBoard(rng, rows: rows, cols: cols);
    return _buildGrid(finalValues, rows: rows, cols: cols);
  }

  /// Carves 170 cells in forward clear order: each carved group is a valid
  /// obstacle-free drag rectangle over the remaining (uncarved) cells, creating
  /// rich cross-gap combinations rather than monotonous adjacent domino stripes.
  static List<int> _carveOrganicSolvableBoard(
    Random rng, {
    required int rows,
    required int cols,
  }) {
    final total = rows * cols;
    final values = List<int>.filled(total, 5);
    final active = List<bool>.filled(total, true);
    final remaining = List<int>.generate(total, (i) => i);

    int countActiveInRect(int r1, int c1, int r2, int c2) {
      var cnt = 0;
      for (var r = r1; r <= r2; r++) {
        final off = r * cols;
        for (var c = c1; c <= c2; c++) {
          if (active[off + c]) cnt++;
        }
      }
      return cnt;
    }

    while (remaining.isNotEmpty) {
      final remCount = remaining.length;

      // Exact endgame handling so we never leave 1 cell stranded
      if (remCount == 2 || remCount == 3) {
        _assignSum10Group(values, remaining, rng);
        for (final idx in remaining) {
          active[idx] = false;
        }
        remaining.clear();
        break;
      }

      // Pick a random anchor among remaining cells
      final anchorPos = rng.nextInt(remCount);
      final anchor = remaining[anchorPos];
      final ar = anchor ~/ cols;
      final ac = anchor % cols;

      // Find nearest few remaining neighbors to anchor (Manhattan distance)
      final neighbors = <(int idx, int dist)>[];
      for (final idx in remaining) {
        if (idx == anchor) continue;
        final d = (idx ~/ cols - ar).abs() + (idx % cols - ac).abs();
        neighbors.add((idx, d));
      }
      neighbors.sort((a, b) => a.$2.compareTo(b.$2));
      final topK = neighbors.take(min(7, neighbors.length)).toList();

      // Decide preferred group size: favor 3- and 4-cell moves early while board
      // is dense (so we don't spam adjacent 2-cell domino pairs), then mix 2/3/4
      // as gaps open up for organic cross-gap pairs.
      final canUse3 = remCount != 4;
      final canUse4 = remCount != 5;
      final roll = rng.nextInt(100);
      final targetSize = remCount > 130
          ? (roll < 22 ? 2 : (roll < 72 ? 3 : 4))
          : (roll < 44 ? 2 : (roll < 82 ? 3 : 4));

      List<int>? chosenGroup;

      if (targetSize == 4 && canUse4 && topK.length >= 3) {
        chosenGroup = _findCleanSubset(
          anchor: anchor,
          candidates: topK,
          size: 4,
          cols: cols,
          countActiveInRect: countActiveInRect,
          rng: rng,
        );
      }
      if (chosenGroup == null &&
          targetSize >= 3 &&
          canUse3 &&
          topK.length >= 2) {
        chosenGroup = _findCleanSubset(
          anchor: anchor,
          candidates: topK,
          size: 3,
          cols: cols,
          countActiveInRect: countActiveInRect,
          rng: rng,
        );
      }

      // For 2-cell groups, prefer a clean non-adjacent cross-gap pair (dist >= 2)
      // whenever available so pairs aren't repetitively lined up side-by-side!
      if (chosenGroup == null) {
        final crossGapPairs = <int>[];
        for (final (other, dist) in topK) {
          if (dist < 2) continue;
          final r1 = min(ar, other ~/ cols);
          final r2 = max(ar, other ~/ cols);
          final c1 = min(ac, other % cols);
          final c2 = max(ac, other % cols);
          if (countActiveInRect(r1, c1, r2, c2) == 2) {
            crossGapPairs.add(other);
          }
        }
        if (crossGapPairs.isNotEmpty) {
          chosenGroup = [
            anchor,
            crossGapPairs[rng.nextInt(crossGapPairs.length)],
          ];
        } else {
          chosenGroup = [anchor, topK.first.$1];
        }
      }

      _assignSum10Group(values, chosenGroup, rng);
      final chosenSet = chosenGroup.toSet();
      for (final idx in chosenGroup) {
        active[idx] = false;
      }
      remaining.removeWhere(chosenSet.contains);
    }

    return values;
  }

  static List<int>? _findCleanSubset({
    required int anchor,
    required List<(int idx, int dist)> candidates,
    required int size,
    required int cols,
    required int Function(int r1, int c1, int r2, int c2) countActiveInRect,
    required Random rng,
  }) {
    final ar = anchor ~/ cols;
    final ac = anchor % cols;
    final pool = candidates.map((e) => e.$1).toList();
    final valid = <List<int>>[];

    if (size == 3) {
      for (var i = 0; i < pool.length; i++) {
        for (var j = i + 1; j < pool.length; j++) {
          final b = pool[i];
          final c = pool[j];
          final r1 = min(ar, min(b ~/ cols, c ~/ cols));
          final r2 = max(ar, max(b ~/ cols, c ~/ cols));
          final c1 = min(ac, min(b % cols, c % cols));
          final c2 = max(ac, max(b % cols, c % cols));
          if (countActiveInRect(r1, c1, r2, c2) == 3) {
            valid.add([anchor, b, c]);
          }
        }
      }
    } else if (size == 4) {
      final limit = min(6, pool.length);
      for (var i = 0; i < limit; i++) {
        for (var j = i + 1; j < limit; j++) {
          for (var k = j + 1; k < limit; k++) {
            final b = pool[i];
            final c = pool[j];
            final d = pool[k];
            final r1 = min(min(ar, b ~/ cols), min(c ~/ cols, d ~/ cols));
            final r2 = max(max(ar, b ~/ cols), max(c ~/ cols, d ~/ cols));
            final c1 = min(min(ac, b % cols), min(c % cols, d % cols));
            final c2 = max(max(ac, b % cols), max(c % cols, d % cols));
            if (countActiveInRect(r1, c1, r2, c2) == 4) {
              valid.add([anchor, b, c, d]);
            }
          }
        }
      }
    }

    if (valid.isEmpty) return null;
    return valid[rng.nextInt(valid.length)];
  }

  static void _assignSum10Group(
    List<int> values,
    List<int> cellIndices,
    Random rng,
  ) {
    final List<int> template;
    if (cellIndices.length == 2) {
      template = _weightedPairs[rng.nextInt(_weightedPairs.length)];
    } else if (cellIndices.length == 3) {
      template = _weightedTriples[rng.nextInt(_weightedTriples.length)];
    } else {
      template = _weightedQuads[rng.nextInt(_weightedQuads.length)];
    }
    final digits = List<int>.from(template)..shuffle(rng);
    for (var i = 0; i < cellIndices.length; i++) {
      values[cellIndices[i]] = digits[i];
    }
  }

  static bool _hasHealthyDigitBalance(List<int> flatValues) {
    final counts = List<int>.filled(10, 0);
    for (final v in flatValues) {
      counts[v]++;
    }
    for (var d = 1; d <= 9; d++) {
      if (counts[d] == 0) return false;
    }
    return counts[9] < counts[1] &&
        (counts[8] + counts[9]) < (counts[1] + counts[2]);
  }

  /// Counts immediately adjacent 1x2 and 2x1 sum-to-10 pairs.
  static int _countAdjacentPairs(
    List<int> flatValues, {
    required int rows,
    required int cols,
  }) {
    var count = 0;
    for (var r = 0; r < rows; r++) {
      final rowOff = r * cols;
      for (var c = 0; c < cols; c++) {
        final v = flatValues[rowOff + c];
        if (c + 1 < cols && v + flatValues[rowOff + c + 1] == 10) {
          count++;
        }
        if (r + 1 < rows && v + flatValues[rowOff + cols + c] == 10) {
          count++;
        }
      }
    }
    return count;
  }

  /// Independent casual greedy playout (matching `BoardSolver.findBestHint`
  /// tight-area priority) to measure how deeply a casual player clears without
  /// knowing the carved solution order.
  static int _simulateCasualPlayout(
    List<int> initialFlat, {
    required int rows,
    required int cols,
  }) {
    final total = rows * cols;
    final board = List<int>.from(initialFlat);
    final sumP = List<int>.filled((rows + 1) * (cols + 1), 0);
    final cntP = List<int>.filled((rows + 1) * (cols + 1), 0);
    final stride = cols + 1;

    int rectCnt(int r1, int c1, int r2, int c2) =>
        cntP[(r2 + 1) * stride + c2 + 1] -
        cntP[r1 * stride + c2 + 1] -
        cntP[(r2 + 1) * stride + c1] +
        cntP[r1 * stride + c1];

    var cleared = 0;

    while (cleared < total) {
      for (var r = 0; r < rows; r++) {
        final rOff = r * cols;
        final pRow = (r + 1) * stride;
        final prevRow = r * stride;
        var rowSum = 0;
        var rowCnt = 0;
        for (var c = 0; c < cols; c++) {
          final v = board[rOff + c];
          rowSum += v;
          if (v != 0) rowCnt++;
          sumP[pRow + c + 1] = sumP[prevRow + c + 1] + rowSum;
          cntP[pRow + c + 1] = cntP[prevRow + c + 1] + rowCnt;
        }
      }

      var bestR1 = -1;
      var bestC1 = -1;
      var bestR2 = -1;
      var bestC2 = -1;
      var bestCount = 0;
      var bestArea = 1 << 30;

      for (var r1 = 0; r1 < rows; r1++) {
        final r1Off = r1 * stride;
        for (var r2 = r1; r2 < rows; r2++) {
          final r2Off = (r2 + 1) * stride;
          final h = r2 - r1 + 1;
          for (var c1 = 0; c1 < cols; c1++) {
            for (var c2 = c1; c2 < cols; c2++) {
              final s = sumP[r2Off + c2 + 1] -
                  sumP[r1Off + c2 + 1] -
                  sumP[r2Off + c1] +
                  sumP[r1Off + c1];
              if (s < 10) continue;
              if (s > 10) break;

              final cnt = cntP[r2Off + c2 + 1] -
                  cntP[r1Off + c2 + 1] -
                  cntP[r2Off + c1] +
                  cntP[r1Off + c1];
              if (cnt < 2) continue;

              // Only evaluate tight bounding rectangles
              if (rectCnt(r1, c1, r1, c2) == 0 ||
                  rectCnt(r2, c1, r2, c2) == 0 ||
                  rectCnt(r1, c1, r2, c1) == 0 ||
                  rectCnt(r1, c2, r2, c2) == 0) {
                continue;
              }

              final area = h * (c2 - c1 + 1);
              if (area < bestArea ||
                  (area == bestArea && cnt < bestCount)) {
                bestArea = area;
                bestR1 = r1;
                bestC1 = c1;
                bestR2 = r2;
                bestC2 = c2;
                bestCount = cnt;
              }
            }
          }
        }
      }

      if (bestR1 == -1) break;

      for (var r = bestR1; r <= bestR2; r++) {
        final rOff = r * cols;
        for (var c = bestC1; c <= bestC2; c++) {
          board[rOff + c] = 0;
        }
      }
      cleared += bestCount;
    }

    return cleared;
  }

  /// Smart shuffle for Practice Mode:
  /// 1. First attempts pure position shuffling (keeping existing digits) and picks
  ///    the layout with the most available moves—succeeding only if it unlocks a
  ///    healthy number of moves (avoiding "shuffle -> 1 move -> deadlock again").
  /// 2. If remaining digits are too imbalanced (e.g., mostly 7/8/9s), re-pairs
  ///    remaining cells via Manhattan nearest-neighbor clean rectangles so the
  ///    remaining board is 100% clearable down to 0.
  static bool shuffleRemaining(List<List<AppleCell>> grid, {Random? random}) {
    final rng = random ?? Random();
    final activeCells = <AppleCell>[];
    for (final row in grid) {
      for (final cell in row) {
        if (!cell.isCleared) {
          activeCells.add(cell);
        }
      }
    }
    if (activeCells.length < 2) return false;

    final n = activeCells.length;
    final desiredMinMoves = n <= 4 ? 1 : min(max(3, n ~/ 5), 10);

    if (_remainingValuesCanPairReasonably(activeCells)) {
      final values = activeCells.map((c) => c.value).toList();
      List<int>? bestPerm;
      var bestMoves = 0;

      for (var attempt = 0; attempt < 30; attempt++) {
        values.shuffle(rng);
        for (var i = 0; i < n; i++) {
          activeCells[i].value = values[i];
        }
        final moves =
            BoardSolver.findValidMoves(grid, limit: desiredMinMoves + 4).length;
        if (moves > bestMoves) {
          bestMoves = moves;
          bestPerm = List<int>.from(values);
          if (bestMoves >= desiredMinMoves + 2) {
            break;
          }
        }
      }

      if (bestPerm != null && bestMoves >= desiredMinMoves) {
        for (var i = 0; i < n; i++) {
          activeCells[i].value = bestPerm[i];
        }
        return true;
      }
    }

    _rebalanceRemainingIntoSolvableGroups(activeCells, rng);
    return BoardSolver.hasAnyMove(grid);
  }

  static bool _remainingValuesCanPairReasonably(List<AppleCell> activeCells) {
    final counts = List<int>.filled(10, 0);
    var sum = 0;
    for (final cell in activeCells) {
      counts[cell.value]++;
      sum += cell.value;
    }
    if (sum % GameConstants.targetSum != 0) return false;
    if (counts[9] > counts[1]) return false;
    if (counts[8] > counts[2] + (counts[1] - counts[9]) ~/ 2) return false;
    return true;
  }

  static void _rebalanceRemainingIntoSolvableGroups(
    List<AppleCell> activeCells,
    Random rng,
  ) {
    final pool = List<AppleCell>.from(activeCells);

    while (pool.length > 3 || pool.length == 2) {
      final anchorIdx = rng.nextInt(pool.length);
      final anchor = pool.removeAt(anchorIdx);

      var bestIdx = 0;
      var bestDist = 1 << 30;
      for (var i = 0; i < pool.length; i++) {
        final other = pool[i];
        final dist =
            (anchor.row - other.row).abs() + (anchor.col - other.col).abs();
        if (dist < bestDist) {
          bestDist = dist;
          bestIdx = i;
        }
      }
      final partner = pool.removeAt(bestIdx);

      final pair = List<int>.from(
        _weightedPairs[rng.nextInt(_weightedPairs.length)],
      )..shuffle(rng);
      anchor.value = pair[0];
      partner.value = pair[1];
    }

    if (pool.length == 3) {
      final triple = List<int>.from(
        _weightedTriples[rng.nextInt(_weightedTriples.length)],
      )..shuffle(rng);
      for (var i = 0; i < 3; i++) {
        pool[i].value = triple[i];
      }
    }
  }

  static List<List<AppleCell>> _buildGrid(
    List<int> flatValues, {
    required int rows,
    required int cols,
  }) {
    return List.generate(
      rows,
      (r) => List.generate(
        cols,
        (c) => AppleCell(
          row: r,
          col: c,
          value: flatValues[r * cols + c],
        ),
      ),
    );
  }
}
