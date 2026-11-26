import 'dart:ui';

/// Popped apple flying out with arcade gravity physics.
class FlyingAppleEffect {
  FlyingAppleEffect({
    required this.id,
    required this.value,
    required this.startPos,
    required this.velocity,
    required this.angularVelocity,
    required this.cellSize,
    required this.createdAtMs,
  });

  final int id;
  final int value;
  final Offset startPos;
  final Offset velocity;
  final double angularVelocity;
  final double cellSize;
  final int createdAtMs;

  static const int durationMs = 780;
}

/// Cute sparkle/leaf burst particle emitted on clear.
class SparkleParticle {
  SparkleParticle({
    required this.startPos,
    required this.velocity,
    required this.color,
    required this.size,
    required this.createdAtMs,
    required this.isStar,
  });

  final Offset startPos;
  final Offset velocity;
  final Color color;
  final double size;
  final int createdAtMs;
  final bool isStar;

  static const int durationMs = 560;
}

/// Floating animated score / combo / multi-clear callout badge.
class FloatingBannerEffect {
  FloatingBannerEffect({
    required this.id,
    required this.position,
    required this.primaryText,
    this.secondaryText,
    required this.accentColor,
    required this.createdAtMs,
    this.isBig = false,
  });

  final int id;
  final Offset position;
  final String primaryText;
  final String? secondaryText;
  final Color accentColor;
  final int createdAtMs;
  final bool isBig;

  static const int durationMs = 950;
}
