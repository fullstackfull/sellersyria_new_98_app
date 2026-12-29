import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';
import 'package:syriacosmeticsmanger/theme/aura_motion.dart';

/// A ring, and a light that runs round it while the app waits for an answer. With reduced motion the
/// ring stands still, partly lit.
class AuraRingsWidget extends StatefulWidget {
  const AuraRingsWidget({super.key, this.width = 44, this.label});

  final double width;

  /// What is being waited for, for whoever hears the page.
  final String? label;

  @override
  State<AuraRingsWidget> createState() => _AuraRingsWidgetState();
}

class _AuraRingsWidgetState extends State<AuraRingsWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _round =
      AnimationController(vsync: this, duration: const Duration(seconds: 1));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AuraMotion.isReducedByDevice(context)) {
      _round.stop();
    } else if (!_round.isAnimating) {
      _round.repeat();
    }
  }

  @override
  void dispose() {
    _round.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);

    return Semantics(
      label: widget.label,
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.square(widget.width),
          painter: _Ring(
              round: _round, base: palette.strongBorder, light: palette.accent),
        ),
      ),
    );
  }
}

class _Ring extends CustomPainter {
  _Ring({required this.round, required this.base, required this.light})
      : super(repaint: round);

  final Animation<double> round;
  final Color base;
  final Color light;

  /// How much of the ring the light covers, and how thick its line is to its width.
  static const double _lit = .24;
  static const double _thick = .08;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = math.max(2, size.width * _thick);
    final Rect ring = (Offset.zero & size).deflate(line.strokeWidth / 2);
    canvas
      ..drawOval(ring, line..color = base)
      ..drawArc(ring, (round.value - .25) * 2 * math.pi, _lit * 2 * math.pi,
          false, line..color = light);
  }

  @override
  bool shouldRepaint(_Ring old) => old.base != base || old.light != light;
}
