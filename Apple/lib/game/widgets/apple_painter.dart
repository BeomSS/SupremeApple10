import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';

/// Draws a cute, glossy orchard apple with stem, leaf, specular highlight,
/// selection glow, and crisp outlined number.
class AppleArt {
  AppleArt._();

  static final Map<int, TextPainter> _numberPainters = {};
  static double _cachedFontSize = -1;

  static TextPainter _getNumberPainter(int value, double fontSize) {
    final roundedSize = (fontSize * 2).round() / 2.0;
    if (_cachedFontSize != roundedSize) {
      _numberPainters.clear();
      _cachedFontSize = roundedSize;
    }
    return _numberPainters.putIfAbsent(value, () {
      final tp = TextPainter(
        text: TextSpan(
          text: '$value',
          style: TextStyle(
            fontSize: roundedSize,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            height: 1.0,
            shadows: const [
              Shadow(
                color: Color(0xAA7F1118),
                blurRadius: 2.5,
                offset: Offset(0, 1.2),
              ),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      return tp;
    });
  }

  static void drawApple(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required int value,
    bool isSelected = false,
    bool isValidTen = false,
    bool isHinted = false,
    double scale = 1.0,
    double rotation = 0.0,
    double opacity = 1.0,
    bool drawNumber = true,
  }) {
    if (opacity <= 0.01) return;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    if (rotation != 0.0) {
      canvas.rotate(rotation);
    }
    if (scale != 1.0) {
      canvas.scale(scale);
    }

    final r = radius;

    // 1. Subtle ground drop shadow
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.14 * opacity)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.16);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(0, r * 0.78),
        width: r * 1.45,
        height: r * 0.42,
      ),
      shadowPaint,
    );

    // 2. Plump cute apple body path
    final bodyPath = _buildApplePath(r);

    // Selection or hint halo behind the apple
    if (isSelected || isHinted) {
      final haloColor = isValidTen
          ? const Color(0xFF10B981)
          : (isSelected ? AppColors.sunnyYellow : AppColors.hintBorder);
      final haloPaint = Paint()
        ..color = haloColor.withValues(alpha: 0.92 * opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.24
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(bodyPath, haloPaint);
    }

    // Apple glossy red gradient fill
    final bodyLight = isValidTen
        ? const Color(0xFFFF857A)
        : (isSelected ? const Color(0xFFFF7A7A) : AppColors.appleRedLight);
    final bodyMid = isValidTen ? const Color(0xFFFF4D4F) : AppColors.appleRed;
    final bodyDark = AppColors.appleRedDark;

    final bodyPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.32, -0.36),
        radius: 0.95,
        colors: [
          bodyLight.withValues(alpha: opacity),
          bodyMid.withValues(alpha: opacity),
          bodyDark.withValues(alpha: opacity),
        ],
        stops: const [0.0, 0.56, 1.0],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: r));
    canvas.drawPath(bodyPath, bodyPaint);

    // Soft rim highlight inside apple edge
    final rimPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.22 * opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.0, r * 0.06);
    canvas.drawPath(bodyPath, rimPaint);

    // Cute glossy white shine bean on upper-left cheek
    canvas.save();
    canvas.translate(-r * 0.36, -r * 0.24);
    canvas.rotate(-0.48);
    final shinePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.55 * opacity);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: r * 0.24,
        height: r * 0.44,
      ),
      shinePaint,
    );
    canvas.restore();

    // Small secondary sparkle dot
    canvas.drawCircle(
      Offset(-r * 0.22, -r * 0.48),
      r * 0.065,
      Paint()..color = Colors.white.withValues(alpha: 0.65 * opacity),
    );

    // 3. Cute curved brown stem
    final stemPaint = Paint()
      ..color = AppColors.appleStem.withValues(alpha: opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.8, r * 0.16)
      ..strokeCap = StrokeCap.round;
    final stemPath = Path()
      ..moveTo(0, -r * 0.62)
      ..quadraticBezierTo(-r * 0.05, -r * 0.96, r * 0.14, -r * 1.06);
    canvas.drawPath(stemPath, stemPaint);

    // 4. Lively tilted green leaf
    final leafPath = Path()
      ..moveTo(r * 0.06, -r * 0.80)
      ..quadraticBezierTo(r * 0.46, -r * 1.15, r * 0.62, -r * 0.82)
      ..quadraticBezierTo(r * 0.36, -r * 0.60, r * 0.06, -r * 0.80)
      ..close();
    final leafPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          AppColors.appleLeaf.withValues(alpha: opacity),
          AppColors.appleLeafDark.withValues(alpha: opacity),
        ],
      ).createShader(Rect.fromLTWH(0, -r * 1.15, r * 0.7, r * 0.6));
    canvas.drawPath(leafPath, leafPaint);

    // 5. Crisp centered number
    if (drawNumber && value > 0) {
      final tp = _getNumberPainter(value, r * 1.08);
      if (opacity < 0.99) {
        canvas.saveLayer(
          Rect.fromCircle(center: Offset(0, r * 0.08), radius: r),
          Paint()..color = Color.fromRGBO(255, 255, 255, opacity),
        );
        tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2 + r * 0.10));
        canvas.restore();
      } else {
        tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2 + r * 0.10));
      }
    }

    canvas.restore();
  }

  static Path _buildApplePath(double r) {
    final path = Path();
    // Start at top center indentation
    path.moveTo(0, -r * 0.62);
    // Right lobe
    path.cubicTo(
      r * 0.45,
      -r * 0.94,
      r * 1.04,
      -r * 0.45,
      r * 0.92,
      r * 0.18,
    );
    // Bottom right to bottom dimple
    path.cubicTo(
      r * 0.82,
      r * 0.72,
      r * 0.36,
      r * 0.94,
      0,
      r * 0.78,
    );
    // Bottom dimple to left cheek
    path.cubicTo(
      -r * 0.36,
      r * 0.94,
      -r * 0.82,
      r * 0.72,
      -r * 0.92,
      r * 0.18,
    );
    // Left lobe back to top center
    path.cubicTo(
      -r * 1.04,
      -r * 0.45,
      -r * 0.45,
      -r * 0.94,
      0,
      -r * 0.62,
    );
    path.close();
    return path;
  }
}

/// Standalone decorative cute apple widget (used on Home screen, dialogs, HUD).
class CuteAppleIcon extends StatelessWidget {
  const CuteAppleIcon({
    super.key,
    required this.size,
    this.value = 10,
    this.drawNumber = true,
  });

  final double size;
  final int value;
  final bool drawNumber;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _SingleApplePainter(value: value, drawNumber: drawNumber),
      ),
    );
  }
}

class _SingleApplePainter extends CustomPainter {
  const _SingleApplePainter({
    required this.value,
    required this.drawNumber,
  });

  final int value;
  final bool drawNumber;

  @override
  void paint(Canvas canvas, Size size) {
    AppleArt.drawApple(
      canvas,
      center: Offset(size.width / 2, size.height * 0.56),
      radius: math.min(size.width, size.height) * 0.42,
      value: value,
      drawNumber: drawNumber,
    );
  }

  @override
  bool shouldRepaint(covariant _SingleApplePainter oldDelegate) =>
      oldDelegate.value != value || oldDelegate.drawNumber != drawNumber;
}
