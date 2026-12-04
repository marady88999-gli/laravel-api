// lib/widgets/squareup_logo.dart
import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Square logo: blue "SU" letters + red/blue swoosh ellipse.
/// If [assetPath] is given, it tries to load that image first.
/// If the file is missing, it falls back to the painted logo (no error).
class SquareUpLogo extends StatelessWidget {
  final double size;
  final bool darkBackground; // true = black tile, false = white tile
  final String? assetPath; // e.g. 'assets/images/logo.png'

  const SquareUpLogo({
    super.key,
    this.size = 48,
    this.darkBackground = true,
    this.assetPath,
  });

  @override
  Widget build(BuildContext context) {
    final painted = _PaintedLogo(size: size, darkBackground: darkBackground);

    if (assetPath == null) return painted;

    return SizedBox(
      width: size,
      height: size,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.2),
        child: Image.asset(
          assetPath!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => painted,
        ),
      ),
    );
  }
}

class _PaintedLogo extends StatelessWidget {
  final double size;
  final bool darkBackground;

  const _PaintedLogo({required this.size, required this.darkBackground});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: darkBackground ? Colors.black : Colors.white,
        borderRadius: BorderRadius.circular(size * 0.2),
      ),
      child: CustomPaint(
        painter: _LogoPainter(),
        child: Center(
          child: Text(
            'SU',
            style: TextStyle(
              color: const Color(0xFF1EB5FF),
              fontSize: size * 0.36,
              fontWeight: FontWeight.w900,
              letterSpacing: 1,
            ),
          ),
        ),
      ),
    );
  }
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final rect = Rect.fromCenter(
      center: center,
      width: size.width * 0.92,
      height: size.height * 0.5,
    );

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-math.pi / 7);
    canvas.translate(-center.dx, -center.dy);

    // Thin blue outer ring
    final bluePaint = Paint()
      ..color = const Color(0xFF1EB5FF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.025;
    canvas.drawOval(rect.inflate(size.width * 0.035), bluePaint);

    // Thick red inner swoosh
    final redPaint = Paint()
      ..color = const Color(0xFFEE1C25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.06
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, math.pi * 0.15, math.pi * 1.55, false, redPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Logo + app name, for AppBar / headers.
class SquareUpBrand extends StatelessWidget {
  final double logoSize;
  final Color textColor;
  final String? assetPath;

  const SquareUpBrand({
    super.key,
    this.logoSize = 36,
    this.textColor = Colors.white,
    this.assetPath,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SquareUpLogo(size: logoSize, assetPath: assetPath),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            'SQUAREUP',
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: textColor,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}