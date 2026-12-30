import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/aura_light.dart';
import 'package:syriacosmeticsmanger/theme/aura_motion.dart';

/// The ground behind the head of a page once something has scrolled under it, so that neither the clock
/// of the phone nor the name of the page lies on a row. For the `flexibleSpace` of a title bar.
class AuraHeadShadeWidget extends StatelessWidget {
  const AuraHeadShadeWidget({super.key});

  /// How far above the foot of the bar the ground begins to go out.
  static const double _fade = 8;

  @override
  Widget build(BuildContext context) {
    final Color ground = AuraLight.of(context).ground.first;
    final bool isOverSomething = context
            .dependOnInheritedWidgetOfExactType<FlexibleSpaceBarSettings>()
            ?.isScrolledUnder ??
        false;

    return AnimatedOpacity(
      opacity: isOverSomething ? 1 : 0,
      duration: AuraMotion.isReducedByDevice(context)
          ? Duration.zero
          : AuraMotion.lightIn,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints room) => DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: <double>[1 - _fade / math.max(_fade, room.maxHeight), 1],
              colors: <Color>[ground, ground.withValues(alpha: 0)],
            ),
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}
