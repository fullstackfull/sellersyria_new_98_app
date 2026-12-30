import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_price_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_product_name_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_stepper_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/cart_model.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/localization/served_words.dart';
import 'package:syriacosmeticsmanger/theme/aura_letters.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// One line of the bill, read like the line of a receipt: how many, what, and what they come to. The line that is touched
/// opens and shows how to change it.
class ItemCartWidget extends StatelessWidget {
  const ItemCartWidget({
    super.key,
    required this.line,
    required this.isOpen,
    required this.onTap,
    required this.onRemoved,
  });

  final CartModel line;
  final bool isOpen;
  final VoidCallback onTap;
  final VoidCallback onRemoved;

  static const double _photo = 52;

  void _take(BuildContext context, int quantity) {
    final CartController till =
        Provider.of<CartController>(context, listen: false);
    till
      ..setQuantity(
          context, quantity > line.quantity!, till.lines.indexOf(line))
      ..askForTheTaxSoon();
  }

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);

    return Column(children: <Widget>[
      InkWell(
        borderRadius: BorderRadius.circular(AuraShape.inner),
        highlightColor: Colors.transparent,
        onTap: () {
          AuraHaptics.selection();
          onTap();
        },
        child: Semantics(
          button: true,
          expanded: isOpen,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Row(spacing: 12, children: <Widget>[
              _picture(palette),
              Expanded(child: _words(context, palette)),
              _worth(context),
            ]),
          ),
        ),
      ),
      AuraGrowWidget(
        child: isOpen
            ? _changes(context, palette)
            : const SizedBox(width: double.infinity),
      ),
    ]);
  }

  Widget _picture(AuraPalette palette) => Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: AuraPhotoWidget.arched(
                url: line.product?.thumbnailFullUrl?.path ?? '', size: _photo),
          ),
          Container(
            constraints: const BoxConstraints(minWidth: 34),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: palette.surfaceOver,
              borderRadius: BorderRadius.circular(AuraShape.button),
              border: Border.all(color: palette.strongBorder),
            ),
            child: Text('× ${line.quantity}',
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.center,
                style: AuraType.figure(15, weight: 600, color: palette.text)),
          ),
        ],
      );

  Widget _words(BuildContext context, AuraPalette palette) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          AuraProductNameWidget(
              name: line.product?.name,
              maxLines: AuraLetters.areLarge(context) ? 4 : 2),
          if (line.kind != null)
            AuraNameText(ServedWords.ofKind(line.kind!, context),
                maxLines: 1,
                style: AuraType.note.copyWith(color: palette.mutedText)),
        ],
      );

  Widget _worth(BuildContext context) => ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 118),
        child: AuraPriceWidget(
          now: PriceConverter.convertPrice(context, line.toPay),
          before: line.takenOff > 0
              ? PriceConverter.convertPrice(context, line.worth)
              : null,
          align: CrossAxisAlignment.end,
        ),
      );

  Widget _changes(BuildContext context, AuraPalette palette) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(children: <Widget>[
          AuraStepperWidget(
            quantity: line.quantity ?? 1,
            most: line.most,
            onChanged: (int quantity) => _take(context, quantity),
          ),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton.icon(
                style: TextButton.styleFrom(
                    foregroundColor: palette.error,
                    minimumSize: const Size(0, AuraShape.touch)),
                onPressed: onRemoved,
                icon: const Icon(Icons.delete_outline_rounded, size: 19),
                label: Text(getTranslated('take_off_the_bill', context)!),
              ),
            ),
          ),
        ]),
      );
}
