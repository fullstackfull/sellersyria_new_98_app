import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_wayside_widget.dart';
import 'package:syriacosmeticsmanger/theme/aura_light.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// How something that is written down stands to the others.
enum AuraHappened {
  /// It has happened.
  once,

  /// It is what holds now.
  last,

  /// It was cancelled, sent back, refused.
  wrong,

  /// It has not happened yet and will, if all goes on as it does.
  ahead,
}

/// Something that happened to an order, a refund, a delivery man, a request.
@immutable
class AuraHappening {
  const AuraHappening({
    required this.name,
    this.when,
    this.note,
    this.icon = Icons.check_rounded,
    this.happened = AuraHappened.once,
  });

  final String name;

  /// As it is said on the page: "Today, 10:48".
  final String? when;

  /// Who did it and why, as it was written.
  final String? note;
  final IconData icon;
  final AuraHappened happened;
}

/// What happened, in the order it is given in, beside a road that runs down the page. Only what the server
/// has written down: nothing is concluded from where things stand now.
class AuraHistoryWidget extends StatelessWidget {
  const AuraHistoryWidget({super.key, required this.happenings});

  final List<AuraHappening> happenings;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final (int index, AuraHappening happening)
              in happenings.indexed)
            AuraWaysideWidget(
              mark: _Mark(happening),
              on: index == happenings.length - 1
                  ? AuraRoadOn.ends
                  : happenings[index + 1].happened == AuraHappened.ahead
                      ? AuraRoadOn.ahead
                      : AuraRoadOn.travelled,
              child: _Said(happening),
            ),
        ],
      );
}

class _Said extends StatelessWidget {
  const _Said(this.happening);

  final AuraHappening happening;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);

    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(happening.name,
              style: AuraType.label.copyWith(
                  height: 1.4,
                  color: switch (happening.happened) {
                    AuraHappened.wrong => palette.error,
                    AuraHappened.ahead => palette.mutedText,
                    _ => palette.text,
                  })),
          if (happening.when != null)
            Text(happening.when!,
                style: AuraType.note
                    .copyWith(height: 1.4, color: palette.mutedText)),
          if (happening.note?.isNotEmpty ?? false)
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(happening.note!,
                  style: AuraType.note
                      .copyWith(height: 1.45, color: palette.secondText)),
            ),
        ],
      ),
    );
  }
}

class _Mark extends StatelessWidget {
  const _Mark(this.happening);

  final AuraHappening happening;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);
    final AuraLight light = AuraLight.of(context);
    final AuraHappened happened = happening.happened;
    final bool isLit = happened == AuraHappened.last;

    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: isLit ? light.lampGradient : null,
        boxShadow: isLit ? light.lampShadow : null,
        color: isLit
            ? null
            : switch (happened) {
                AuraHappened.wrong => palette.errorSoft,
                AuraHappened.ahead => palette.fill,
                _ => palette.accent.withValues(alpha: .13),
              },
        border: isLit
            ? null
            : Border.all(
                color: switch (happened) {
                AuraHappened.wrong => palette.errorMark,
                AuraHappened.ahead => palette.strongBorder,
                _ => palette.accent,
              }),
      ),
      child: Icon(happening.icon,
          size: 16,
          color: isLit
              ? light.onLamp
              : switch (happened) {
                  AuraHappened.wrong => palette.error,
                  AuraHappened.ahead => palette.mutedText,
                  _ => palette.warning,
                }),
    );
  }
}
