import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/amounts_in_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_deed_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_price_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_scene_widget.dart';
import 'package:syriacosmeticsmanger/features/order_edit/controllers/order_edit_controller.dart';
import 'package:syriacosmeticsmanger/features/order_edit/domain/models/order_edit_cart_model.dart';
import 'package:syriacosmeticsmanger/features/order_edit/domain/models/order_edit_submit_result.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// Everything that will be different about an order, read once more before it is saved.
class SaveOrderEditSheetWidget extends StatelessWidget {
  const SaveOrderEditSheetWidget({
    super.key,
    required this.before,
    required this.currencyCode,
    required this.send,
  });

  final double? before;
  final String? currencyCode;

  /// Saves the order, and tells why where it is refused.
  final Future<OrderEditSubmitResult> Function(ValueChanged<String> tell) send;

  @override
  Widget build(BuildContext context) => AmountsInWidget(
        currencyCode: currencyCode,
        child: AuraDeedSheetWidget(
          title: getTranslated('save_changes', context)!,
          action: getTranslated('save_changes', context)!,
          done: getTranslated('the_order_was_changed', context)!,
          refused: getTranslated('the_order_was_not_changed', context)!,
          strip: AuraStrip.parcelPack,
          onDeed: () async {
            String? why;
            await send((String told) => why = told);
            return why;
          },
          about: (BuildContext context, _) => _Difference(before: before),
          child: Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
                getTranslated(
                    'after_editing_the_price_will_be_updated_to_the_latest',
                    context)!,
                style: AuraType.note.copyWith(
                    height: 1.55, color: AuraPalette.of(context).mutedText)),
          ),
        ),
      );
}

class _Difference extends StatelessWidget {
  const _Difference({required this.before});

  final double? before;

  @override
  Widget build(BuildContext context) {
    final OrderEditController edit = context.read<OrderEditController>();
    final double after = edit.sum?.amount ?? 0;
    String written(double amount) =>
        PriceConverter.convertPrice(context, amount);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (final OrderEditCartModel line in edit.lines)
          if (line.isChanged) _ChangedLine(line: line),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 10),
          child: AuraDottedLineWidget(height: 1),
        ),
        Row(children: <Widget>[
          Expanded(
            child: Text(getTranslated('total_amount_text', context)!,
                style: AuraType.title
                    .copyWith(color: AuraPalette.of(context).text)),
          ),
          AuraPriceWidget(
            now: written(after),
            before: before == null || written(before!) == written(after)
                ? null
                : written(before!),
            size: 26,
            align: CrossAxisAlignment.end,
          ),
        ]),
      ],
    );
  }
}

class _ChangedLine extends StatelessWidget {
  const _ChangedLine({required this.line});

  final OrderEditCartModel line;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);
    final (String word, Color color) = line.isTakenOut
        ? ('taken_out', palette.error)
        : line.isOrderProduct
            ? ('quantity', palette.mutedText)
            : ('added_now', palette.success);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: <Widget>[
        AuraPhotoWidget.arched(
            url: line.product?.thumbnailFullUrl?.path ?? '', size: 46),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              AuraNameText(auraProductName(line.product?.name),
                  maxLines: 2,
                  style: AuraType.label.copyWith(color: palette.text)),
              Text(getTranslated(word, context)!,
                  style: AuraType.small.copyWith(color: color)),
            ],
          ),
        ),
        const SizedBox(width: 12),
        if (line.isOrderProduct)
          AuraFigureText('${line.had}', size: 18, color: palette.mutedText),
        if (line.isOrderProduct)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Icon(Icons.arrow_forward_rounded,
                size: 16, color: palette.mutedText),
          ),
        AuraFigureText(line.isTakenOut ? '0' : '${line.quantity}',
            size: 24, color: palette.text),
      ]),
    );
  }
}
