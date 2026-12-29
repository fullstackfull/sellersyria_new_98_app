import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_haptics.dart';
import 'package:syriacosmeticsmanger/theme/aura_light.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';
import 'package:syriacosmeticsmanger/theme/aura_motion.dart';

/// Something that is asked for or not, together with others: its picture, its name, and whether it is on.
@immutable
class AuraTick {
  const AuraTick({
    required this.name,
    required this.isOn,
    required this.onChanged,
    this.icon,
    this.mark,
  });

  final String name;
  final bool isOn;
  final ValueChanged<bool> onChanged;
  final IconData? icon;

  /// Instead of [icon], for what has a mark of its own, such as the state of an order.
  final Widget? mark;
}

/// Tiles of which any number may be on, two to a line. For one of several there is `AuraSegmentsWidget`,
/// for a long list of words `AuraFilterPartWidget`.
class AuraTickTilesWidget extends StatelessWidget {
  const AuraTickTilesWidget({super.key, required this.ticks});

  final List<AuraTick> ticks;

  static const double _gap = 8;
  static const double _narrowest = 132;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (BuildContext context, BoxConstraints room) {
          final double narrowest =
              MediaQuery.textScalerOf(context).scale(_narrowest);
          final int inALine =
              ticks.length > 1 && room.maxWidth >= narrowest * 2 + _gap ? 2 : 1;

          return Column(spacing: _gap, children: <Widget>[
            for (int first = 0; first < ticks.length; first += inALine)
              IntrinsicHeight(
                child: Row(
                  spacing: _gap,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    for (int at = first; at < first + inALine; at++)
                      Expanded(
                          child: at < ticks.length
                              ? _Tile(ticks[at])
                              : const SizedBox.shrink()),
                  ],
                ),
              ),
          ]);
        },
      );
}

class _Tile extends StatelessWidget {
  const _Tile(this.tick);

  final AuraTick tick;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);
    final bool isOn = tick.isOn;
    final Duration takes = AuraMotion.of(context).duration;
    final BorderRadius shape = BorderRadius.circular(18);

    void change() {
      AuraHaptics.selection();
      tick.onChanged(!isOn);
    }

    return Semantics(
      container: true,
      button: true,
      checked: isOn,
      label: tick.name,
      excludeSemantics: true,
      onTap: change,
      child: Stack(
        clipBehavior: Clip.none,
        fit: StackFit.passthrough,
        children: <Widget>[
          AnimatedContainer(
            duration: takes,
            curve: AuraMotion.curve,
            constraints: const BoxConstraints(minHeight: 54),
            decoration: BoxDecoration(
              borderRadius: shape,
              color:
                  isOn ? palette.accent.withValues(alpha: .16) : palette.fill,
              border: Border.all(
                  width: 1.4,
                  color: isOn ? palette.accent : Colors.transparent),
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: change,
                borderRadius: shape,
                highlightColor: Colors.transparent,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                  child: Row(children: <Widget>[
                    if (tick.mark != null || tick.icon != null) ...<Widget>[
                      tick.mark ??
                          Icon(tick.icon,
                              size: 20,
                              color:
                                  isOn ? palette.warning : palette.secondText),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: Text(tick.name,
                          style: AuraType.label.copyWith(
                              height: 1.3,
                              color: isOn ? palette.text : palette.secondText)),
                    ),
                  ]),
                ),
              ),
            ),
          ),
          PositionedDirectional(
            top: -5,
            end: -3,
            child: AnimatedScale(
              scale: isOn ? 1 : 0,
              duration: takes,
              curve: AuraMotion.curve,
              child: const _Check(),
            ),
          ),
        ],
      ),
    );
  }
}

/// The small lit disc on the corner of what is on.
class _Check extends StatelessWidget {
  const _Check();

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: AuraLight.lampOf(AuraLight.sandLamp)),
        child: const Padding(
          padding: EdgeInsets.all(3),
          child: Icon(Icons.check_rounded,
              size: 14, color: AuraLight.onSandLamp),
        ),
      );
}
