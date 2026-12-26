import 'package:material_ui/material_ui.dart';

/// Reusable glossy 3D rounded button with top highlight, bottom bevel shadow,
/// press-down feedback, and optional notification badge dot.
class GlossyButton extends StatefulWidget {
  final Widget child;
  final VoidCallback onPressed;
  final Color baseColor;
  final Color bevelColor;
  final double height;
  final double borderRadius;
  final bool showNotificationDot;
  final double? width;

  const GlossyButton({
    super.key,
    required this.child,
    required this.onPressed,
    required this.baseColor,
    required this.bevelColor,
    this.height = 58,
    this.borderRadius = 14,
    this.showNotificationDot = false,
    this.width,
  });

  @override
  State<GlossyButton> createState() => _GlossyButtonState();
}

class _GlossyButtonState extends State<GlossyButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final topColor = Color.lerp(widget.baseColor, Colors.white, 0.16)!;
    final bottomOffset = _pressed ? 1.5 : 5.0;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onPressed();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: SizedBox(
        width: widget.width,
        height: widget.height + 5,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Bottom 3D bevel base
            Positioned(
              left: 0,
              right: 0,
              top: 5,
              bottom: 0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: widget.bevelColor,
                  borderRadius: BorderRadius.circular(widget.borderRadius),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.28),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
              ),
            ),
            // Animated glossy top face
            AnimatedPositioned(
              duration: const Duration(milliseconds: 70),
              curve: Curves.easeOut,
              left: 0,
              right: 0,
              top: _pressed ? 3.5 : 0,
              bottom: bottomOffset,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(widget.borderRadius),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [topColor, widget.baseColor],
                  ),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.25),
                    width: 1.2,
                  ),
                ),
                child: Stack(
                  children: [
                    // Upper glossy sheen strip
                    Positioned(
                      left: 10,
                      right: 10,
                      top: 3,
                      height: widget.height * 0.28,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(widget.borderRadius),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.white.withValues(alpha: 0.28),
                              Colors.white.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Center(child: widget.child),
                  ],
                ),
              ),
            ),
            // Optional red notification dot
            if (widget.showNotificationDot)
              Positioned(
                right: -4,
                top: -5,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF2B2B),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white.withValues(alpha: 0.7), width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
