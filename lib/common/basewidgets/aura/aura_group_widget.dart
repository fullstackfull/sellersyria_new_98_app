import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_fair_line_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_figure_text.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// One subject of a page on its own pane: its name, what can be done with it beside the name, and the
/// facts under it.
class AuraGroupWidget extends StatelessWidget {
  const AuraGroupWidget({
    super.key,
    required this.title,
    required this.child,
    this.trailing,
    this.margin = const EdgeInsets.only(bottom: 12),
  });

  final String title;
  final Widget child;
  final Widget? trailing;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    return AuraCardWidget(
      margin: margin,
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 28),
              child: Row(children: <Widget>[
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(title,
                        style: AuraType.title
                            .copyWith(color: AuraPalette.of(context).text)),
                  ),
                ),
                if (trailing != null) trailing!,
              ]),
            ),
            const SizedBox(height: 12),
            child,
          ]),
    );
  }
}

/// A fact and its name on one line: the name gives way, the fact never does.
class AuraFactWidget extends StatelessWidget {
  const AuraFactWidget({
    super.key,
    required this.name,
    this.value,
    this.valueWidget,
    this.isStrong = false,
    this.color,
  });

  final String name;
  final String? value;
  final Widget? valueWidget;

  /// The line everything above it adds up to.
  final bool isStrong;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: AuraFairLineWidget(
        words: Text(name,
            style: isStrong
                ? AuraType.words(15.5, FontWeight.w800, palette.text)
                : AuraType.words(14, FontWeight.w500, palette.mutedText)),
        figure: valueWidget ??
            AuraFigureText(value ?? '',
                maxLines: null,
                align: TextAlign.end,
                size: isStrong ? 24 : 16.5,
                weight: isStrong ? 330 : 450,
                color: color ?? palette.text),
      ),
    );
  }
}
