import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// A niche in the wall of the shop, arched above: what is counted or sold stands in it, on a pool of
/// light in the shop's own colour.
class AuraNicheWidget extends StatelessWidget {
  const AuraNicheWidget({
    super.key,
    required this.child,
    this.height = 107,
    this.width,
    this.foot = 18,
    this.glow,
    this.isChosen = false,
  });

  final Widget child;
  final double height;
  final double? width;

  /// The small corners below.
  final double foot;

  /// Another light from below, for what is nearly gone.
  final Color? glow;
  final bool isChosen;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);
    final bool isNight = Theme.of(context).brightness == Brightness.dark;
    final Color light = glow ?? AuraPalette.dark.leaf;

    return LayoutBuilder(builder: (BuildContext context, BoxConstraints room) {
      final double wide = width ?? room.maxWidth;
      final BorderRadius shape = BorderRadius.vertical(
          top: Radius.circular(wide / 2), bottom: Radius.circular(foot));

      return Container(
        width: wide,
        height: height,
        alignment: Alignment.bottomCenter,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: shape,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isNight
                ? const <Color>[Color(0x8013082E), Color(0x992E2250)]
                : const <Color>[Color(0xFFE9E5F8), Color(0xFFF8F4FD)],
          ),
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: shape,
          border: Border.all(
              color: isChosen ? palette.accent : palette.border,
              width: isChosen ? 2 : 1),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.bottomCenter,
              radius: .8,
              colors: <Color>[
                light.withValues(alpha: isNight ? .26 : .2),
                light.withValues(alpha: 0),
              ],
            ),
          ),
          child: SizedBox.expand(
              child: Align(alignment: Alignment.bottomCenter, child: child)),
        ),
      );
    });
  }
}
