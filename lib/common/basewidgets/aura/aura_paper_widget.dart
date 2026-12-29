import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_haptics.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';
import 'package:syriacosmeticsmanger/theme/aura_page_transitions.dart';

/// One of many in a list, on a paper that nothing shines through: under a card that is pushed aside there
/// is light, and a hundred glass panes over each other would be slow. The page it opens grows out of it.
class AuraPaperWidget extends StatelessWidget {
  const AuraPaperWidget({
    super.key,
    required this.child,
    this.onTap,
    this.corner = AuraShape.card,
    this.margin = EdgeInsets.zero,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double corner;
  final EdgeInsetsGeometry margin;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Padding(
        padding: margin,
        child: DecoratedBox(
          decoration: AuraShape.paper(context, corner: corner),
          child: Material(
            type: MaterialType.transparency,
            child: Builder(
              builder: (BuildContext paper) => InkWell(
                borderRadius: BorderRadius.circular(corner),
                highlightColor: Colors.transparent,
                onTap: onTap == null
                    ? null
                    : () {
                        AuraHaptics.light();
                        AuraOpening.touched(paper);
                        onTap!();
                      },
                child: Padding(padding: padding, child: child),
              ),
            ),
          ),
        ),
      );
}
