import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_product_row_widget.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_light.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';
import 'package:syriacosmeticsmanger/theme/aura_motion.dart';

/// One product a change may be for. The whole row takes it into the tray and out of it again.
class GoodsToPickWidget extends StatelessWidget {
  const GoodsToPickWidget(
      {super.key,
      required this.product,
      required this.isPicked,
      required this.onTap});

  final Product product;
  final bool isPicked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);

    return Semantics(
      checked: isPicked,
      child: AnimatedContainer(
        duration: AuraMotion.of(context).duration,
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: isPicked ? palette.fill : palette.fill.withValues(alpha: 0),
          borderRadius: BorderRadius.circular(AuraShape.card),
        ),
        child: AuraProductRowWidget(
          url: product.thumbnailFullUrl?.path ?? '',
          name: product.name,
          figure: PriceConverter.convertPrice(context, product.unitPrice ?? 0),
          isFigureUnderTheWords: true,
          underFigure: Text(
              '${getTranslated('stock', context) ?? ''}: ${product.currentStock ?? 0}',
              style: AuraType.note.copyWith(color: palette.mutedText)),
          trailing: _Mark(isPicked: isPicked),
          onTap: () {
            AuraHaptics.selection();
            onTap();
          },
        ),
      ),
    );
  }
}

/// An empty ring that fills with light once the product is taken.
class _Mark extends StatelessWidget {
  const _Mark({required this.isPicked});

  final bool isPicked;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);
    final AuraLight light = AuraLight.of(context);

    return AnimatedContainer(
      duration: AuraMotion.of(context).duration,
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: isPicked ? AuraLight.lampOf(light.lamp) : null,
        border: Border.all(
            color: isPicked ? light.lampEdge : palette.strongBorder,
            width: 1.5),
      ),
      child: isPicked
          ? Icon(Icons.check_rounded, size: 17, color: light.onLamp)
          : null,
    );
  }
}
