import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// Stands in a form where a field would, for what is picked rather than typed: a day, a file, a person.
class AuraPickWidget extends StatelessWidget {
  const AuraPickWidget({
    super.key,
    required this.onTap,
    required this.hint,
    this.value,
    this.icon = Icons.calendar_today_rounded,
    this.trailing,
  });

  final VoidCallback? onTap;

  /// What is to be picked, until it has been.
  final String hint;
  final String? value;
  final IconData icon;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);
    final bool isPicked = value?.isNotEmpty ?? false;

    return Material(
      color: palette.surface,
      shape: AuraShape.field(palette.border),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 50),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 14, end: 12),
            child: Row(children: <Widget>[
              Icon(icon, size: 19, color: palette.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(isPicked ? value! : hint,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AuraType.words(
                        14,
                        isPicked ? FontWeight.w600 : FontWeight.w500,
                        isPicked ? palette.text : palette.mutedText)),
              ),
              if (trailing != null) trailing!,
            ]),
          ),
        ),
      ),
    );
  }
}
