import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/aura_motion.dart';

/// Lets the marks of a drawing grow from their line, one a little after the other, the first time they
/// are seen and whenever [data] is not the same any more. [painted] is asked for every step of the way.
class AuraGrown extends StatefulWidget {
  const AuraGrown({
    super.key,
    required this.data,
    required this.painted,
    this.child,
  });

  final Object data;
  final CustomPainter Function(AuraGrowth growth) painted;
  final Widget? child;

  @override
  State<AuraGrown> createState() => _AuraGrownState();
}

/// How far the marks have grown. Listen to it to be painted again.
class AuraGrowth {
  const AuraGrowth(this.way);

  final Animation<double> way;

  static final int _total = AuraMotion.grow.inMilliseconds +
      22 * AuraMotion.elegant.stagger.inMilliseconds;

  /// How much of itself the [index]th mark has, from 0 to 1.
  double of(int index) {
    final double begins = math.min(index, 22) *
        AuraMotion.elegant.stagger.inMilliseconds /
        _total;
    final double lasts = AuraMotion.grow.inMilliseconds / _total;
    final double way = ((this.way.value - begins) / lasts).clamp(0.0, 1.0);

    return 1 - math.pow(1 - way, 3).toDouble();
  }
}

class _AuraGrownState extends State<AuraGrown>
    with SingleTickerProviderStateMixin {
  late final AnimationController _way = AnimationController(
      vsync: this, duration: Duration(milliseconds: AuraGrowth._total));
  late final AuraGrowth _growth = AuraGrowth(_way);
  bool _isFirst = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isFirst) return;
    _isFirst = false;
    _grow();
  }

  @override
  void didUpdateWidget(AuraGrown old) {
    super.didUpdateWidget(old);
    if (old.data != widget.data) _grow();
  }

  void _grow() => AuraMotion.isReducedByDevice(context)
      ? _way.value = 1
      : _way.forward(from: 0);

  @override
  void dispose() {
    _way.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: widget.painted(_growth), child: widget.child);
}
