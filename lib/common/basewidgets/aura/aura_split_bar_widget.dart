import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';
import 'package:syriacosmeticsmanger/theme/aura_motion.dart';

/// A whole and its parts, side by side in one bar. The figures are written beside it by whoever shows
/// it: the bar alone says nothing to someone who cannot see colours.
class AuraSplitBarWidget extends StatelessWidget {
  const AuraSplitBarWidget(
      {super.key, required this.parts, this.height = 10});

  final List<(int, Color)> parts;
  final double height;

  @override
  Widget build(BuildContext context) {
    final List<(int, Color)> shown =
        parts.where(((int, Color) part) => part.$1 > 0).toList();

    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AuraShape.button),
        child: SizedBox(
          height: height,
          child: shown.isEmpty
              ? ColoredBox(
                  color: AuraPalette.of(context).surfaceAlt,
                  child: const SizedBox.expand())
              : TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: 1),
                  duration: AuraMotion.of(context).duration,
                  curve: AuraMotion.curve,
                  builder:
                      (BuildContext context, double grown, Widget? child) =>
                          Align(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: 1,
                    child: FractionallySizedBox(
                        widthFactor: grown,
                        alignment: AlignmentDirectional.centerStart,
                        child: child),
                  ),
                  child: Row(children: <Widget>[
                    for (final (int amount, Color color) in shown)
                      Expanded(
                        flex: amount,
                        child: Padding(
                          padding: EdgeInsetsDirectional.only(
                              end: (amount, color) == shown.last ? 0 : 2),
                          child: ColoredBox(
                              color: color, child: const SizedBox.expand()),
                        ),
                      ),
                  ]),
                ),
        ),
      ),
    );
  }
}
