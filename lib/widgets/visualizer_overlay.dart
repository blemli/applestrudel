import 'dart:math';
import 'package:flutter/material.dart';
import '../config/theme.dart';

class VisualizerOverlay extends StatefulWidget {
  final bool isPlaying;

  const VisualizerOverlay({
    super.key,
    this.isPlaying = false,
  });

  @override
  State<VisualizerOverlay> createState() => _VisualizerOverlayState();
}

class _VisualizerOverlayState extends State<VisualizerOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final Random _random = Random();
  List<double> _barHeights = [];

  @override
  void initState() {
    super.initState();
    _barHeights = List.generate(32, (_) => _random.nextDouble());
    _controller = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    )..addListener(_updateBars);

    if (widget.isPlaying) {
      _controller.repeat();
    }
  }

  void _updateBars() {
    if (widget.isPlaying) {
      setState(() {
        for (int i = 0; i < _barHeights.length; i++) {
          final target = _random.nextDouble();
          _barHeights[i] = _barHeights[i] * 0.7 + target * 0.3;
        }
      });
    }
  }

  @override
  void didUpdateWidget(VisualizerOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying && !oldWidget.isPlaying) {
      _controller.repeat();
    } else if (!widget.isPlaying && oldWidget.isPlaying) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: _VisualizerPainter(
          barHeights: _barHeights,
          isPlaying: widget.isPlaying,
          primaryColor: AppColors.neonCyan,
          secondaryColor: AppColors.neonMagenta,
        ),
        size: Size.infinite,
      ),
    );
  }
}

class _VisualizerPainter extends CustomPainter {
  final List<double> barHeights;
  final bool isPlaying;
  final Color primaryColor;
  final Color secondaryColor;

  _VisualizerPainter({
    required this.barHeights,
    required this.isPlaying,
    required this.primaryColor,
    required this.secondaryColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (!isPlaying || barHeights.isEmpty) return;

    final barWidth = size.width / barHeights.length;
    final maxHeight = size.height * 0.4;

    for (int i = 0; i < barHeights.length; i++) {
      final height = barHeights[i] * maxHeight;
      final x = i * barWidth;
      final y = size.height - height;

      final gradient = LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [
          primaryColor.withValues(alpha: 0.3),
          secondaryColor.withValues(alpha: 0.1),
        ],
      );

      final rect = Rect.fromLTWH(x + 2, y, barWidth - 4, height);
      final paint = Paint()
        ..shader = gradient.createShader(rect)
        ..style = PaintingStyle.fill;

      final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(2));
      canvas.drawRRect(rrect, paint);

      final glowPaint = Paint()
        ..color = primaryColor.withValues(alpha: 0.2 * barHeights[i])
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      canvas.drawRRect(rrect, glowPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _VisualizerPainter oldDelegate) {
    return oldDelegate.barHeights != barHeights ||
        oldDelegate.isPlaying != isPlaying;
  }
}
