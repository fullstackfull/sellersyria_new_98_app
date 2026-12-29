import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_wayside_widget.dart';
import 'package:syriacosmeticsmanger/features/automation/domain/models/automation_models.dart';
import 'package:syriacosmeticsmanger/features/automation/widgets/rule_words.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// What a rule would do right now, one line to a product: those it would change and those it would leave
/// alone, with the reason.
class AutomationPreviewWidget extends StatelessWidget {
  const AutomationPreviewWidget({super.key, required this.preview});

  final AutomationPreviewModel preview;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);
    if (preview.matched == 0) {
      return AuraEmptyWidget(
          scene: AuraScene.shelf,
          title: getTranslated('nothing_matches_this_rule_right_now', context)!);
    }

    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(getTranslated('would_match', context)!,
              style: AuraType.label.copyWith(color: palette.secondText)),
          AuraCountWidget(preview.matched.grouped,
              size: 48, markColor: palette.accent),
          if (preview.capped)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                  getTranslated('this_would_stop_instead_of_running', context)!,
                  style: AuraType.note
                      .copyWith(height: 1.5, color: palette.error)),
            ),
          const SizedBox(height: 12),
          for (final (int index, AutomationPreviewSubject subject)
              in preview.subjects.indexed) ...<Widget>[
            if (index > 0) const Divider(height: 1),
            _Subject(subject: subject),
          ],
        ]);
  }
}

class _Subject extends StatelessWidget {
  const _Subject({required this.subject});

  final AutomationPreviewSubject subject;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);
    final String? reason = subject.reason;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(children: <Widget>[
        RuleMarkWidget(isDone: subject.willApply),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(subject.label ?? '#${subject.subjectId}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AuraType.label.copyWith(
                        height: 1.4,
                        color: subject.willApply
                            ? palette.text
                            : palette.secondText)),
                if (reason != null)
                  Text(getTranslated(reason, context) ?? reason,
                      style: AuraType.note.copyWith(
                          fontSize: 13, color: palette.mutedText)),
              ]),
        ),
      ]),
    );
  }
}

/// Whether something is done to a product or it is left alone.
class RuleMarkWidget extends StatelessWidget {
  const RuleMarkWidget({super.key, required this.isDone});

  final bool isDone;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);

    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isDone ? palette.primary : null,
        border: isDone
            ? null
            : Border.all(color: palette.strongBorder, width: 1.5),
      ),
      child: Icon(isDone ? Icons.check_rounded : Icons.remove_rounded,
          size: 16, color: isDone ? palette.onPrimary : palette.mutedText),
    );
  }
}

/// One thing a rule did, beside the thread of the days: the product, what was and what is now, and the
/// way back.
class AutomationActivityTileWidget extends StatelessWidget {
  const AutomationActivityTileWidget({
    super.key,
    required this.activity,
    this.onRevert,
    this.isBusy = false,
    this.on = AuraRoadOn.ends,
  });

  final AutomationActivityModel activity;
  final VoidCallback? onRevert;
  final bool isBusy;
  final AuraRoadOn on;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);
    final bool isDone = activity.status == 'applied';
    final bool isUndone = activity.revertedAt != null;
    final String? reason = activity.reason;
    final TextStyle quiet = AuraType.note
        .copyWith(fontSize: 13, height: 1.5, color: palette.mutedText);

    return AuraWaysideWidget(
      on: on,
      mark: RuleMarkWidget(isDone: isDone && !isUndone),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: <
          Widget>[
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(activity.subjectLabel ?? '#${activity.subjectId}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AuraType.label
                        .copyWith(height: 1.4, color: palette.text)),
                if (isDone && activity.before.isNotEmpty)
                  _Change(activity: activity, isUndone: isUndone)
                else
                  Text(
                      getTranslated('action_${activity.action}', context) ??
                          activity.action,
                      style: quiet),
                if (!isDone && reason != null)
                  Text(getTranslated(reason, context) ?? reason,
                      style: quiet.copyWith(color: palette.warning)),
                if (activity.createdAt != null)
                  Text(DayNames.hour(context, activity.createdAt),
                      style: quiet),
              ]),
        ),
        if (isUndone)
          Text(getTranslated('undone', context)!, style: quiet)
        else if (activity.revertible && onRevert != null)
          TextButton.icon(
            onPressed: isBusy ? null : onRevert,
            icon: const Icon(Icons.undo_rounded, size: 18),
            label: Text(getTranslated('undo', context)!),
          ),
      ]),
    );
  }
}

/// What was, and across the arrow what is now. Undone, the two have changed places again.
class _Change extends StatelessWidget {
  const _Change({required this.activity, required this.isUndone});

  final AutomationActivityModel activity;
  final bool isUndone;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);
    TextStyle style(bool isNow) => AuraType.words(
        14,
        isNow ? FontWeight.w700 : FontWeight.w500,
        isNow ? palette.success : palette.mutedText);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            Text(RuleWords.ofChange(context, activity.before),
                style: style(isUndone)),
            Icon(
                isUndone
                    ? Icons.arrow_back_rounded
                    : Icons.arrow_forward_rounded,
                size: 16,
                color: palette.accent),
            Text(RuleWords.ofChange(context, activity.after),
                style: style(!isUndone)),
          ]),
    );
  }
}
