import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

/// Vibrant royal blue gradient backdrop with subtle pixel/dot grid texture
/// used on Home, Game Over, and Level Complete screens.
class RoyalBlueBackdrop extends StatelessWidget {
  final Widget child;
  const RoyalBlueBackdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.royalBlueTop,
            AppColors.royalBlueMid,
            AppColors.royalBlueBottom,
          ],
          stops: [0.0, 0.55, 1.0],
        ),
      ),
      child: CustomPaint(
        painter: const _SubtleGridPainter(alpha: 0.045, spacing: 18),
        child: child,
      ),
    );
  }
}

/// Slate royal blue gradient backdrop with subtle texture used on Gameplay and Adventure screens.
class SlateBlueBackdrop extends StatelessWidget {
  final Widget child;
  const SlateBlueBackdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.slateBlueTop,
            AppColors.slateBlueBottom,
          ],
        ),
      ),
      child: CustomPaint(
        painter: const _SubtleGridPainter(alpha: 0.035, spacing: 14),
        child: child,
      ),
    );
  }
}

class _SubtleGridPainter extends CustomPainter {
  final double alpha;
  final double spacing;

  const _SubtleGridPainter({required this.alpha, required this.spacing});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: alpha)
      ..strokeWidth = 1.0;

    for (double x = 0; x <= size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y <= size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SubtleGridPainter oldDelegate) {
    return oldDelegate.alpha != alpha || oldDelegate.spacing != spacing;
  }
}
