/// Single apple cell on the 17x10 grid.
class AppleCell {
  AppleCell({
    required this.row,
    required this.col,
    required this.value,
    this.isCleared = false,
  });

  final int row;
  final int col;
  int value;
  bool isCleared;

  int get key => row * 100 + col;

  AppleCell copy() => AppleCell(
    row: row,
    col: col,
    value: value,
    isCleared: isCleared,
  );
}

/// A valid rectangular move whose uncleared apples sum to 10.
class RectMove {
  const RectMove({
    required this.r1,
    required this.c1,
    required this.r2,
    required this.c2,
    required this.appleCount,
  });

  final int r1;
  final int c1;
  final int r2;
  final int c2;
  final int appleCount;

  int get area => (r2 - r1 + 1) * (c2 - c1 + 1);

  bool contains(int r, int c) => r >= r1 && r <= r2 && c >= c1 && c <= c2;

  @override
  bool operator ==(Object other) =>
      other is RectMove &&
      other.r1 == r1 &&
      other.c1 == c1 &&
      other.r2 == r2 &&
      other.c2 == c2;

  @override
  int get hashCode => Object.hash(r1, c1, r2, c2);
}
