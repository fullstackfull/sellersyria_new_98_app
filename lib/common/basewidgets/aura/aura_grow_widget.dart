import 'package:flutter/widgets.dart';
import 'package:syriacosmeticsmanger/theme/aura_motion.dart';

/// Lets the room of something that changes its height follow it, and gives it the room at once where the
/// phone asks for less movement.
class AuraGrowWidget extends StatelessWidget {
  const AuraGrowWidget(
      {super.key, this.child, this.alignment = Alignment.topCenter});

  final Widget? child;

  /// The side that stays where it is.
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) => AuraMotion.isReducedByDevice(context)
      ? child ?? const SizedBox.shrink()
      : AnimatedSize(
          duration: AuraMotion.of(context).duration,
          curve: AuraMotion.curve,
          alignment: alignment,
          child: child,
        );
}
