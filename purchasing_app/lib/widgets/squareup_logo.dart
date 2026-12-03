// lib/widgets/squareup_logo.dart
import 'package:flutter/material.dart';

/// Logo (SP) from assets/images/logo.png
class SquareUpLogo extends StatelessWidget {
  final double size;

  const SquareUpLogo({
    super.key,
    this.size = 48,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.2),
      child: Image.asset(
        'assets/images/logo.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
      ),
    );
  }
}

/// Logo + app name, for AppBar / headers.
class SquareUpBrand extends StatelessWidget {
  final double logoSize;
  final Color textColor;

  const SquareUpBrand({
    super.key,
    this.logoSize = 36,
    this.textColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SquareUpLogo(size: logoSize),
        const SizedBox(width: 10),
        Text(
          'SQUAREUP',
          style: TextStyle(
            color: textColor,
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.4,
          ),
        ),
      ],
    );
  }
}