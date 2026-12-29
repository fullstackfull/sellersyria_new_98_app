import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// What the leading figure of a stage is of, on the line beside its cut corner. The line ends where the cut
/// ends, so that the figure under it may be as wide as the stage.
class AuraStageNameWidget extends StatelessWidget {
  const AuraStageNameWidget(this.words,
      {super.key, this.note, this.buttons = 1});

  final String words;
  final String? note;

  /// How many round buttons lie in the corner.
  final int buttons;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: buttons == 0 ? 0 : 32),
      child: Padding(
        padding: EdgeInsetsDirectional.only(
            end: buttons == 0 ? 0 : 56.0 * buttons - 4),
        child: Wrap(
          spacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            Text(words, style: AuraType.label.copyWith(color: palette.text)),
            if (note != null)
              Text(note!,
                  style: AuraType.note.copyWith(color: palette.secondText)),
          ],
        ),
      ),
    );
  }
}
