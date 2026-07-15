import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';

/// Rule-of-thirds grid drawn over the camera preview.
class GridOverlay extends StatelessWidget {
  const GridOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        size: Size.infinite,
        painter: _GridPainter(),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = AppColors.gridLine
      ..strokeWidth = 0.5;

    final double thirdW = size.width / 3;
    final double thirdH = size.height / 3;

    // Two vertical lines.
    for (int i = 1; i < 3; i++) {
      final double dx = thirdW * i;
      canvas.drawLine(Offset(dx, 0), Offset(dx, size.height), paint);
    }
    // Two horizontal lines.
    for (int i = 1; i < 3; i++) {
      final double dy = thirdH * i;
      canvas.drawLine(Offset(0, dy), Offset(size.width, dy), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GridPainter oldDelegate) => false;
}
