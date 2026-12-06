import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class RajaVerdeLogo extends StatelessWidget {
  final double fontSize;
  final double letterSpacing;
  final bool compact;

  const RajaVerdeLogo({
    super.key,
    this.fontSize = 22,
    this.letterSpacing = 1.2,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final text = Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: 'RAJA',
            style: TextStyle(
              color: Colors.white,
              fontSize: fontSize,
              height: 1,
              fontWeight: FontWeight.w900,
              letterSpacing: letterSpacing,
            ),
          ),
          TextSpan(
            text: 'VERDE',
            style: TextStyle(
              color: AppTheme.luminousGreen,
              fontSize: fontSize,
              height: 1,
              fontWeight: FontWeight.w900,
              letterSpacing: letterSpacing,
            ),
          ),
        ],
      ),
    );

    if (compact) return text;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        text,
        const SizedBox(height: 4),
        Text(
          'BORN GREEN. FOREVER EAGLE.',
          style: TextStyle(
            color: AppTheme.textSecondary,
            fontSize: fontSize * 0.38,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }
}
