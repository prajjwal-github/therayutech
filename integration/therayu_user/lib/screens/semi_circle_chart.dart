import 'dart:math';
import 'package:flutter/material.dart';
import 'package:therayu_user/screens/semi_circle_chart.dart';

class SemiCircleChart extends StatelessWidget {
  final double percentage; // 0 to 100
  final Color activeColor;
  final Color inactiveColor;
  final double size;

  const SemiCircleChart({
    super.key,
    required this.percentage,
    required this.activeColor,
    this.inactiveColor = const Color(0xffE0E0E0),
    this.size = 140,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size / 2,
      child: CustomPaint(
        painter: _SemiCirclePainter(
          percentage: percentage,
          activeColor: activeColor,
          inactiveColor: inactiveColor,
        ),
      ),
    );
  }
}

class _SemiCirclePainter extends CustomPainter {
  final double percentage;
  final Color activeColor;
  final Color inactiveColor;

  _SemiCirclePainter({
    required this.percentage,
    required this.activeColor,
    required this.inactiveColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final strokeWidth = 12.0;
    final center = Offset(size.width / 2, size.height);
    final radius = size.width / 2;

    final bgPaint = Paint()
      ..color = inactiveColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final fgPaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    // Background arc
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      pi,
      pi,
      false,
      bgPaint,
    );

    // Foreground arc
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      pi,
      pi * (percentage / 100),
      false,
      fgPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
