import 'dart:math' as math;
import 'package:flutter/material.dart';

class DotsPainter extends CustomPainter {
  DotsPainter(this.progress, this.color) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final centerY = size.height / 2;
    final spacing = size.width / 4;

    for (var i = 0; i < 3; i++) {
      final wave = math.sin((progress.value + i / 3) * 2 * math.pi);
      final radius = 5.0 + ((wave + 1) / 2) * 7.0;
      final cx = spacing * (i + 1);
      canvas.drawCircle(Offset(cx, centerY), radius, paint);
    }
  }

  @override
  bool shouldRepaint(DotsPainter oldDelegate) => oldDelegate.color != color;
}
