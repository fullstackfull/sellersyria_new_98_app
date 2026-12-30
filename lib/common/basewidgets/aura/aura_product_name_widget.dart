import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_name_text.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// What a product is called, in full, and under it who makes it, on a line of its own because the two
/// are often written in different directions.
class AuraProductNameWidget extends StatelessWidget {
  const AuraProductNameWidget({
    super.key,
    required this.name,
    this.brand,
    this.maxLines = 2,
    this.style,
  });

  final String? name;
  final String? brand;
  final int maxLines;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);
    final String maker = brand?.trim() ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        AuraNameText(auraProductName(name),
            maxLines: maxLines,
            style: (style ?? AuraType.label)
                .copyWith(height: 1.35, color: style?.color ?? palette.text)),
        if (maker.isNotEmpty)
          AuraNameText(maker,
              maxLines: 1,
              style: AuraType.note
                  .copyWith(height: 1.35, color: palette.mutedText)),
      ],
    );
  }
}
