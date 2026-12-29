import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/amounts_in_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/show_aura_sheet.dart';
import 'package:syriacosmeticsmanger/features/vat_management/domain/models/vat_report_model.dart';
import 'package:syriacosmeticsmanger/features/vat_management/widgets/tax_detail_bottom_sheet_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// The orders the tax came from, printed one under the other on one roll of paper, day by day. A line
/// says what the tax of its order is; pressed, it says how it came about.
class TaxRollWidget extends StatelessWidget {
  const TaxRollWidget({super.key, required this.orders});

  final List<OrderTransactions> orders;

  /// How the tax of an order was charged, in the words of the reader.
  static String howCharged(BuildContext context, OrderTransactions? order) =>
      getTranslated(
          order?.order?.taxModel == 'include'
              ? 'tax_included'
              : order?.order?.taxType ?? 'order_wise',
          context) ??
      '';

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);

    return AuraReceiptWidget(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      head: Row(children: <Widget>[
        Expanded(
            child: Text(getTranslated('order_list', context)!,
                style: AuraType.title.copyWith(color: palette.text))),
        Text(getTranslated('vat_all_capital', context)!,
            style: AuraType.note.copyWith(color: palette.mutedText)),
      ]),
      lines: <Widget>[
        for (final (int at, OrderTransactions order) in orders.indexed)
          Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (at == 0 || !_isSameDay(orders[at - 1], order))
                  Padding(
                    padding: EdgeInsets.only(top: at == 0 ? 2 : 16, bottom: 2),
                    child: Text(DayNames.day(context, order.createdAt),
                        style: AuraType.note.copyWith(
                            color: palette.accent,
                            fontWeight: FontWeight.w700)),
                  ),
                AmountsInWidget(
                    currencyCode: order.currencyCode,
                    child: _Line(order: order)),
              ]),
      ],
    );
  }

  static bool _isSameDay(OrderTransactions one, OrderTransactions other) =>
      DayNames.dateOnly(one.createdAt) == DayNames.dateOnly(other.createdAt);
}

class _Line extends StatelessWidget {
  const _Line({required this.order});

  final OrderTransactions order;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);

    return AuraPressWidget(
      onTap: () => showAuraSheet<void>(
          context,
          (_) => AmountsInWidget(
              currencyCode: order.currencyCode,
              child: TaxDetailBottomSheetWidget(orderModel: order))),
      child: MergeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(children: <Widget>[
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: <Widget>[
              Text(auraApart('#${order.orderId}'),
                  style: AuraType.label.copyWith(color: palette.text)),
              const SizedBox(width: 8),
              Text(TaxRollWidget.howCharged(context, order),
                  style: AuraType.note.copyWith(color: palette.mutedText)),
              Expanded(
                  child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
                child: CustomPaint(
                    painter: _Leader(palette.strongBorder),
                    size: const Size(double.infinity, 2)),
              )),
              AuraFigureText(PriceConverter.convertPrice(context, order.tax),
                  size: 18, color: palette.text, markColor: palette.accent),
            ]),
            const SizedBox(height: 1),
            Row(mainAxisAlignment: MainAxisAlignment.end, children: <Widget>[
              Text('${getTranslated('order_amount', context)}  ',
                  style: AuraType.note.copyWith(color: palette.mutedText)),
              AuraFigureText(
                  PriceConverter.convertPrice(context, order.orderAmount),
                  size: 15,
                  weight: 450,
                  color: palette.mutedText),
            ]),
          ]),
        ),
      ),
    );
  }
}

/// The dots that lead the eye from the name of a line to its figure.
class _Leader extends CustomPainter {
  const _Leader(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..color = color;
    for (double x = 1; x < size.width; x += 5) {
      canvas.drawCircle(Offset(x, size.height - 1), .9, paint);
    }
  }

  @override
  bool shouldRepaint(_Leader old) => old.color != color;
}
