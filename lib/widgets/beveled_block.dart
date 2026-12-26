import 'package:material_ui/material_ui.dart';
import '../data/game_data.dart';
import '../models/game_models.dart';

/// Paints a single signature 3D beveled glossy block tile at [rect].
void paintBeveledBlock(
  Canvas canvas,
  Rect rect,
  BlockColorPalette palette, {
  double opacity = 1.0,
  bool showInnerBorder = true,
  bool highlightGlow = false,
}) {
  final w = rect.width;
  final b = (w * 0.145).clamp(2.0, 7.5); // bevel width

  final outer = rect.deflate(0.45);
  final inner = Rect.fromLTRB(
    outer.left + b,
    outer.top + b,
    outer.right - b,
    outer.bottom - b,
  );

  Paint fill(Color c) => Paint()..color = c.withValues(alpha: (c.a * opacity).clamp(0.0, 1.0));

  // Top highlight trapezoid
  final topPath = Path()
    ..moveTo(outer.left, outer.top)
    ..lineTo(outer.right, outer.top)
    ..lineTo(inner.right, inner.top)
    ..lineTo(inner.left, inner.top)
    ..close();
  canvas.drawPath(topPath, fill(palette.highlightTop));

  // Left highlight trapezoid
  final leftPath = Path()
    ..moveTo(outer.left, outer.top)
    ..lineTo(inner.left, inner.top)
    ..lineTo(inner.left, inner.bottom)
    ..lineTo(outer.left, outer.bottom)
    ..close();
  canvas.drawPath(leftPath, fill(palette.highlightLeft));

  // Bottom shadow trapezoid
  final bottomPath = Path()
    ..moveTo(outer.left, outer.bottom)
    ..lineTo(inner.left, inner.bottom)
    ..lineTo(inner.right, inner.bottom)
    ..lineTo(outer.right, outer.bottom)
    ..close();
  canvas.drawPath(bottomPath, fill(palette.shadowBottom));

  // Right shadow trapezoid
  final rightPath = Path()
    ..moveTo(outer.right, outer.top)
    ..lineTo(outer.right, outer.bottom)
    ..lineTo(inner.right, inner.bottom)
    ..lineTo(inner.right, inner.top)
    ..close();
  canvas.drawPath(rightPath, fill(palette.shadowRight));

  // Center face with subtle top-left to bottom-right sheen
  final facePaint = Paint()
    ..shader = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color.lerp(palette.base, Colors.white, 0.08)!.withValues(alpha: opacity),
        palette.base.withValues(alpha: opacity),
        Color.lerp(palette.base, Colors.black, 0.06)!.withValues(alpha: opacity),
      ],
    ).createShader(inner);
  canvas.drawRect(inner, facePaint);

  if (showInnerBorder) {
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7
      ..color = Colors.white.withValues(alpha: 0.14 * opacity);
    canvas.drawRect(inner, rimPaint);
  }

  // Crisp outer edge stroke
  final strokePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.9
    ..color = palette.border.withValues(alpha: 0.85 * opacity);
  canvas.drawRect(outer, strokePaint);

  // Subtle glow overlay when part of a line that is about to clear
  if (highlightGlow) {
    canvas.drawRect(
      outer,
      Paint()..color = Colors.white.withValues(alpha: 0.28 * opacity),
    );
  }
}

/// Renders a miniature or full-size polyomino piece using 3D beveled tiles.
class PolyominoPreview extends StatelessWidget {
  final BlockShape shape;
  final int colorIndex;
  final double cellSize;
  final double opacity;
  final bool showDropShadow;

  const PolyominoPreview({
    super.key,
    required this.shape,
    required this.colorIndex,
    required this.cellSize,
    this.opacity = 1.0,
    this.showDropShadow = true,
  });

  @override
  Widget build(BuildContext context) {
    final palette = kBlockColors[colorIndex % kBlockColors.length];
    final width = shape.cols * cellSize;
    final height = shape.rows * cellSize;

    return SizedBox(
      width: width + (showDropShadow ? 5 : 0),
      height: height + (showDropShadow ? 5 : 0),
      child: CustomPaint(
        painter: _PolyominoPainter(
          shape: shape,
          palette: palette,
          cellSize: cellSize,
          opacity: opacity,
          showDropShadow: showDropShadow,
        ),
      ),
    );
  }
}

class _PolyominoPainter extends CustomPainter {
  final BlockShape shape;
  final BlockColorPalette palette;
  final double cellSize;
  final double opacity;
  final bool showDropShadow;

  const _PolyominoPainter({
    required this.shape,
    required this.palette,
    required this.cellSize,
    required this.opacity,
    required this.showDropShadow,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (showDropShadow) {
      final shadowPaint = Paint()..color = const Color(0x5522161E);
      for (int r = 0; r < shape.rows; r++) {
        for (int c = 0; c < shape.cols; c++) {
          if (shape.matrix[r][c] == 1) {
            final rect = Rect.fromLTWH(
              c * cellSize + 3.5,
              r * cellSize + 4.0,
              cellSize,
              cellSize,
            );
            canvas.drawRect(rect, shadowPaint);
          }
        }
      }
    }

    for (int r = 0; r < shape.rows; r++) {
      for (int c = 0; c < shape.cols; c++) {
        if (shape.matrix[r][c] == 1) {
          final rect = Rect.fromLTWH(
            c * cellSize,
            r * cellSize,
            cellSize,
            cellSize,
          );
          paintBeveledBlock(canvas, rect, palette, opacity: opacity);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PolyominoPainter oldDelegate) {
    return oldDelegate.shape != shape ||
        oldDelegate.palette != palette ||
        oldDelegate.cellSize != cellSize ||
        oldDelegate.opacity != opacity;
  }
}
