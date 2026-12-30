import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_stamp_widget.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/domain/models/bulk_job_models.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/widgets/bottles_of_a_job_widget.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/widgets/words_of_a_job.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// The receipt of one change: what was asked for, every product as a bottle, and how many of them were changed. The stamp says whether
/// it is done with.
class ReceiptOfAJobWidget extends StatelessWidget {
  const ReceiptOfAJobWidget({super.key, required this.job});

  final BulkJobModel job;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);
    final String when =
        DayNames.dayAndHour(context, job.finishedAt ?? job.createdAt);

    return AuraReceiptWidget(
      head:
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: <Widget>[
              Text(WordsOfAJob.askedOf(context, job),
                  style: AuraType.words(20, FontWeight.w800, palette.text)
                      .copyWith(height: 1.3)),
              if (when.isNotEmpty)
                Text(when,
                    style: AuraType.note.copyWith(color: palette.mutedText)),
            ],
          ),
        ),
        const SizedBox(width: 12),
        AuraStampWidget(
          words: WordsOfAJob.stateOf(context, job),
          icon: WordsOfAJob.iconOf(job),
          color: WordsOfAJob.colorOf(context, job),
          size: 84,
        ),
      ]),
      lines: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: BottlesOfAJobWidget(job: job, rows: 4),
        ),
        _line(context, BottleSign.changed, 'bulk_changed', job.succeeded),
        if (job.failed > 0)
          _line(context, BottleSign.refused, 'bulk_not_changed', job.failed),
        if (job.waiting > 0)
          _line(context, BottleSign.waiting, 'bulk_waits', job.waiting),
      ],
      total: AuraFactWidget(
          name: getTranslated('bulk_all_together', context) ?? '',
          value: '${job.total}',
          isStrong: true),
    );
  }

  Widget _line(
      BuildContext context, BottleSign sign, String words, int howMany) {
    final AuraPalette palette = AuraPalette.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(children: <Widget>[
        BottleSignWidget(sign),
        const SizedBox(width: 12),
        Expanded(
          child: Text(getTranslated(words, context) ?? '',
              style: AuraType.words(15, FontWeight.w600, palette.text)),
        ),
        Text('$howMany',
            style: AuraType.figure(20, weight: 420, color: palette.text)),
      ]),
    );
  }
}
