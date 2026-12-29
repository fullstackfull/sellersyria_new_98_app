import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// The flag of a country by its two letters, on a small card with an edge, so that a white one does not melt into the page.
class AuraFlagWidget extends StatelessWidget {
  const AuraFlagWidget({super.key, required this.code, this.width = 24});

  final String code;
  final double width;

  @override
  Widget build(BuildContext context) {
    final BorderRadius round = BorderRadius.circular(width * .18);

    return ExcludeSemantics(
      child: Container(
        width: width,
        height: width * .68,
        clipBehavior: Clip.antiAlias,
        foregroundDecoration: BoxDecoration(
          borderRadius: round,
          border: Border.all(color: AuraPalette.of(context).strongBorder),
        ),
        decoration: BoxDecoration(borderRadius: round),
        child: Image.asset(
          'flags/${code.toLowerCase()}.png',
          package: 'country_code_picker',
          fit: BoxFit.cover,
          cacheWidth: (width * MediaQuery.devicePixelRatioOf(context)).ceil(),
          errorBuilder: (_, __, ___) =>
              ColoredBox(color: AuraPalette.of(context).fill),
        ),
      ),
    );
  }
}
