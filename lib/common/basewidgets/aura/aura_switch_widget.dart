import 'package:flutter/material.dart';

/// Turns one thing on and off where it stands. What is turned is said beside it, or by the row around it.
class AuraSwitchWidget extends StatelessWidget {
  const AuraSwitchWidget({super.key, required this.isOn, this.onTurn});

  final bool isOn;

  /// Null where it only shows how it is.
  final ValueChanged<bool>? onTurn;

  @override
  Widget build(BuildContext context) => Switch(value: isOn, onChanged: onTurn);
}
