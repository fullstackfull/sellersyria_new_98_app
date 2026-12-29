import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_spoken.dart';
import 'package:syriacosmeticsmanger/theme/aura_glass.dart';
import 'package:syriacosmeticsmanger/theme/aura_light.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';
import 'package:syriacosmeticsmanger/theme/aura_motion.dart';

/// One place of the bar at the foot of the app.
class AuraNavPlace {
  const AuraNavPlace({required this.icon, required this.label, this.count});

  final IconData icon;
  final String label;

  /// How many things wait there. None and null show nothing.
  final int? count;
}

/// The bar at the foot of the app: glass that floats over the page, a word under every sign, and one
/// lamp that travels to the sign that was chosen. The same bar serves a shop and the administration of
/// the platform. What scrolls under it sinks into the ground before it reaches the glass.
class AuraNavBarWidget extends StatefulWidget {
  const AuraNavBarWidget({
    super.key,
    required this.places,
    required this.currentIndex,
    required this.onTap,
  });

  final List<AuraNavPlace> places;
  final int currentIndex;
  final ValueChanged<int> onTap;

  static const double height = 72;
  static const double lamp = 44;
  static const double _inset = 6;
  static const double _shade = 34;
  static const double _mostWidth = 460;

  @override
  State<AuraNavBarWidget> createState() => _AuraNavBarWidgetState();
}

