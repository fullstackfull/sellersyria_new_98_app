import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The two rings of the house, as faint as a watermark, behind what stands on a dark ground.
class AuraMonogramWidget extends StatelessWidget {
  const AuraMonogramWidget({super.key, this.width});

  final double? width;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: Opacity(
          opacity: .06,
          child: SvgPicture.asset('assets/svg/aura-monogram-ivory.svg',
              width: width),
        ),
      );
}
