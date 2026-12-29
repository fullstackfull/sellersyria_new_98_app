import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// One thing that can be done about a row, by its name.
class AuraAction {
  const AuraAction(
      {required this.icon,
      required this.name,
      required this.onTap,
      this.isDanger = false});

  final IconData icon;
  final String name;
  final VoidCallback onTap;
  final bool isDanger;
}

/// What can be done about a row, behind three dots at its end.
class AuraMoreWidget extends StatelessWidget {
  const AuraMoreWidget(
      {super.key, required this.actions, this.isRefused = false, this.dots});

  final List<AuraAction> actions;

  /// Whether every one of them only says why it cannot be done here.
  final bool isRefused;

  /// Else three plain dots, for a row that has no picture under them.
  final Widget? dots;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);

    return PopupMenuButton<AuraAction>(
      tooltip: getTranslated('actions', context),
      icon: dots ??
          Icon(Icons.more_vert_rounded, size: 22, color: palette.mutedText),
      onSelected: (AuraAction action) => action.onTap(),
      itemBuilder: (_) => <PopupMenuEntry<AuraAction>>[
        for (final AuraAction action in actions)
          PopupMenuItem<AuraAction>(
            value: action,
            child: Opacity(
              opacity: isRefused ? .5 : 1,
              child: Row(children: <Widget>[
                Icon(action.icon,
                    size: 20,
                    color: action.isDanger ? palette.error : palette.primary),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(action.name,
                      style: AuraType.words(14, FontWeight.w600,
                          action.isDanger ? palette.error : palette.text)),
                ),
              ]),
            ),
          ),
      ],
    );
  }
}
