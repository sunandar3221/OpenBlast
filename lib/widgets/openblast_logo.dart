import 'package:material_ui/material_ui.dart';

/// Playful 3D multicolored block-style OpenBlast logo with golden crown above.
class OpenBlastLogo extends StatelessWidget {
  final String subtitle;
  const OpenBlastLogo({super.key, this.subtitle = 'PUZZLE EDITION'});

  @override
  Widget build(BuildContext context) {
    final letters = [
      ('O', const Color(0xFFFFA51E), const Color(0xFFD66A00), -0.06, 0.0),
      ('P', const Color(0xFF2896FF), const Color(0xFF0A52B8), 0.03, 4.0),
      ('E', const Color(0xFFEF3B39), const Color(0xFF9C1615), -0.03, -2.0),
      ('N', const Color(0xFFFFD026), const Color(0xFFC48A00), 0.05, 3.0),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Top row: OPEN with tilted golden crown
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: letters.map((item) {
                return Transform.translate(
                  offset: Offset(0, item.$5),
                  child: Transform.rotate(
                    angle: item.$4,
                    child: _Toy3DLetter(
                      letter: item.$1,
                      faceColor: item.$2,
                      sideColor: item.$3,
                    ),
                  ),
                );
              }).toList(),
            ),
            // Crown resting on top of the "E"
            Positioned(
              top: -28,
              right: 54,
              child: Transform.rotate(
                angle: 0.22,
                child: const _CrownIcon(size: 46),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        // Bottom row: BLAST in bold italic sky-cyan gradient style
        Stack(
          children: [
            Text(
              'BLAST',
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.w900,
                fontStyle: FontStyle.italic,
                letterSpacing: 3.5,
                height: 0.95,
                foreground: Paint()
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = 7
                  ..color = const Color(0xFF0B3782),
              ),
            ),
            ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF7CE8FF),
                  Color(0xFF21C7FF),
                  Color(0xFF0B9BE8),
                ],
              ).createShader(bounds),
              child: const Text(
                'BLAST',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.w900,
                  fontStyle: FontStyle.italic,
                  letterSpacing: 3.5,
                  height: 0.95,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
            fontStyle: FontStyle.italic,
            letterSpacing: 2.8,
            color: const Color(0xFF6EC4FF).withValues(alpha: 0.85),
          ),
        ),
      ],
    );
  }
}

class _Toy3DLetter extends StatelessWidget {
  final String letter;
  final Color faceColor;
  final Color sideColor;

  const _Toy3DLetter({
    required this.letter,
    required this.faceColor,
    required this.sideColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 1.5),
      child: Stack(
        children: [
          // 3D extrusion depth
          Transform.translate(
            offset: const Offset(0, 6),
            child: Text(
              letter,
              style: TextStyle(
                fontSize: 64,
                fontWeight: FontWeight.w900,
                height: 0.92,
                color: sideColor,
                shadows: [
                  Shadow(
                    color: Colors.black.withValues(alpha: 0.35),
                    blurRadius: 8,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
            ),
          ),
          // Top beveled face
          ShaderMask(
            shaderCallback: (bounds) => LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color.lerp(faceColor, Colors.white, 0.25)!,
                faceColor,
                Color.lerp(faceColor, sideColor, 0.35)!,
              ],
            ).createShader(bounds),
            child: Text(
              letter,
              style: const TextStyle(
                fontSize: 64,
                fontWeight: FontWeight.w900,
                height: 0.92,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CrownIcon extends StatelessWidget {
  final double size;
  const _CrownIcon({required this.size});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size * 0.72),
      painter: _CrownPainter(),
    );
  }
}

class _CrownPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final path = Path()
      ..moveTo(w * 0.12, h * 0.85)
      ..lineTo(w * 0.06, h * 0.28)
      ..lineTo(w * 0.31, h * 0.52)
      ..lineTo(w * 0.50, h * 0.12)
      ..lineTo(w * 0.69, h * 0.52)
      ..lineTo(w * 0.94, h * 0.28)
      ..lineTo(w * 0.88, h * 0.85)
      ..close();

    // Shadow
    canvas.drawPath(
      path.shift(const Offset(0, 3)),
      Paint()..color = const Color(0x66000000),
    );

    // Gold gradient fill
    final fillPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFEA66), Color(0xFFFFB812), Color(0xFFD68600)],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(path, fillPaint);

    // Base band
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.10, h * 0.76, w * 0.80, h * 0.18),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFE09800),
    );

    // Top crown pearls
    final pearlPaint = Paint()..color = const Color(0xFFFFEC75);
    canvas.drawCircle(Offset(w * 0.06, h * 0.26), w * 0.065, pearlPaint);
    canvas.drawCircle(Offset(w * 0.50, h * 0.11), w * 0.075, pearlPaint);
    canvas.drawCircle(Offset(w * 0.94, h * 0.26), w * 0.065, pearlPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
