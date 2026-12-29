import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The light of the garden: what is a gradient, a glow or an edge and never a word.
///
/// [AuraPalette] holds the plain colours. The two lights hold the same parts, so that a widget asks
/// for the part and never for the hour.
@immutable
class AuraLight {
  const AuraLight._({
    required this.ground,
    required this.fieldAbove,
    required this.fieldBelow,
    required this.pane,
    required this.paper,
    required this.paneShadow,
    required this.paneLamp,
    required this.edgeLamp,
    required this.edgeAbove,
    required this.edgeBelow,
    required this.stage,
    required this.stageAbove,
    required this.stageBelow,
    required this.flash,
    required this.lamp,
    required this.onLamp,
    required this.lampEdge,
    required this.lampShadow,
    required this.sheet,
    required this.glass,
    required this.glassEdge,
    required this.veil,
    required this.bar,
    required this.chosenBar,
    required this.liquid,
    required this.goal,
  });

  static const AuraLight night = AuraLight._(
    ground: <Color>[Color(0xFF15092E), Color(0xFF15082E), Color(0xFF1C1235)],
    fieldAbove: Color(0x1C7BCDFF),
    fieldBelow: Color(0x38956EE8),
    pane: <Color>[Color(0x5C5C38A3), Color(0x752D244F), Color(0x8F22193E)],
    paper: <Color>[Color(0xFF2D2350), Color(0xFF20173A), Color(0xFF1C1336)],
    paneShadow: <BoxShadow>[],
    paneLamp: Color(0x0DA4DBFA),
    edgeLamp: Color(0xB3C8EAFE),
    edgeAbove: Color(0x2BE0D4F8),
    edgeBelow: Color(0x0DE0D4F8),
    stage: <Color>[Color(0x5C5C38A3), Color(0x752D244F), Color(0x8F22193E)],
    stageAbove: Color(0x0FA4DBFA),
    stageBelow: Color(0x00000000),
    flash: Color(0x2BBBE5FD),
    lamp: sandLamp,
    onLamp: onSandLamp,
    lampEdge: Color(0x80E7F6FE),
    lampShadow: <BoxShadow>[
      BoxShadow(
          color: Color(0x737BCDFF),
          blurRadius: 54,
          spreadRadius: -16,
          offset: Offset(0, 14)),
    ],
    sheet: <Color>[Color(0xFF4B2986), Color(0xFF3D246C)],
    glass: Color(0x9E30234F),
    glassEdge: Color(0x33F0E5FF),
    veil: Color(0x9E0A031B),
    bar: <Color>[Color(0xFFC3A0FD), Color(0xFF6E3ACB)],
    chosenBar: <Color>[Color(0xFFD3EEFE), Color(0xFF8BCFF8), Color(0xFF26ABF2)],
    liquid: <Color>[Color(0xFFF1E4FE), Color(0xFFC3A0FD), Color(0xFF5F31B1)],
    goal: <Color>[Color(0xFF7B3FE5), Color(0xFFC3A0FD)],
  );

  static const AuraLight day = AuraLight._(
    ground: <Color>[Color(0xFFF8F5FD), Color(0xFFEBE8F8), Color(0xFFE5E0F5)],
    fieldAbove: Color(0xB3CCECFF),
    fieldBelow: Color(0xB8CDC0EC),
    pane: <Color>[Color(0xF0FFFFFF), Color(0xD1F6F6FC), Color(0xC7F7F6FE)],
    paper: <Color>[Color(0xFFFEFEFE), Color(0xFFF6F4FD), Color(0xFFF7F6FD)],
    paneShadow: <BoxShadow>[
      BoxShadow(
          color: Color(0x404B2390),
          blurRadius: 36,
          spreadRadius: -26,
          offset: Offset(0, 26)),
      BoxShadow(color: Color(0x0D4A248F), blurRadius: 1, offset: Offset(0, 1)),
    ],
    paneLamp: Color(0x33E8F6FE),
    edgeLamp: Color(0xFFFFFFFF),
    edgeAbove: Color(0xF2FFFFFF),
    edgeBelow: Color(0x1A4A248F),
    stage: <Color>[Color(0xFF3D226D), Color(0xFF271D44), Color(0xFF21163D)],
    stageAbove: Color(0x1FA4DBFA),
    stageBelow: Color(0x57956EE8),
    flash: Color(0x57A3DAFB),
    lamp: <Color>[Color(0xFF753AE1), Color(0xFF5B27B1), Color(0xFF7B3FE4)],
    onLamp: Color(0xFFF7F5FD),
    lampEdge: Color(0x29FFFFFF),
    lampShadow: <BoxShadow>[
      BoxShadow(
          color: Color(0x997B3FE4),
          blurRadius: 40,
          spreadRadius: -18,
          offset: Offset(0, 26)),
    ],
    sheet: <Color>[Color(0xFFFFFFFF), Color(0xFFF8F4FE)],
    glass: Color(0xA8FFFFFF),
    glassEdge: Color(0xE6FFFFFF),
    veil: Color(0x612D2250),
    bar: <Color>[Color(0xFF936EE0), Color(0xFFCFBDF1)],
    chosenBar: <Color>[Color(0xFF107DC0), Color(0xFF1BA0E7), Color(0xFF3BB9FF)],
    liquid: <Color>[Color(0xFF8E63E7), Color(0xFF7F48E4), Color(0xFF56279F)],
    goal: <Color>[Color(0xFF622FB9), Color(0xFF936EE0)],
  );

