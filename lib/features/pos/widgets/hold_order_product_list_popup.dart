import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_fair_line_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_product_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/cart_model.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/temporary_cart_for_customer_model.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/localization/served_words.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// Everything that lies in a sale put aside, and what it comes to.
class HoldOrderProductListPopup extends StatelessWidget {
  const HoldOrderProductListPopup({
    super.key,
    required this.sale,
    required this.name,
    required this.onGoOn,
  });

  final TemporaryCartListModel sale;
  final String name;
  final VoidCallback onGoOn;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);

    return AuraSheetWidget(
      title: name,
      above: AuraFairLineWidget(
        words: Text(getTranslated('total', context)!,
            style: AuraType.label.copyWith(color: palette.secondText)),
        figure: AuraFigureText(
            PriceConverter.convertPrice(context, sale.worth),
            size: 26,
            color: palette.text),
      ),
      actions: <Widget>[
        FilledButton(
            onPressed: onGoOn,
            child: Text(getTranslated('resume', context)!)),
      ],
      child: Column(children: <Widget>[
        for (final (int place, CartModel line) in sale.lines.indexed) ...<Widget>[
          if (place > 0) const AuraDottedLineWidget(),
          _line(context, line),
        ],
      ]),
    );
  }

  Widget _line(BuildContext context, CartModel line) => AuraProductRowWidget(
        url: line.product?.thumbnailFullUrl?.path ?? '',
        name: line.product?.name,
        brand: line.product?.brand?.name,
        note: line.kind == null
            ? null
            : ServedWords.ofKind(line.kind!, context),
        figure: PriceConverter.convertPrice(context, line.toPay),
        underFigure: Text('${_unitOf(context, line)}: ${line.quantity}',
            style: AuraType.small.copyWith(
                fontWeight: FontWeight.w500,
                color: AuraPalette.of(context).secondText)),
        padding: EdgeInsets.zero,
      );

  String _unitOf(BuildContext context, CartModel line) {
    final String unit = line.product?.unit ?? '';

    return unit.isEmpty
        ? getTranslated('quantity', context)!
        : ServedWords.ofUnit(unit, context);
  }
}