class _AuraNavBarWidgetState extends State<AuraNavBarWidget>
    with SingleTickerProviderStateMixin {
  /// Where the lamp is, counted in places. It can be called back on its way.
  late final AnimationController _lamp = AnimationController.unbounded(
      vsync: this, value: widget.currentIndex.toDouble());

  @override
  void didUpdateWidget(AuraNavBarWidget old) {
    super.didUpdateWidget(old);
    if (old.currentIndex == widget.currentIndex) return;
    final double goal = widget.currentIndex.toDouble();
    if (AuraMotion.isReducedByDevice(context)) {
      _lamp
        ..stop()
        ..value = goal;
      return;
    }
    _lamp.follow(goal, AuraMotion.tight);
  }

  @override
  void dispose() {
    _lamp.dispose();
    super.dispose();
  }

  void _choose(int index) {
    if (index != widget.currentIndex) AuraHaptics.selection();
    widget.onTap(index);
  }

  @override
  Widget build(BuildContext context) {
    final double foot = MediaQuery.paddingOf(context).bottom;

    return CustomPaint(
      painter: _GroundUnderTheBar(AuraLight.of(context).ground.last),
      child: Padding(
        padding: EdgeInsets.fromLTRB(14, 0, 14, math.max(foot, 12)),
        child: Align(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(maxWidth: AuraNavBarWidget._mostWidth),
            child: AuraGlass(
              corners: BorderRadius.circular(AuraNavBarWidget.height / 2),
              child: Material(
                type: MaterialType.transparency,
                child: Container(
                  height: AuraNavBarWidget.height,
                  padding: const EdgeInsets.symmetric(
                      horizontal: AuraNavBarWidget._inset),
                  child: CustomPaint(
                    painter: _TravellingLamp(
                      at: _lamp,
                      places: widget.places.length,
                      light: AuraLight.of(context),
                      isRtl: Directionality.of(context) == TextDirection.rtl,
                    ),
                    child: Row(children: <Widget>[
                      for (final (int index, AuraNavPlace place)
                          in widget.places.indexed)
                        Expanded(
                          child: _Place(
                            place: place,
                            index: index,
                            lamp: _lamp,
                            isSelected: index == widget.currentIndex,
                            onTap: () => _choose(index),
                          ),
                        ),
                    ]),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The ground comes up from the foot of the screen and hides what lies around and behind the bar.
class _GroundUnderTheBar extends CustomPainter {
  const _GroundUnderTheBar(this.ground);

  final Color ground;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect shade =
        Rect.fromLTRB(0, -AuraNavBarWidget._shade, size.width, size.height);
    canvas.drawRect(
        shade,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const <double>[0, .3, .62],
            colors: <Color>[
              ground.withValues(alpha: 0),
              ground.withValues(alpha: .62),
              ground,
            ],
          ).createShader(shade));
  }

  @override
  bool shouldRepaint(_GroundUnderTheBar old) => old.ground != ground;
}

class _Place extends StatelessWidget {
  const _Place({
    required this.place,
    required this.index,
    required this.lamp,
    required this.isSelected,
    required this.onTap,
  });

  final AuraNavPlace place;
  final int index;
  final AnimationController lamp;
  final bool isSelected;
  final VoidCallback onTap;

  static const double _icon = 23;
  static const double _signs = 26;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);
    final AuraLight light = AuraLight.of(context);
    final int count = place.count ?? 0;

    return Semantics(
      button: true,
      selected: isSelected,
      label: auraSpoken(<String?>[place.label, if (count > 0) '$count']),
      excludeSemantics: true,
      onTap: onTap,
      child: InkResponse(
        onTap: onTap,
        radius: 38,
        highlightColor: Colors.transparent,
        child: SizedBox(
          height: AuraNavBarWidget.height,
          child: AnimatedBuilder(
            animation: lamp,
            builder: (BuildContext context, Widget? words) {
              final double lit = (1 - (lamp.value - index).abs()).clamp(0, 1);

              return Stack(alignment: Alignment.topCenter, children: <Widget>[
                Positioned(top: 49, left: 0, right: 0, child: words!),
                Positioned(
                  top: _signs - _icon / 2,
                  child: Icon(place.icon,
                      size: _icon,
                      color: Color.lerp(palette.text, light.onLamp, lit)),
                ),
                if (count > 0)
                  Positioned(
                    top: 3,
                    child: Transform.translate(
                      offset: Offset(
                          lerpDouble(15, 20, lit)! *
                              (Directionality.of(context) == TextDirection.rtl
                                  ? -1
                                  : 1),
                          0),
                      child: _Badge(count: count, lit: lit),
                    ),
                  ),
              ]);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  place.label,
                  maxLines: 1,
                  textScaler: MediaQuery.textScalerOf(context)
                      .clamp(maxScaleFactor: 1.15),
                  style: AuraType.small.copyWith(
                      height: 1.25,
                      fontWeight:
                          isSelected ? FontWeight.w800 : FontWeight.w500,
                      color: isSelected ? palette.text : palette.secondText),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// How many wait, in figures. A new number swells once.
class _Badge extends StatelessWidget {
  const _Badge({required this.count, required this.lit});

  final int count;
  final double lit;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);
    final AuraLight light = AuraLight.of(context);

    return TweenAnimationBuilder<double>(
      key: ValueKey<int>(count),
      tween: Tween<double>(begin: .5, end: 1),
      duration: AuraMotion.isReducedByDevice(context)
          ? Duration.zero
          : const Duration(milliseconds: 320),
      curve: Curves.easeOutBack,
      builder: (BuildContext context, double size, Widget? child) =>
          Transform.scale(scale: size, child: child),
      child: Container(
        height: 20,
        constraints: const BoxConstraints(minWidth: 20),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Color.lerp(palette.badge, light.onLamp, lit),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          count > 999 ? '999+' : '$count',
          textDirection: TextDirection.ltr,
          textScaler: TextScaler.noScaling,
          style: AuraType.figure(12,
              weight: 700,
              color: Color.lerp(palette.onBadge, light.lamp.first, lit)),
        ),
      ),
    );
  }
}

/// The lamp under the chosen place. The faster it travels the longer it is drawn.
class _TravellingLamp extends CustomPainter {
  _TravellingLamp({
    required this.at,
    required this.places,
    required this.light,
    required this.isRtl,
  }) : super(repaint: at);

  final AnimationController at;
  final int places;
  final AuraLight light;
  final bool isRtl;

  @override
  void paint(Canvas canvas, Size size) {
    final double room = size.width / places;
    final double along = room * (at.value + .5);
    final double diameter = math.min(AuraNavBarWidget.lamp, room - 2);
    final double haste =
        at.isAnimating ? (at.velocity.abs() / 14).clamp(0, 1) : 0;
    final Rect disc = Rect.fromCenter(
        center: Offset(isRtl ? size.width - along : along, _Place._signs),
        width: diameter * (1 + .16 * haste),
        height: diameter * (1 - .1 * haste));

    for (final BoxShadow glow in light.lampShadow) {
      canvas.drawOval(
          disc.shift(glow.offset / 2).inflate(-3),
          Paint()
            ..color = glow.color
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 13));
    }
    canvas
      ..drawOval(disc, Paint()..shader = light.lampGradient.createShader(disc))
      ..drawOval(
          disc.deflate(.5),
          Paint()
            ..style = PaintingStyle.stroke
            ..color = light.lampEdge);
  }

  @override
  bool shouldRepaint(_TravellingLamp old) =>
      old.places != places || old.light != light || old.isRtl != isRtl;
}
