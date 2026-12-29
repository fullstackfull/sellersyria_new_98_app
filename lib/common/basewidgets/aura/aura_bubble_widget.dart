import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// What somebody wrote or sent. One's own stands at the end of the page on green, that of the other at its
/// start on paper. The last of a run points with its small corner to who said it.
class AuraBubbleWidget extends StatelessWidget {
  const AuraBubbleWidget({
    super.key,
    required this.child,
    required this.isMine,
    this.when,
    this.isLastOfRun = true,
  });

  final Widget child;
  final bool isMine;

  /// As it is said: "10:48", or that it is still on its way.
  final String? when;
  final bool isLastOfRun;

  static const Radius _round = Radius.circular(20);
  static const Radius _pointed = Radius.circular(5);

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);

    return Align(
      alignment: isMine
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: FractionallySizedBox(
        widthFactor: .82,
        child: Column(
          crossAxisAlignment:
              isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
              decoration: BoxDecoration(
                color: isMine ? palette.successSoft : palette.surface,
                borderRadius: BorderRadiusDirectional.only(
                  topStart: _round,
                  topEnd: _round,
                  bottomStart: isLastOfRun && !isMine ? _pointed : _round,
                  bottomEnd: isLastOfRun && isMine ? _pointed : _round,
                ),
                border: Border.all(color: palette.border),
              ),
              child: DefaultTextStyle.merge(
                style:
                    AuraType.note.copyWith(height: 1.5, color: palette.text),
                child: child,
              ),
            ),
            if (when != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 4, 6, 0),
                child: Text(when!,
                    style: AuraType.small.copyWith(
                        fontWeight: FontWeight.w500, color: palette.mutedText)),
              ),
          ],
        ),
      ),
    );
  }
}
