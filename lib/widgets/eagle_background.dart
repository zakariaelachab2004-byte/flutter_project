import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class EagleBackground extends StatelessWidget {
  final Widget child;
  final bool compact;

  const EagleBackground({super.key, required this.child, this.compact = false});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppTheme.background,
                AppTheme.backgroundSecondary,
                Color(0xFF00351F),
              ],
            ),
          ),
        ),
        Positioned(
          right: -120,
          top: compact ? -80 : -40,
          child: Opacity(
            opacity: compact ? 0.06 : 0.12,
            child: CustomPaint(
              size: Size(compact ? 260 : 430, compact ? 260 : 430),
              painter: _EaglePainter(),
            ),
          ),
        ),
        Positioned(
          left: -180,
          bottom: -180,
          child: Container(
            width: 420,
            height: 420,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [Color(0x3300A854), Colors.transparent],
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _EaglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final line = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height * 0.52);
    final body = Path()
      ..moveTo(center.dx, center.dy - size.height * 0.26)
      ..quadraticBezierTo(
        center.dx + 40,
        center.dy - 10,
        center.dx + 18,
        center.dy + size.height * 0.28,
      )
      ..quadraticBezierTo(
        center.dx,
        center.dy + size.height * 0.38,
        center.dx - 18,
        center.dy + size.height * 0.28,
      )
      ..quadraticBezierTo(
        center.dx - 40,
        center.dy - 10,
        center.dx,
        center.dy - size.height * 0.26,
      );
    canvas.drawPath(body, paint);

    for (final side in [-1.0, 1.0]) {
      final wing = Path()
        ..moveTo(center.dx + 12 * side, center.dy - 30)
        ..quadraticBezierTo(
          center.dx + size.width * 0.42 * side,
          center.dy - size.height * 0.33,
          center.dx + size.width * 0.48 * side,
          center.dy - size.height * 0.05,
        )
        ..quadraticBezierTo(
          center.dx + size.width * 0.34 * side,
          center.dy - size.height * 0.10,
          center.dx + 20 * side,
          center.dy + 40,
        )
        ..close();
      canvas.drawPath(wing, paint);

      canvas.drawArc(
        Rect.fromCenter(
          center: center,
          width: size.width * 0.78,
          height: size.height * 0.34,
        ),
        side > 0 ? math.pi * 0.92 : math.pi * 1.08,
        math.pi * 0.42,
        false,
        line,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
