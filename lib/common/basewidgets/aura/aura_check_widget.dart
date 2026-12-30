import 'package:flutter/material.dart';

/// A box to tick in front of what one agrees to.
class AuraCheckWidget extends StatelessWidget {
  const AuraCheckWidget({super.key, required this.isTicked, this.onTick});

  final bool isTicked;
  final ValueChanged<bool>? onTick;

  @override
  Widget build(BuildContext context) => Checkbox(
      value: isTicked,
      onChanged: onTick == null ? null : (bool? now) => onTick!(now ?? false));
}
