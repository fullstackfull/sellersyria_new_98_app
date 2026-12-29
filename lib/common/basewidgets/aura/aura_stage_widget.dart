import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_cut.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_pane_widget.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';
import 'package:syriacosmeticsmanger/theme/aura_theme.dart';

/// The pane that leads a page: its first figure and the chart that belongs to it. One to a page.
/// Everything inside wears the colours of the night, by day as well.
class AuraStageWidget extends StatelessWidget {
  const AuraStageWidget({
    super.key,
    required this.child,
    this.buttons = const <Widget>[],
    this.onTap,
    this.padding = const EdgeInsets.all(20),
    this.margin = const EdgeInsets.symmetric(horizontal: 16),
    this.litBy,
    this.sweptBy,
  });

  final Widget child;

  /// Round buttons that lie in the upper corner, which is cut out for them. The first lies outermost.
  final List<Widget> buttons;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final Object? litBy;
  final Object? sweptBy;

  static const double _button = 48;

  @override
  Widget build(BuildContext context) {
    final AuraCut? cut = buttons.isEmpty
        ? null
        : AuraCut(buttons: buttons.length, button: _button);

    final Widget stage = AuraPaneWidget(
      kind: AuraPaneKind.stage,
      corner: AuraShape.stage,
      cut: cut,
      onTap: onTap,
      padding: EdgeInsets.zero,
      litBy: litBy,
      sweptBy: sweptBy,
      child: Theme(
        data:
            auraTheme(Brightness.dark, languageCode: AuraType.languageCode),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: AuraPalette.dark.text),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );

    return Padding(
      padding: margin,
      child: cut == null
          ? stage
          : Stack(children: <Widget>[
              stage,
              PositionedDirectional(
                top: 0,
                end: 0,
                child: Row(
                  spacing: cut.gap,
                  children: <Widget>[
                    for (final Widget button in buttons.reversed)
                      SizedBox.square(dimension: _button, child: button),
                  ],
                ),
              ),
            ]),
    );
  }
}
