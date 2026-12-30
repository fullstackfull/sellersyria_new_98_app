import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/show_aura_sheet.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_deed_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_sheet_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// Asks before something that cannot be taken back: what is about to happen, and a button named after it.
class AuraAskWidget extends StatelessWidget {
  const AuraAskWidget(
      {super.key,
      required this.title,
      required this.note,
      required this.action,
      required this.onYes});

  final String title;
  final String note;
  final String action;
  final VoidCallback onYes;

  static Future<void> show(BuildContext context,
          {required String title,
          required String note,
          required String action,
          required VoidCallback onYes}) =>
      showAuraSheet<void>(
          context,
          (_) => AuraAskWidget(
              title: title, note: note, action: action, onYes: onYes));

  @override
  Widget build(BuildContext context) {
    return AuraSheetWidget(
      title: title,
      actions: <Widget>[
        OutlinedButton(
            onPressed: () => Navigator.pop(context),
            child: Text(getTranslated('cancel', context)!)),
        AuraGraveButtonWidget(
          text: action,
          onPressed: () {
            Navigator.pop(context);
            onYes();
          },
        ),
      ],
      child: Text(note,
          style: AuraType.words(
                  14.5, FontWeight.w500, AuraPalette.of(context).mutedText)
              .copyWith(height: 1.6)),
    );
  }
}
