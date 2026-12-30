import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_more_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_pane_widget.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// What can be done with one thing, on a sheet: each by its picture and its name, wide enough for a
/// thumb. What cannot be taken back stands apart from the others and under them.
class AuraActionsWidget extends StatelessWidget {
  const AuraActionsWidget({super.key, required this.actions});

  final List<AuraAction> actions;

  static const double _gap = 10;

  @override
  Widget build(BuildContext context) {
    final List<AuraAction> plain =
        actions.where((AuraAction action) => !action.isDanger).toList();
    final Iterable<AuraAction> dangerous =
        actions.where((AuraAction action) => action.isDanger);
    // Four stand two by two, not three and one.
    final int inARow = plain.length == 4 ? 2 : plain.length.clamp(1, 3);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (int first = 0; first < plain.length; first += inARow)
          Padding(
            padding: EdgeInsets.only(top: first == 0 ? 0 : _gap),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: _gap,
                children: <Widget>[
                  for (int place = first; place < first + inARow; place++)
                    Expanded(
                        child: place < plain.length
                            ? _Action(plain[place])
                            : const SizedBox.shrink()),
                ],
              ),
            ),
          ),
        for (final AuraAction action in dangerous)
          Padding(
            padding: const EdgeInsets.only(top: 18),
            child: _Dangerous(action),
          ),
      ],
    );
  }
}

class _Action extends StatelessWidget {
  const _Action(this.action);

  final AuraAction action;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);

    return MergeSemantics(
      child: AuraPaneWidget(
        onTap: action.onTap,
        corner: 20,
        padding: const EdgeInsets.fromLTRB(8, 16, 8, 14),
        child: Column(children: <Widget>[
          Container(
            width: AuraShape.touch,
            height: AuraShape.touch,
            decoration:
                BoxDecoration(color: palette.fill, shape: BoxShape.circle),
            child: Icon(action.icon, size: 22, color: palette.text),
          ),
          const SizedBox(height: 10),
          Text(action.name,
              textAlign: TextAlign.center,
              style: AuraType.small
                  .copyWith(height: 1.35, color: palette.secondText)),
        ]),
      ),
    );
  }
}

class _Dangerous extends StatelessWidget {
  const _Dangerous(this.action);

  final AuraAction action;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);

    return OutlinedButton.icon(
      onPressed: action.onTap,
      style: OutlinedButton.styleFrom(
          foregroundColor: palette.error,
          side: BorderSide(color: palette.errorMark)),
      icon: Icon(action.icon, size: 20),
      label: Text(action.name),
    );
  }
}
