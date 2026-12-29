import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_fair_line_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_pane_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_split_bar_widget.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// What a delivery man earned and where it stands: he can take it, waits for an answer, or has it. Each
/// currency has a picture of its own.
class RiderBalanceWidget extends StatelessWidget {
  const RiderBalanceWidget(
      {super.key,
      required this.name,
      required this.whole,
      required this.parts,
      this.margin = EdgeInsets.zero});

  /// What [whole] is.
  final String name;
  final String whole;

  /// The name of each part, how large it is and how it is written.
  final List<(String, double, String)> parts;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);
    final List<Color> colours = <Color>[
      palette.accent,
      palette.warning,
      palette.success
    ];

    return AuraPaneWidget(
      margin: margin,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(name,
              style: AuraType.note.copyWith(color: palette.secondText)),
          const SizedBox(height: 2),
          AuraFigureText(whole, size: 30),
          const SizedBox(height: 14),
          if (parts.any(((String, double, String) part) => part.$2 > 0))
            AuraSplitBarWidget(parts: <(int, Color)>[
              for (final (int at, (String, double, String) part)
                  in parts.indexed)
                ((part.$2 * 1000).round(), colours[at]),
            ]),
          const SizedBox(height: 6),
          for (final (int at, (String, double, String) part) in parts.indexed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: AuraFairLineWidget(
                words: Row(spacing: 9, children: <Widget>[
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                        color: colours[at],
                        borderRadius: BorderRadius.circular(3)),
                  ),
                  Flexible(
                    child: Text(part.$1,
                        style: AuraType.note
                            .copyWith(color: palette.secondText)),
                  ),
                ]),
                figure: AuraFigureText(part.$3, size: 17),
              ),
            ),
        ],
      ),
    );
  }
}
