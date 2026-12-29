import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// The days a list or a figure is about: which they are, how to choose others and the way back to all
/// of them.
class AuraDaysWidget extends StatelessWidget {
  const AuraDaysWidget({
    super.key,
    required this.from,
    required this.to,
    required this.onPick,
    required this.onClear,
    this.padding = const EdgeInsets.symmetric(horizontal: 12),
  });

  final DateTime? from;
  final DateTime? to;
  final VoidCallback onPick;
  final VoidCallback onClear;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);
    final bool isChosen = from != null && to != null;

    return Padding(
      padding: padding,
      child: Row(children: <Widget>[
        Flexible(
          child: TextButton.icon(
            onPressed: onPick,
            style: TextButton.styleFrom(
                foregroundColor: palette.primary,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                minimumSize: const Size(AuraShape.touch, AuraShape.touch)),
            icon: const Icon(Icons.date_range_rounded, size: 19),
            label: Text(
                isChosen
                    ? DayNames.range(context, from!, to!)
                    : getTranslated('any_date', context)!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AuraType.words(14, FontWeight.w600)),
          ),
        ),
        if (from != null || to != null)
          IconButton(
            tooltip: getTranslated('clear_filter', context),
            onPressed: onClear,
            icon: Icon(Icons.close_rounded, size: 20, color: palette.mutedText),
          ),
      ]),
    );
  }
}
