import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_fair_line_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_two_in_a_row_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/screens/order_details_screen.dart';
import 'package:syriacosmeticsmanger/features/reports/domain/models/report_models.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// One order of the period: what it came to, when and in what state it is, then what was taken off it.
/// It opens the order.
class OrderReportLineWidget extends StatelessWidget {
  final ReportOrderModel order;
  const OrderReportLineWidget({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);
    final Map<String, double> takenOff = <String, double>{
      'product_discount': order.productDiscount,
      'coupon_discount': order.couponDiscount,
      'tax': order.tax,
      'commission': order.commission,
    }..removeWhere((_, double amount) => amount <= 0);

    return AuraPressWidget(
      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => OrderDetailsScreen(orderId: order.id))),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              AuraFairLineWidget(
                words: Text(auraApart('#${order.id}'),
                    style: AuraType.figure(17,
                        weight: 600, color: palette.text)),
                figure: AuraFigureText(
                    PriceConverter.convertPrice(context, order.orderAmount),
                    size: 21,
                    color: palette.text,
                    markColor: palette.accent),
              ),
              const SizedBox(height: 6),
              AuraFairLineWidget(
                words: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: AuraPillWidget.ofOrder(context,
                      status: order.orderStatus,
                      text: getTranslated(order.orderStatus ?? '', context) ??
                          (order.orderStatus ?? '')),
                ),
                figure: Text(DayNames.moment(context, order.createdAt),
                    style: AuraType.note.copyWith(color: palette.mutedText)),
              ),
              if (takenOff.isNotEmpty) ...<Widget>[
                const SizedBox(height: 10),
                AuraTwoInARowWidget(gap: 14, below: 6, children: <Widget>[
                  for (final MapEntry<String, double> part in takenOff.entries)
                    _part(context, part.key, part.value),
                ]),
              ],
            ]),
      ),
    );
  }

  Widget _part(BuildContext context, String name, double amount) {
    final AuraPalette palette = AuraPalette.of(context);

    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(getTranslated(name, context) ?? name,
              style: AuraType.note.copyWith(color: palette.mutedText)),
          AuraFigureText(PriceConverter.convertPrice(context, amount),
              size: 15,
              color: palette.secondText,
              markColor: palette.mutedText),
        ]);
  }
}
