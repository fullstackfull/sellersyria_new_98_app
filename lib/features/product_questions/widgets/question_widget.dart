import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_bubble_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_photo_widget.dart';
import 'package:syriacosmeticsmanger/features/product_questions/domain/models/product_question.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// One question: of which product, what was asked, and the answer of the shop with how far it has come.
class QuestionWidget extends StatelessWidget {
  const QuestionWidget(
      {super.key, required this.question, required this.onAnswer});

  final ProductQuestion question;
  final VoidCallback onAnswer;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);
    final TextStyle note =
        AuraType.note.copyWith(fontSize: 13, color: palette.mutedText);
    final bool isAnswered = question.answer.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(children: <Widget>[
          AuraPhotoWidget.arched(url: question.productPhoto ?? '', size: 44),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(auraApart(question.productName),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AuraType.label.copyWith(color: palette.text)),
                  Text(
                      <String>[
                        if (question.askedBy.isNotEmpty)
                          auraApart(question.askedBy),
                        DayNames.day(context, question.askedAt),
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: note),
                ]),
          ),
        ]),
        const SizedBox(height: 10),
        AuraBubbleWidget(isMine: false, child: Text(question.question)),
        if (isAnswered) ...<Widget>[
          const SizedBox(height: 8),
          AuraBubbleWidget(isMine: true, child: Text(question.answer)),
        ],
        const SizedBox(height: 4),
        Row(children: <Widget>[
          Expanded(
              child: Text(
                  getTranslated('question_${question.status}', context) ?? '',
                  style: note)),
          TextButton.icon(
            onPressed: onAnswer,
            icon: Icon(isAnswered ? Icons.edit_outlined : Icons.reply_rounded,
                size: 18),
            label: Text(getTranslated(
                isAnswered ? 'change_the_answer' : 'reply', context)!),
          ),
        ]),
      ],
    );
  }
}
