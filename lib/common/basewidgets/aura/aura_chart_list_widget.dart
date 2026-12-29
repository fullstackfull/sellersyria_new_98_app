import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_figure_text.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// One place of a chart in words and figures.
@immutable
class AuraChartLine {
  const AuraChartLine({required this.name, required this.figure, this.note});

  final String name;

  /// As the money writer wrote it.
  final String figure;

  /// What else belongs to the place, such as its orders.
  final String? note;
}

/// A chart as a list, for whoever would rather read it than touch it. The lines stand in the order they
/// are given in, and [order] says which that is.
class AuraChartListWidget extends StatelessWidget {
  const AuraChartListWidget(
      {super.key, required this.lines, required this.order});

  final List<AuraChartLine> lines;
  final String order;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(order, style: AuraType.note.copyWith(color: palette.mutedText)),
        const SizedBox(height: 4),
        for (final (int index, AuraChartLine line)
            in lines.indexed) ...<Widget>[
          if (index > 0) const Divider(height: 1),
          MergeSemantics(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 11),
              child: Row(children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(line.name,
                          style:
                              AuraType.label.copyWith(color: palette.text)),
                      if (line.note != null)
                        Text(line.note!,
                            style: AuraType.note
                                .copyWith(color: palette.mutedText)),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                AuraFigureText(line.figure,
                    size: 17, weight: 450, color: palette.text),
              ]),
            ),
          ),
        ],
      ],
    );
  }
}
