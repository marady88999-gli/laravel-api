import 'package:flutter/material.dart';

/// Logo drawn with code, so no image file (assets/images/logo.png) is needed.
class SquareUpLogo extends StatelessWidget {
  final double size;

  const SquareUpLogo({super.key, this.size = 56});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF26A69A), Color(0xFF00695C)],
        ),
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: size * 0.14,
            offset: Offset(0, size * 0.06),
          ),
        ],
      ),
      child: Center(
        child: Container(
          width: size * 0.52,
          height: size * 0.52,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white, width: size * 0.06),
            borderRadius: BorderRadius.circular(size * 0.12),
          ),
          child: Icon(
            Icons.arrow_upward_rounded,
            color: Colors.white,
            size: size * 0.32,
          ),
        ),
      ),
    );
  }
}