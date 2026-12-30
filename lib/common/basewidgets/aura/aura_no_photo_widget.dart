import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// Stands where there is no photograph, or none yet: the sign of a picture, quiet on the ground of a pane, so that by night
/// it is no bright square among the pictures.
class AuraNoPhotoWidget extends StatelessWidget {
  const AuraNoPhotoWidget({super.key, this.width, this.height});

  final double? width;
  final double? height;

  /// How large it stands where nothing says how large.
  static const double _alone = 160;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);

    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        size: Size(width ?? _alone, height ?? _alone),
        painter: _PictureSign(
            ground: palette.surfaceAlt,
            sign: palette.rest.withValues(alpha: .5)),
      ),
    );
  }
}

class _PictureSign extends CustomPainter {
  const _PictureSign({required this.ground, required this.sign});

  final Color ground;
  final Color sign;

  static const IconData _icon = Icons.image_outlined;
  static const double _partOfTheSide = .36;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = ground);
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(_icon.codePoint),
        style: TextStyle(
            fontFamily: _icon.fontFamily,
            fontSize: size.shortestSide * _partOfTheSide,
            height: 1,
            color: sign),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter
      ..paint(canvas, painter.size.center(-size.center(Offset.zero)) * -1)
      ..dispose();
  }

  @override
  bool shouldRepaint(_PictureSign old) =>
      old.ground != ground || old.sign != sign;
}
