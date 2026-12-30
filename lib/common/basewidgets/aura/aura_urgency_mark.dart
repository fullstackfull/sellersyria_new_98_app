import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// How soon something wants a hand.
enum AuraUrgency {
  now(Icons.error_outline_rounded),
  soon(Icons.warning_amber_rounded),
  later(Icons.warning_amber_rounded),

  /// It only wants to be known.
  known(Icons.info_outline_rounded);

  const AuraUrgency(this.icon);

  final IconData icon;

  /// For words beside the mark.
  Color inkOf(AuraPalette palette) =>
      this == known ? palette.secondText : palette.warning;
}

/// The round mark of an [urgency]: the sooner, the fuller it is lit. Never in rose, which is kept for what
/// went back.
class AuraUrgencyMark extends StatelessWidget {
  const AuraUrgencyMark(this.urgency,
      {super.key, this.label, this.icon, this.size = 38});

  final AuraUrgency urgency;

  /// Its name, where no word beside it says the same.
  final String? label;

  /// In the place of the icon of the [urgency].
  final IconData? icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);
    final Color ink = urgency.inkOf(palette);

    return Semantics(
      label: label,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: switch (urgency) {
            AuraUrgency.now => palette.badge,
            AuraUrgency.soon => ink.withValues(alpha: .16),
            AuraUrgency.later ||
            AuraUrgency.known =>
              ink.withValues(alpha: .07),
          },
          shape: BoxShape.circle,
          border: urgency == AuraUrgency.soon
              ? Border.all(color: palette.accent)
              : null,
        ),
        child: Icon(icon ?? urgency.icon,
            size: size * .55,
            color: urgency == AuraUrgency.now ? palette.onBadge : ink),
      ),
    );
  }
}
