import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// A dashed rounded outline: the code chip and the "+ Add owner" chip (DESIGN.md §5).
class DashedBorder extends StatelessWidget {
  const DashedBorder({super.key, required this.child, this.radius = 999, this.color = AppColors.line});

  final Widget child;
  final double radius;
  final Color color;

  @override
  Widget build(BuildContext context) => CustomPaint(foregroundPainter: _DashedPainter(radius, color), child: child);
}

class _DashedPainter extends CustomPainter {
  _DashedPainter(this.radius, this.color);

  final double radius;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final r = radius.clamp(0, size.height / 2).toDouble();
    final path = Path()..addRRect(RRect.fromRectAndRadius((Offset.zero & size).deflate(0.75), Radius.circular(r)));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final PathMetric metric in path.computeMetrics()) {
      for (double d = 0; d < metric.length; d += 8) {
        canvas.drawPath(metric.extractPath(d, d + 4), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedPainter old) => old.radius != radius || old.color != color;
}
