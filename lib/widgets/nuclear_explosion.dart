import 'dart:math';
import 'package:material_ui/material_ui.dart';

/// Full-screen dramatic nuclear explosion overlay (blinding flash, concentric shockwave rings,
/// rising mushroom cloud, and radial fiery sparks) triggered when a bomb detonates in Mode Ledakan.
class NuclearExplosionOverlay extends StatelessWidget {
  final double progress; // 0.0 -> 1.0
  final Offset originNormalized; // 0..1 screen coordinates

  const NuclearExplosionOverlay({
    super.key,
    required this.progress,
    this.originNormalized = const Offset(0.5, 0.45),
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        size: Size.infinite,
        painter: _NuclearExplosionPainter(
          t: progress.clamp(0.0, 1.0),
          originNormalized: originNormalized,
        ),
      ),
    );
  }
}

class _NuclearExplosionPainter extends CustomPainter {
  final double t;
  final Offset originNormalized;

  const _NuclearExplosionPainter({
    required this.t,
    required this.originNormalized,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final origin = Offset(
      size.width * originNormalized.dx,
      size.height * originNormalized.dy,
    );
    final maxDim = max(size.width, size.height);

    // 1. Dark smoky vignette building up behind the blast
    final smokeAlpha = (t < 0.25 ? t / 0.25 : 1.0 - ((t - 0.25) / 0.75) * 0.45).clamp(0.0, 0.75);
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = Color.fromRGBO(28, 10, 6, smokeAlpha * 0.72),
    );

    // 2. Fiery radial ambient glow
    final glowRadius = maxDim * (0.25 + t * 0.95);
    final glowAlpha = (1.0 - pow(t, 1.4)).clamp(0.0, 1.0).toDouble();
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: glowAlpha * 0.95),
          const Color(0xFFFFD84D).withValues(alpha: glowAlpha * 0.85),
          const Color(0xFFFF5E14).withValues(alpha: glowAlpha * 0.55),
          const Color(0x008A1300),
        ],
        stops: const [0.0, 0.22, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: origin, radius: glowRadius));
    canvas.drawCircle(origin, glowRadius, glowPaint);

    // 3. Expanding concentric shockwave rings
    final ringRadius1 = maxDim * (0.04 + pow(t, 0.62) * 0.95);
    final ringAlpha1 = (1.0 - t * 1.15).clamp(0.0, 1.0);
    if (ringAlpha1 > 0) {
      canvas.drawCircle(
        origin,
        ringRadius1,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = (28 * (1.0 - t * 0.7)).clamp(3.0, 28.0)
          ..color = const Color(0xFFFFEAA0).withValues(alpha: ringAlpha1 * 0.85),
      );
    }

    if (t > 0.08) {
      final t2 = ((t - 0.08) / 0.92).clamp(0.0, 1.0);
      final ringRadius2 = maxDim * (0.02 + pow(t2, 0.7) * 0.78);
      final ringAlpha2 = (1.0 - t2).clamp(0.0, 1.0);
      canvas.drawCircle(
        origin,
        ringRadius2,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = (18 * (1.0 - t2 * 0.6)).clamp(2.0, 18.0)
          ..color = const Color(0xFFFF7A1F).withValues(alpha: ringAlpha2 * 0.75),
      );
    }

    // 4. Rising Mushroom Cloud (stem + billowing fiery cap)
    final rise = pow(t, 0.68).toDouble();
    final fadeOut = t > 0.72 ? (1.0 - (t - 0.72) / 0.28).clamp(0.0, 1.0) : 1.0;
    final stemHeight = size.height * (0.08 + rise * 0.30);
    final stemWidth = size.width * (0.12 + rise * 0.09);
    final capCenterY = origin.dy - stemHeight * 0.85;
    final capRadius = size.width * (0.12 + rise * 0.28);

    // Base ground cloud
    final baseRect = Rect.fromCenter(
      center: Offset(origin.dx, origin.dy + stemHeight * 0.08),
      width: size.width * (0.28 + rise * 0.56),
      height: size.height * (0.06 + rise * 0.08),
    );
    canvas.drawOval(
      baseRect,
      Paint()
        ..color = Color.lerp(
          const Color(0xFFFFB133),
          const Color(0xFF473631),
          (t * 1.1).clamp(0.0, 1.0),
        )!
            .withValues(alpha: 0.78 * fadeOut),
    );

    // Incandescent stem
    final stemRect = Rect.fromCenter(
      center: Offset(origin.dx, origin.dy - stemHeight * 0.42),
      width: stemWidth,
      height: stemHeight,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(stemRect, Radius.circular(stemWidth * 0.45)),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            const Color(0xFF3E2924).withValues(alpha: 0.82 * fadeOut),
            const Color(0xFFFF6B1A).withValues(alpha: 0.90 * fadeOut),
            const Color(0xFFFFEA8A).withValues(alpha: 0.95 * fadeOut),
          ],
        ).createShader(stemRect),
    );

    // Billowing mushroom cloud cap puffs (outer dark smoke + mid orange fire + hot yellow core)
    final puffOffsets = <Offset>[
      Offset(-capRadius * 0.62, capRadius * 0.14),
      Offset(capRadius * 0.62, capRadius * 0.14),
      Offset(-capRadius * 0.36, -capRadius * 0.22),
      Offset(capRadius * 0.36, -capRadius * 0.22),
      Offset(0, -capRadius * 0.34),
      Offset.zero,
    ];
    for (int i = 0; i < puffOffsets.length; i++) {
      final puffCenter = Offset(origin.dx, capCenterY) + puffOffsets[i];
      final puffR = capRadius * (i == puffOffsets.length - 1 ? 0.68 : 0.48);
      final smokeBlend = (t * 0.85).clamp(0.0, 1.0);
      final outerColor = Color.lerp(
        const Color(0xFFFF4500),
        const Color(0xFF3D2A24),
        smokeBlend,
      )!;
      final innerColor = Color.lerp(
        const Color(0xFFFFFFB8),
        const Color(0xFFFF981A),
        smokeBlend * 0.9,
      )!;
      canvas.drawCircle(
        puffCenter,
        puffR,
        Paint()
          ..shader = RadialGradient(
            colors: [
              innerColor.withValues(alpha: 0.96 * fadeOut),
              const Color(0xFFFF7A14).withValues(alpha: 0.90 * fadeOut),
              outerColor.withValues(alpha: 0.82 * fadeOut),
            ],
            stops: const [0.0, 0.55, 1.0],
          ).createShader(Rect.fromCircle(center: puffCenter, radius: puffR)),
      );
    }

    // 5. High-velocity radial fiery debris & spark streaks
    final rng = Random(42);
    for (int i = 0; i < 36; i++) {
      final angle = rng.nextDouble() * pi * 2;
      final speed = 0.35 + rng.nextDouble() * 0.85;
      final dist = maxDim * pow(t, 0.75) * speed * 0.65;
      final p = origin + Offset(cos(angle) * dist, sin(angle) * dist + t * t * 90);
      final pAlpha = (1.0 - t * 1.1).clamp(0.0, 1.0);
      final sz = (3.5 + rng.nextDouble() * 6.5) * (1.0 - t * 0.5);
      final tail = p - Offset(cos(angle) * sz * 2.8, sin(angle) * sz * 2.8);
      canvas.drawLine(
        tail,
        p,
        Paint()
          ..strokeWidth = sz * 0.65
          ..strokeCap = StrokeCap.round
          ..color = (i.isEven ? const Color(0xFFFFF08A) : const Color(0xFFFF5E14))
              .withValues(alpha: pAlpha),
      );
    }

    // 6. Blinding initial detonation flash (peaks immediately at t=0..0.14)
    if (t < 0.36) {
      final flashAlpha = pow(1.0 - (t / 0.36), 2.1).toDouble().clamp(0.0, 1.0);
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = Color.lerp(const Color(0xFFFFC14D), Colors.white, flashAlpha)!
            .withValues(alpha: flashAlpha * 0.96),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _NuclearExplosionPainter oldDelegate) {
    return oldDelegate.t != t || oldDelegate.originNormalized != originNormalized;
  }
}