  /// The one solid lit card of a page burns in sand by day as well.
  static const List<Color> sandLamp = <Color>[
    Color(0xFFD3EEFE),
    Color(0xFF8BCFF8),
    Color(0xFF26ABF2),
  ];
  static const Color onSandLamp = Color(0xFF281E44);

  static AuraLight of(BuildContext context) =>
      inBrightness(Theme.of(context).brightness);

  static AuraLight inBrightness(Brightness brightness) =>
      brightness == Brightness.dark ? night : day;

  final List<Color> ground;
  final Color fieldAbove;
  final Color fieldBelow;

  final List<Color> pane;

  /// [pane] where nothing may shine through: under a row that is pushed aside, behind a bar.
  final List<Color> paper;
  final List<BoxShadow> paneShadow;

  /// The light of the lamp in the ceiling on the face of a pane and on its upper edge.
  final Color paneLamp;
  final Color edgeLamp;
  final Color edgeAbove;
  final Color edgeBelow;

  /// The pane that leads a page: a piece of the night, by day as well.
  final List<Color> stage;
  final Color stageAbove;
  final Color stageBelow;

  /// What crosses a pane whose figures have changed.
  final Color flash;

  /// The main button and what is chosen.
  final List<Color> lamp;
  final Color onLamp;
  final Color lampEdge;
  final List<BoxShadow> lampShadow;

  final List<Color> sheet;
  final Color glass;
  final Color glassEdge;
  final Color veil;

  final List<Color> bar;
  final List<Color> chosenBar;

  /// The three depths of a liquid in a bottle, from its surface down.
  final List<Color> liquid;
  final List<Color> goal;

  LinearGradient get lampGradient => lampOf(lamp);

  LinearGradient get paneGradient => _downwards(pane);

  LinearGradient get paperGradient => _downwards(paper);

  static LinearGradient _downwards(List<Color> colors) => LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: const <double>[0, .44, 1],
      colors: colors);

  LinearGradient get sheetGradient => LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: const <double>[0, .22],
      colors: sheet);

  LinearGradient get barGradient => LinearGradient(
      begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: bar);

  LinearGradient get chosenBarGradient => LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: const <double>[0, .46, 1],
      colors: chosenBar);

  /// Lamplight falls from the upper left in every language: it is a lamp in the room, not a word.
  static LinearGradient lampOf(List<Color> colors) => LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      stops: const <double>[0, .46, 1],
      transform: const _Slanting(),
      colors: colors);
}

/// Lays a gradient that runs from left to right at a slope of sixty degrees and lets it reach both
/// corners exactly, whatever the box: on a disc as on a button as wide as the page.
class _Slanting extends GradientTransform {
  const _Slanting();

  static const double _slope = math.pi / 3;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    final double reach =
        (bounds.width * math.cos(_slope) + bounds.height * math.sin(_slope)) /
            math.max(bounds.width, 1e-3);
    final Offset middle = bounds.center;

    return Matrix4.translationValues(middle.dx, middle.dy, 0)
      ..rotateZ(_slope)
      ..scaleByDouble(reach, reach, 1, 1)
      ..translateByDouble(-middle.dx, -middle.dy, 0, 1);
  }
}
