// Animated EOG Wave Widget
import 'dart:math';
import 'package:flutter/material.dart';

class EmgWaveWidget extends StatefulWidget {
  final double muscleLevel;
  const EmgWaveWidget({super.key, required this.muscleLevel});

  @override
  State<EmgWaveWidget> createState() => _EmgWaveWidgetState();
}

class _EmgWaveWidgetState extends State<EmgWaveWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          size: const Size(double.infinity, 150),
          painter: EmgPainter(_controller.value, widget.muscleLevel),
        );
      },
    );
  }
}

class EmgPainter extends CustomPainter {
  final double animationValue;
  final double muscleLevel;
  EmgPainter(this.animationValue, this.muscleLevel);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.greenAccent
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final path = Path();
    double midY = size.height / 2;

    path.moveTo(0, midY);

    for (double x = 0; x < size.width; x++) {
      double normalizedX = (x / size.width) * 2 * pi;
      double burst = sin(normalizedX * 8 + animationValue * 10) * muscleLevel;
      path.lineTo(x, midY - burst);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
