import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_deed_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_paper_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/show_aura_sheet.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/delivery_man_withdraw_model.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/helper/rider_words.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/withdraw/withdraw_approve_deny_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/withdraw/withdraw_details_screen.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/withdraw/withdraw_who_and_how_much_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// What a delivery man asks to be paid. While it waits it is an open letter with both answers on it;
/// answered, it is a quiet line that says what the answer was.
class WithdrawCardWidget extends StatefulWidget {
  const WithdrawCardWidget({super.key, required this.withdraw, required this.index});

  final Withdraws withdraw;

  /// Its place in the list of the controller, which marks it once it is answered.
  final int index;

  @override
  State<WithdrawCardWidget> createState() => _WithdrawCardWidgetState();
}

class _WithdrawCardWidgetState extends State<WithdrawCardWidget> {
  final TextEditingController noteController = TextEditingController();

  @override
  void dispose() {
    noteController.dispose();
    super.dispose();
  }

  bool get _waits => widget.withdraw.approved == 0;

  void _open() => Navigator.push(
      context,
      MaterialPageRoute<void>(
          builder: (_) => WithdrawDetailsScreen(
              withdraw: widget.withdraw, index: widget.index)));

  Widget _who({bool isQuiet = false}) => WithdrawWhoAndHowMuchWidget(
        name: widget.withdraw.rider?.fullName ?? '',
        address: widget.withdraw.rider?.imageFullUrl?.path,
        withdraw: widget.withdraw,
        isQuiet: isQuiet,
      );

  @override
  Widget build(BuildContext context) => _waits ? _letter(context) : _answered(context);

  Widget _letter(BuildContext context) => AuraPaperWidget(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        onTap: _open,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _who(),
            if (_said case final String said) ...<Widget>[
              const SizedBox(height: 12),
              Text(auraQuotesApart(said),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: AuraType.note
                      .copyWith(color: AuraPalette.of(context).text)),
            ],
            const AuraDottedLineWidget(height: 26),
            Row(spacing: 10, children: <Widget>[
              Expanded(
                child: AuraGraveButtonWidget(
                    text: getTranslated('deny', context)!,
                    onPressed: () => _answer(isApprove: false)),
              ),
              Expanded(
                child: FilledButton(
                    onPressed: () => _answer(isApprove: true),
                    child: Text(getTranslated('approve', context)!)),
              ),
            ]),
          ],
        ),
      );

  String? get _said {
    final String said = widget.withdraw.transactionNote?.trim() ?? '';

    return said.isEmpty ? null : said;
  }

  Widget _answered(BuildContext context) => AuraPressWidget(
        onTap: _open,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6,
            children: <Widget>[
              _who(isQuiet: true),
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 56),
                child: WithdrawAnswerWidget(withdraw: widget.withdraw),
              ),
            ],
          ),
        ),
      );

  void _answer({required bool isApprove}) => askAboutWithdraw(
        context,
        withdraw: widget.withdraw,
        index: widget.index,
        isApprove: isApprove,
        note: noteController,
        about: _who(),
      );
}

/// Opens the sheet that answers [withdraw], and sends the answer once it is given there.
void askAboutWithdraw(BuildContext context,
        {required Withdraws withdraw,
        required int? index,
        required bool isApprove,
        required TextEditingController note,
        required Widget about}) =>
    showAuraSheet<void>(
      context,
      (BuildContext context) => ApproveAndDenyWidget(
        note: note,
        isApprove: isApprove,
        about: about,
        title: getTranslated(
            isApprove
                ? 'approve_this_withdraw_request'
                : 'deny_this_withdraw_request',
            context),
        onYesPressed: () => context
            .read<DeliveryManController>()
            .deliveryManWithdrawApprovedDenied(context, withdraw.id,
                note.text.trim(), isApprove ? 1 : 2, index),
      ),
    );

/// Where a request stands: waiting, paid or refused.
class WithdrawAnswerWidget extends StatelessWidget {
  const WithdrawAnswerWidget({super.key, required this.withdraw});

  final Withdraws withdraw;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);
    final (String word, Color color) = switch (withdraw.approved) {
      1 => ('approved', palette.success),
      2 => ('denied', palette.error),
      _ => ('pending', palette.warning),
    };

    return AuraPillWidget(text: getTranslated(word, context)!, color: color);
  }
}
