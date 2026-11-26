import '../../core/constants/game_constants.dart';
import '../models/apple_cell.dart';

/// Fast O(R^2 * C^2) 2D prefix-sum solver for the 10x17 Apple Game board.
/// Scans all ~8,415 sub-rectangles in < 0.5 ms to power hints and deadlock checks.
class BoardSolver {
  const BoardSolver._();

  static List<RectMove> findValidMoves(
    List<List<AppleCell>> grid, {
    int? limit,
  }) {
    final rows = grid.length;
    if (rows == 0) return const [];
    final cols = grid[0].length;

    // Build 2D prefix sums for values and uncleared counts.
    final sumP = List.generate(rows + 1, (_) => List<int>.filled(cols + 1, 0));
    final cntP = List.generate(rows + 1, (_) => List<int>.filled(cols + 1, 0));

    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final cell = grid[r][c];
        final v = cell.isCleared ? 0 : cell.value;
        final alive = cell.isCleared ? 0 : 1;
        sumP[r + 1][c + 1] =
            v + sumP[r][c + 1] + sumP[r + 1][c] - sumP[r][c];
        cntP[r + 1][c + 1] =
            alive + cntP[r][c + 1] + cntP[r + 1][c] - cntP[r][c];
      }
    }

    int rectSum(int r1, int c1, int r2, int c2) =>
        sumP[r2 + 1][c2 + 1] -
        sumP[r1][c2 + 1] -
        sumP[r2 + 1][c1] +
        sumP[r1][c1];

    int rectCount(int r1, int c1, int r2, int c2) =>
        cntP[r2 + 1][c2 + 1] -
        cntP[r1][c2 + 1] -
        cntP[r2 + 1][c1] +
        cntP[r1][c1];

    final seen = <RectMove>{};
    final moves = <RectMove>[];

    for (var r1 = 0; r1 < rows; r1++) {
      for (var r2 = r1; r2 < rows; r2++) {
        for (var c1 = 0; c1 < cols; c1++) {
          for (var c2 = c1; c2 < cols; c2++) {
            final s = rectSum(r1, c1, r2, c2);
            if (s < GameConstants.targetSum) continue;
            if (s > GameConstants.targetSum) {
              // Values are non-negative; extending c2 further only increases sum.
              break;
            }
            final cnt = rectCount(r1, c1, r2, c2);
            if (cnt < 2) continue;

            // Tighten bounding box so empty border rows/cols don't duplicate moves.
            var minR = r2;
            var maxR = r1;
            var minC = c2;
            var maxC = c1;
            for (var r = r1; r <= r2; r++) {
              for (var c = c1; c <= c2; c++) {
                if (!grid[r][c].isCleared) {
                  if (r < minR) minR = r;
                  if (r > maxR) maxR = r;
                  if (c < minC) minC = c;
                  if (c > maxC) maxC = c;
                }
              }
            }

            final tight = RectMove(
              r1: minR,
              c1: minC,
              r2: maxR,
              c2: maxC,
              appleCount: cnt,
            );
            if (seen.add(tight)) {
              moves.add(tight);
              if (limit != null && moves.length >= limit) {
                return moves;
              }
            }
          }
        }
      }
    }

    return moves;
  }

  /// Picks the most beginner-friendly hint (prefers compact, easy-to-see groups).
  static RectMove? findBestHint(List<List<AppleCell>> grid) {
    final moves = findValidMoves(grid);
    if (moves.isEmpty) return null;
    moves.sort((a, b) {
      final areaCmp = a.area.compareTo(b.area);
      if (areaCmp != 0) return areaCmp;
      return a.appleCount.compareTo(b.appleCount);
    });
    return moves.first;
  }

  /// Returns true if at least one sum-to-10 move exists on the board.
  static bool hasAnyMove(List<List<AppleCell>> grid) {
    return findValidMoves(grid, limit: 1).isNotEmpty;
  }
}
