import 'package:material_ui/material_ui.dart';

/// Tactile bouncy 3D arcade button with glossy highlight and bottom lip.
class ArcadeButton extends StatefulWidget {
  const ArcadeButton({
    super.key,
    required this.onPressed,
    required this.color,
    required this.shadowColor,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
    this.borderRadius = 18,
    this.depth = 5,
    this.enabled = true,
  });

  final VoidCallback? onPressed;
  final Color color;
  final Color shadowColor;
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final double depth;
  final bool enabled;

  @override
  State<ArcadeButton> createState() => _ArcadeButtonState();
}

class _ArcadeButtonState extends State<ArcadeButton> {
  bool _pressed = false;

  bool get _isInteractive => widget.enabled && widget.onPressed != null;

  @override
  Widget build(BuildContext context) {
    final effectiveColor =
        _isInteractive ? widget.color : const Color(0xFFC5D0BC);
    final effectiveShadow =
        _isInteractive ? widget.shadowColor : const Color(0xFF9EAB95);
    final offsetY = _pressed && _isInteractive ? widget.depth - 1.5 : 0.0;

    return GestureDetector(
      onTapDown: _isInteractive ? (_) => setState(() => _pressed = true) : null,
      onTapUp: _isInteractive
          ? (_) {
              setState(() => _pressed = false);
              widget.onPressed?.call();
            }
          : null,
      onTapCancel: _isInteractive ? () => setState(() => _pressed = false) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 70),
        curve: Curves.easeOut,
        padding: EdgeInsets.only(bottom: widget.depth),
        decoration: BoxDecoration(
          color: effectiveShadow,
          borderRadius: BorderRadius.circular(widget.borderRadius),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Transform.translate(
          offset: Offset(0, offsetY),
          child: Container(
            padding: widget.padding,
            decoration: BoxDecoration(
              color: effectiveColor,
              borderRadius: BorderRadius.circular(widget.borderRadius),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.35),
                width: 1.5,
              ),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color.lerp(effectiveColor, Colors.white, 0.14)!,
                  effectiveColor,
                ],
              ),
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
