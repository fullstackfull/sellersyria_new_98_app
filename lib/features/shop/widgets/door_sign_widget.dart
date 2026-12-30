import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/shop/helper/door_of_the_shop.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_light.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';
import 'package:syriacosmeticsmanger/theme/aura_motion.dart';

/// The sign that hangs in the door of the shop: lit while customers can order, and turned over on its
/// cord when they cannot.
class DoorSignWidget extends StatelessWidget {
  const DoorSignWidget({super.key, required this.door, this.isTurning = false});

  final ShopDoor door;

  /// Whether it is seen turning when it first appears, where the turning is what the page is about.
  final bool isTurning;

  static const double _cord = 26;
  static const Size _board = Size(118, 46);

  bool get _isLit => door == ShopDoor.open || door == ShopDoor.awaySoon;

  @override
  Widget build(BuildContext context) {
    final double side = _isLit ? 0 : 1;

    return Semantics(
      label: getTranslated(_words(isLit: _isLit), context),
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: isTurning ? 1 - side : side, end: side),
        duration: AuraMotion.isReducedByDevice(context)
            ? Duration.zero
            : const Duration(milliseconds: 720),
        curve: AuraMotion.travel,
        builder: (BuildContext context, double turned, _) {
          final bool isFront = turned < .5;
          final double angle = (isFront ? turned : turned - 1) * math.pi;

          return CustomPaint(
            painter: _Cords(AuraPalette.of(context).accent),
            child: Padding(
              padding: const EdgeInsets.only(top: _cord),
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, .0016)
                  ..rotateY(angle),
                child: _side(context, isLit: isFront),
              ),
            ),
          );
        },
      ),
    );
  }

  String _words({required bool isLit}) => isLit
      ? 'shop_is_open'
      : door == ShopDoor.away
          ? 'shop_is_away'
          : 'shop_is_closed';

  Widget _side(BuildContext context, {required bool isLit}) => Container(
        width: _board.width,
        height: _board.height,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: isLit ? AuraLight.lampOf(AuraLight.sandLamp) : null,
          color: isLit ? null : AuraPalette.dark.surfaceAlt,
          border: Border.all(
              color: isLit
                  ? Colors.transparent
                  : AuraPalette.dark.accentBright.withValues(alpha: .7)),
          boxShadow: const <BoxShadow>[
            BoxShadow(
                color: Color(0x59000000), blurRadius: 14, offset: Offset(0, 6)),
          ],
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(getTranslated(_words(isLit: isLit), context)!,
              style: AuraType.words(17, FontWeight.w800,
                  isLit ? AuraLight.onSandLamp : AuraPalette.dark.text)),
        ),
      );
}

/// The two halves of the cord, from the nail to the corners of the board.
class _Cords extends CustomPainter {
  const _Cords(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset nail = Offset(size.width / 2, 4);
    final Paint cord = Paint()
      ..color = color
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(nail, Offset(size.width * .16, DoorSignWidget._cord + 2), cord)
      ..drawLine(nail, Offset(size.width * .84, DoorSignWidget._cord + 2), cord)
      ..drawCircle(nail, 3.4, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_Cords old) => old.color != color;
}
