import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:syriacosmeticsmanger/theme/aura_identity.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// What stands somewhere for the shop, and how large: one of its drawings, or its name in words.
typedef StandingMark = ({BrandDrawing? drawing, Size size});

/// The approved mark, from the file made for a pale ground or from the one for a dark ground, never in any other colour and never
/// turned round for a page read from the right.
///
/// It is as large as its room allows. The guide of a brand says how wide its logo stands at least: where the room is less than that
/// the small sign stands there, and where even the sign would be too small, the name of the shop in words.
class AuraLogoWidget extends StatelessWidget {
  const AuraLogoWidget({
    super.key,
    required this.height,
    this.width = double.infinity,
    this.onDark,
    this.isSign = false,
  });

  /// The whole logo at the head of a page, in the room every page keeps for it there.
  const AuraLogoWidget.atTheHead({super.key, this.onDark})
      : height = _headHeight,
        width = _headWidth,
        isSign = false;

  /// The room for the drawing itself, without the clear space around it.
  final double height;
  final double width;

  /// Whether the ground is dark; the page's own brightness says where it is not given.
  final bool? onDark;

  /// Whether the small sign is what is wanted, however much room there is.
  final bool isSign;

  static const double _headHeight = 84;
  static const double _headWidth = 136;

  /// How wide the name in words may be to its height where nothing else says it.
  static const double _wordsShape = 2.4;

  /// How tall it stands at the head of a page, for what is measured from there.
  static double heightAtTheHead({required bool onDark}) =>
      fitted(height: _headHeight, width: _headWidth, onDark: onDark)
          .size
          .height;

  /// What stands in a room of [width] by [height].
  static StandingMark fitted({
    required double height,
    double width = double.infinity,
    required bool onDark,
    bool isSign = false,
  }) =>
      _first(_drawings(onDark: onDark, isSign: isSign),
          (double shape) => math.min(height, width / shape)) ??
      (
        drawing: null,
        size: Size(math.min(width, height * _wordsShape), height)
      );

  /// What stands in a circle [across] wide, as a phone cuts the picture of its launch screen.
  static StandingMark fittedInACircle(double across, {required bool onDark}) =>
      _first(_drawings(onDark: onDark),
          (double shape) => across / math.sqrt(1 + shape * shape)) ??
      (drawing: null, size: Size.zero);

  static List<BrandDrawing> _drawings(
          {required bool onDark, bool isSign = false}) =>
      <BrandDrawing>[
        if (!isSign)
          onDark ? AuraIdentity.logoOnDark : AuraIdentity.logoOnLight,
        onDark ? AuraIdentity.signOnDark : AuraIdentity.signOnLight,
      ];

  /// The first of [drawings] that may stand as [tall] as its shape allows it there. A width that was divided and multiplied again may
  /// miss its least by the last digit.
  static StandingMark? _first(
      List<BrandDrawing> drawings, double Function(double shape) tall) {
    for (final BrandDrawing drawing in drawings) {
      final double height = tall(drawing.shape);
      final double width = height * drawing.shape;
      if (width + precisionErrorTolerance >= drawing.least) {
        return (drawing: drawing, size: Size(width, height));
      }
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final bool isOnDark =
        onDark ?? Theme.of(context).brightness == Brightness.dark;
    final StandingMark mark =
        fitted(height: height, width: width, onDark: isOnDark, isSign: isSign);
    final Size(width: double wide, height: double tall) = mark.size;

    return Semantics(
      image: true,
      label: AuraIdentity.nameIn(AuraType.languageCode),
      excludeSemantics: true,
      child: switch (mark.drawing?.file) {
        null => _InWords(size: mark.size, isOnDark: isOnDark),
        final String file when file.endsWith('.svg') => SvgPicture.asset(file,
            height: tall, width: wide, matchTextDirection: false),
        final String file =>
          Image.asset(file, height: tall, width: wide, fit: BoxFit.contain),
      },
    );
  }
}

/// The name of the shop on two lines, so that it is as large as it can be in a small room.
class _InWords extends StatelessWidget {
  const _InWords({required this.size, required this.isOnDark});

  final Size size;
  final bool isOnDark;

  @override
  Widget build(BuildContext context) => SizedBox.fromSize(
        size: size,
        child: FittedBox(
          child: Text(
            AuraIdentity.nameIn(AuraType.languageCode)
                .replaceFirst(RegExp(r' (?=\S+$)'), '\n'),
            textAlign: TextAlign.center,
            style: AuraType.words(20, FontWeight.w800,
                    isOnDark ? AuraIdentity.inkOnDark : AuraIdentity.inkOnLight)
                .copyWith(height: 1.2),
          ),
        ),
      );
}
