import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_notice_widget.dart';
import 'package:syriacosmeticsmanger/features/order_edit/controllers/order_edit_controller.dart';
import 'package:syriacosmeticsmanger/features/order_edit/domain/models/order_edit_sum.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';
import 'package:syriacosmeticsmanger/theme/aura_motion.dart';

/// What an order came to beside what it comes to now, and what that means for the customer. While the server is reckoning
/// the new sum is dimmed, for it is not true any more.
class OrderEditSumsWidget extends StatelessWidget {
  const OrderEditSumsWidget({
    super.key,
    required this.edit,
    required this.before,
    required this.isPaidToTheCourier,
  });

  final OrderEditController edit;
  final double? before;
  final bool isPaidToTheCourier;

  /// Whether the order comes to something else now: goods were changed, or their prices moved since it was placed. Two sums
  /// that read alike are the same one, however many decimals the server keeps.
  static bool isAnother(
      BuildContext context, OrderEditController edit, double? before) {
    String written(double? amount) =>
        PriceConverter.convertPrice(context, amount ?? 0);

    return edit.isChanged ||
        (edit.sum != null && written(edit.sum!.amount) != written(before));
  }

  @override
  Widget build(BuildContext context) => AuraGrowWidget(
        child: edit.refusal != null && !edit.isLoading
            ? AuraNoticeWidget(
                icon: Icons.error_outline_rounded,
                color: AuraPalette.of(context).error,
                margin: EdgeInsets.zero,
                title: getTranslated('cannot_be_saved_like_this', context)!,
                child: Text(edit.refusal!),
              )
            : _sums(context),
      );

  Widget _sums(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);
    final OrderEditSum? sum = edit.sum;
    final TextStyle label = AuraType.small.copyWith(color: palette.mutedText);

    final double now = sum?.amount ?? before ?? 0;
    final bool isNew = isAnother(context, edit, before);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: <Widget>[
          Expanded(
            flex: 2,
            child: isNew
                ? _Was(amount: before ?? 0)
                : Text(getTranslated('total_amount_text', context)!,
                    style: AuraType.label.copyWith(color: palette.text)),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                if (isNew)
                  Text(getTranslated('will_become', context)!, style: label),
                AnimatedOpacity(
                  duration: AuraMotion.lightIn,
                  opacity: edit.isLoading || sum == null ? .38 : 1,
                  child: AuraCountWidget(
                    PriceConverter.convertPrice(context, now),
                    size: isNew ? 36 : 28,
                    rollsIn: false,
                    align: AlignmentDirectional.centerEnd,
                    color: palette.text,
                  ),
                ),
              ],
            ),
          ),
        ]),
        const SizedBox(height: 4),
        Text(_meaning(context, sum, isNew),
            style: AuraType.note
                .copyWith(height: 1.45, color: palette.secondText)),
      ],
    );
  }

  String _meaning(BuildContext context, OrderEditSum? sum, bool isNew) {
    String amount(String key, double amount) =>
        '${getTranslated(key, context)}: ${PriceConverter.convertPrice(context, amount)}';

    if ((sum?.due ?? 0) > 0) {
      return amount('still_to_be_paid_by_the_customer', sum!.due);
    }
    if ((sum?.goesBack ?? 0) > 0) {
      return amount('goes_back_to_the_customer', sum!.goesBack);
    }

    return getTranslated(
        !isNew
            ? 'there_is_no_change_to_update'
            : isPaidToTheCourier
                ? 'courier_collects_the_new_sum'
                : 'vat_tax_others',
        context)!;
  }
}

class _Was extends StatelessWidget {
  const _Was({required this.amount});

  final double amount;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(getTranslated('it_was', context)!,
            style: AuraType.small.copyWith(color: palette.mutedText)),
        const SizedBox(height: 3),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: AuraFigureText(PriceConverter.convertPrice(context, amount),
              size: 20, color: palette.mutedText),
        ),
      ],
    );
  }
}
