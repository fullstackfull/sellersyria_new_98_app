import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/product_questions/controllers/product_question_controller.dart';
import 'package:syriacosmeticsmanger/features/product_questions/domain/models/product_question.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// Where the shop answers one question.
class AnswerSheetWidget extends StatefulWidget {
  const AnswerSheetWidget({super.key, required this.question});

  final ProductQuestion question;

  @override
  State<AnswerSheetWidget> createState() => _AnswerSheetWidgetState();
}

class _AnswerSheetWidgetState extends State<AnswerSheetWidget> {
  static const int _longest = 2000;

  late final TextEditingController _words =
      TextEditingController(text: widget.question.answer);
  String? _whyNot;

  @override
  void dispose() {
    _words.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final String words = _words.text.trim();
    if (words.isEmpty) {
      setState(() => _whyNot = getTranslated('write_the_answer', context));
      return;
    }
    FocusScope.of(context).unfocus();
    final String? whyNot = await context
        .read<ProductQuestionController>()
        .answer(widget.question, words);
    if (!mounted) return;
    if (whyNot != null) {
      setState(() => _whyNot = whyNot);
      return;
    }
    AuraHaptics.success();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);

    return AuraSheetWidget(
      title: widget.question.question,
      above: _whyNot == null
          ? null
          : Text(_whyNot!,
              style: AuraType.small.copyWith(color: palette.error)),
      actions: <Widget>[
        AuraBusyButtonWidget(
          text: getTranslated('send', context)!,
          isBusy: context.watch<ProductQuestionController>().isSending,
          onPressed: _send,
        ),
      ],
      child: AuraFieldWidget(
        name: getTranslated('your_reply', context)!,
        note: getTranslated('an_answer_is_shown_once_it_was_approved', context),
        child: TextField(
          controller: _words,
          minLines: 4,
          maxLines: 9,
          maxLength: _longest,
          onChanged: (_) {
            if (_whyNot != null) setState(() => _whyNot = null);
          },
          decoration: InputDecoration(
              counterText: '',
              hintText: getTranslated('write_the_answer', context)),
        ),
      ),
    );
  }
}
