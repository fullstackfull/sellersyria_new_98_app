import 'dart:async';

import 'package:flutter/material.dart';

/// What a finger reads on a chart just now.
@immutable
class AuraReading {
  const AuraReading(
      {required this.place, required this.onChosen, required this.onLetGo});

  /// The bar under the finger, or null while the whole is shown.
  final int? place;

  /// For the chart: a bar was touched, and the finger has left.
  final ValueChanged<int> onChosen;
  final VoidCallback onLetGo;

  bool get isUnderFinger => place != null;
}

/// A chart and the figure over it, that tells one bar while a finger reads it and the whole again a
/// moment after the finger has left.
class AuraReadingWidget extends StatefulWidget {
  const AuraReadingWidget({super.key, required this.builder});

  final Widget Function(BuildContext context, AuraReading reading) builder;

  static const Duration stays = Duration(milliseconds: 1100);

  @override
  State<AuraReadingWidget> createState() => _AuraReadingWidgetState();
}

class _AuraReadingWidgetState extends State<AuraReadingWidget> {
  int? _place;
  Timer? _wayBack;

  void _choose(int place) {
    _wayBack?.cancel();
    setState(() => _place = place);
  }

  void _letGo() {
    _wayBack?.cancel();
    _wayBack = Timer(AuraReadingWidget.stays, () {
      setState(() => _place = null);
    });
  }

  @override
  void dispose() {
    _wayBack?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(
      context, AuraReading(place: _place, onChosen: _choose, onLetGo: _letGo));
}
