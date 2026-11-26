import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';

/// Warm pastel orchard gingham backdrop with subtle sunlit vignette.
class OrchardBackground extends StatelessWidget {
  const OrchardBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const RepaintBoundary(
          child: CustomPaint(
            painter: _GinghamBackgroundPainter(),
          ),
        ),
        child,
      ],
    );
  }
}

class _GinghamBackgroundPainter extends CustomPainter {
  const _GinghamBackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    // Base sunlit meadow cream-green
    final basePaint = Paint()..color = AppColors.meadowLight;
    canvas.drawRect(Offset.zero & size, basePaint);

    // Subtle pastel gingham weave
    const stripeWidth = 34.0;
    final stripePaint = Paint()
      ..color = AppColors.meadowStripe.withValues(alpha: 0.45);
    final crossPaint = Paint()
      ..color = AppColors.meadowAccent.withValues(alpha: 0.22);

    for (double x = 0; x < size.width; x += stripeWidth * 2) {
      canvas.drawRect(Rect.fromLTWH(x, 0, stripeWidth, size.height), stripePaint);
    }
    for (double y = 0; y < size.height; y += stripeWidth * 2) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, stripeWidth), crossPaint);
    }

    // Warm sunlit center glow
    final glowRect = Offset.zero & size;
    final glowPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0, -0.2),
        radius: 0.95,
        colors: [
          Colors.white.withValues(alpha: 0.35),
          Colors.white.withValues(alpha: 0.0),
          AppColors.meadowAccent.withValues(alpha: 0.18),
        ],
        stops: const [0.0, 0.65, 1.0],
      ).createShader(glowRect);
    canvas.drawRect(glowRect, glowPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
