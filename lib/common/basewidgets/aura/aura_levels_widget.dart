import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_grown.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_texture.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_under_places.dart';
import 'package:syriacosmeticsmanger/theme/aura_light.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';
import 'package:syriacosmeticsmanger/theme/aura_page_transitions.dart';

/// How a part of the stock stands, told by a texture as well as by a colour.
enum AuraLevel { plenty, low, gone }

/// One part of the bar.
@immutable
class AuraLevelPart {
  const AuraLevelPart({
    required this.level,
    required this.count,
    required this.figure,
    required this.name,
    this.onTap,
  });

  final AuraLevel level;
  final int count;

  /// [count] as it is written.
  final String figure;
  final String name;
  final VoidCallback? onTap;
}

/// The whole stock in one bar: plenty, nearly gone, gone. The parts share the width by how many products
/// are in them, and a part that has any never disappears.
class AuraLevelsWidget extends StatelessWidget {
  const AuraLevelsWidget({super.key, required this.parts, this.height = 44});

  final List<AuraLevelPart> parts;
  final double height;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);

    return Column(children: <Widget>[
      ExcludeSemantics(
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: AuraGrown(
            data:
                Object.hashAll(parts.map((AuraLevelPart part) => part.count)),
            painted: (AuraGrowth growth) => _Levels(
              parts: parts,
              palette: palette,
              light: AuraLight.of(context),
              isRtl: Directionality.of(context) == TextDirection.rtl,
              growth: growth,
            ),
          ),
        ),
      ),
      const SizedBox(height: 4),
      AuraUnderPlaces(
        middles: (double width) => <double>[
          for (final (double start, double wide)
              in _Levels.placesOf(parts, Size(width, height)))
            start + wide / 2,
        ],
        children: <Widget>[
          for (final (int index, AuraLevelPart part) in parts.indexed)
            _Part(part: part, isFirst: index == 0),
        ],
      ),
    ]);
  }
}

class _Part extends StatelessWidget {
  const _Part({required this.part, required this.isFirst});

  final AuraLevelPart part;
  final bool isFirst;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);
    final Color ink = switch (part.level) {
      AuraLevel.plenty => palette.success,
      AuraLevel.low => palette.warning,
      AuraLevel.gone => palette.warning,
    };

    return Semantics(
      button: part.onTap != null,
      label: '${part.name}: ${part.figure}',
      excludeSemantics: true,
      onTap: part.onTap,
      child: Material(
        type: MaterialType.transparency,
        child: Builder(
          builder: (BuildContext pressed) => InkWell(
            borderRadius: BorderRadius.circular(AuraShape.inner),
            highlightColor: Colors.transparent,
            onTap: part.onTap == null
                ? null
                : () {
                    AuraHaptics.light();
                    AuraOpening.touched(pressed);
                    part.onTap!();
                  },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: AuraShape.touch),
                child: Column(
                  crossAxisAlignment: isFirst
                      ? CrossAxisAlignment.start
                      : CrossAxisAlignment.center,
                  children: <Widget>[
                    AuraCountWidget(part.figure,
                        size: 26,
                        align: isFirst
                            ? AlignmentDirectional.centerStart
                            : AlignmentDirectional.center),
                    Text(part.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: isFirst ? null : TextAlign.center,
                        style: AuraType.label.copyWith(color: ink)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Levels extends CustomPainter {
  _Levels({
    required this.parts,
    required this.palette,
    required this.light,
    required this.isRtl,
    required this.growth,
  }) : super(repaint: growth.way);

  final List<AuraLevelPart> parts;
  final AuraPalette palette;
  final AuraLight light;
  final bool isRtl;
  final AuraGrowth growth;

  static const double _gap = 4;
  static const double _rim = 5;

  /// Where each part begins and how wide it is, from the start of the bar. One without a product has no width.
  static List<(double, double)> placesOf(
      List<AuraLevelPart> parts, Size size) {
    final int whole =
        parts.fold(0, (int sum, AuraLevelPart part) => sum + part.count);
    final int shown =
        parts.where((AuraLevelPart part) => part.count > 0).length;
    final double least = (size.height - _rim * 2) * .72;
    final double free =
        size.width - _rim * 2 - _gap * (shown - 1) - least * shown;

    final List<(double, double)> places = <(double, double)>[];
    double along = _rim;
    for (final AuraLevelPart part in parts) {
      final double wide =
          part.count == 0 ? 0 : least + free * part.count / whole;
      places.add((along, wide));
      if (wide > 0) along += wide + _gap;
    }
    return places;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final Rect box = Offset.zero & size;
    final Radius round = Radius.circular(size.height / 2);
    canvas
      ..drawRRect(
          RRect.fromRectAndRadius(box, round), Paint()..color = palette.fill)
      ..drawRRect(
          RRect.fromRectAndRadius(box.deflate(.5), round),
          Paint()
            ..style = PaintingStyle.stroke
            ..color = palette.border);

    final Rect hollow = box.deflate(_rim);
    for (final (int index, (double start, double wide))
        in placesOf(parts, size).indexed) {
      if (wide <= 0) continue;
      final double grown = wide * growth.of(index * 4);
      _part(
          canvas,
          Rect.fromLTWH(isRtl ? size.width - start - grown : start, hollow.top,
              math.max(grown, 0), hollow.height),
          parts[index].level);
    }
  }

  void _part(Canvas canvas, Rect box, AuraLevel level) {
    final RRect shape = RRect.fromRectAndRadius(
        box, Radius.circular(math.min(box.width, box.height) / 2));
    switch (level) {
      case AuraLevel.plenty:
        canvas.drawRRect(
            shape,
            Paint()
              ..shader = LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: light.liquid.sublist(1),
              ).createShader(box));
      case AuraLevel.low:
        canvas.drawRRect(shape, Paint()..color = palette.accent);
      case AuraLevel.gone:
        canvas
          ..drawRRect(
              shape, AuraTexture.hatch(palette.accent, line: 2, step: 6))
          ..drawRRect(
              shape.deflate(.75),
              Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 1.5
                ..color = palette.accent);
    }
  }

  @override
  bool shouldRepaint(_Levels old) =>
      old.parts != parts || old.palette != palette || old.isRtl != isRtl;
}
