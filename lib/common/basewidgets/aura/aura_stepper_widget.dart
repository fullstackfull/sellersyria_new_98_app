import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_round_button_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';
import 'package:syriacosmeticsmanger/theme/aura_motion.dart';

/// How many pieces of a line, with one less and one more at its sides. The number comes from above when it grows and from
/// below when it shrinks, and the hand feels the end it stops at.
class AuraStepperWidget extends StatefulWidget {
  const AuraStepperWidget({
    super.key,
    required this.quantity,
    required this.onChanged,
    this.least = 1,
    this.most,
    this.size = AuraShape.touch,
  });

  final int quantity;

  /// Nothing where the number stands fast.
  final ValueChanged<int>? onChanged;
  final int least;

  /// As many as there are, or nothing where there is no end to them.
  final int? most;
  final double size;

  @override
  State<AuraStepperWidget> createState() => _AuraStepperWidgetState();
}

class _AuraStepperWidgetState extends State<AuraStepperWidget> {
  bool _hasGrown = true;

  bool get _mayShrink =>
      widget.onChanged != null && widget.quantity > widget.least;
  bool get _mayGrow =>
      widget.onChanged != null &&
      (widget.most == null || widget.quantity < widget.most!);

  @override
  void didUpdateWidget(AuraStepperWidget old) {
    super.didUpdateWidget(old);
    if (old.quantity != widget.quantity) {
      _hasGrown = widget.quantity > old.quantity;
    }
  }

  void _take(int quantity) {
    if (quantity == widget.least || quantity == widget.most) {
      AuraHaptics.threshold();
    }
    widget.onChanged!(quantity);
  }

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
            color: AuraPalette.of(context).fill,
            borderRadius: BorderRadius.circular(AuraShape.button)),
        child: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
          AuraRoundButtonWidget(
            icon: Icons.remove_rounded,
            label: getTranslated('decrease', context)!,
            size: widget.size,
            onTap: _mayShrink ? () => _take(widget.quantity - 1) : null,
          ),
          _number(context),
          AuraRoundButtonWidget(
            icon: Icons.add_rounded,
            label: getTranslated('increase', context)!,
            size: widget.size,
            onTap: _mayGrow ? () => _take(widget.quantity + 1) : null,
          ),
        ]),
      );

  Widget _number(BuildContext context) => Semantics(
        liveRegion: true,
        label: '${getTranslated('quantity', context)}: ${widget.quantity}',
        excludeSemantics: true,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 34),
          child: ClipRect(
            child: AnimatedSwitcher(
              duration: AuraMotion.of(context).duration,
              switchInCurve: AuraMotion.curve,
              switchOutCurve: AuraMotion.curve.flipped,
              transitionBuilder: _roll,
              child: Text('${widget.quantity}',
                  key: ValueKey<int>(widget.quantity),
                  textAlign: TextAlign.center,
                  style:
                      AuraType.figure(22, color: AuraPalette.of(context).text)),
            ),
          ),
        ),
      );

  Widget _roll(Widget number, Animation<double> way) {
    final bool isNew = number.key == ValueKey<int>(widget.quantity);
    final double from = isNew == _hasGrown ? -1 : 1;

    return SlideTransition(
      position:
          Tween<Offset>(begin: Offset(0, from), end: Offset.zero).animate(way),
      child: FadeTransition(opacity: way, child: number),
    );
  }
}
