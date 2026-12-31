import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_price_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_product_name_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_details_model.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_facts.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_model.dart';
import 'package:syriacosmeticsmanger/features/refund/widgets/delivery_man_info_widget.dart';
import 'package:syriacosmeticsmanger/features/refund/widgets/refund_asked_widget.dart';
import 'package:syriacosmeticsmanger/features/refund/widgets/refund_pricing_widget.dart';
import 'package:syriacosmeticsmanger/features/refund/widgets/refund_stage_widget.dart';
import 'package:syriacosmeticsmanger/features/refund/widgets/refund_thread_widget.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/localization/served_words.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// The page of a request: how much and how far, what was written on both sides, what is sent back, and how
/// the amount comes about.
class RefundDetailWidget extends StatelessWidget {
  const RefundDetailWidget({
    super.key,
    required this.refund,
    required this.details,
    this.variation,
  });

  final RefundModel refund;
  final RefundDetailsModel details;
  final String? variation;

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: <Widget>[
          RefundStageWidget(refund: refund, details: details)
              .animateSectionEntrance(index: 0),
          const SizedBox(height: 20),
          RefundThreadWidget(refund: refund, details: details)
              .animateSectionEntrance(index: 1),
          const SizedBox(height: 14),
          RefundAskedWidget(refund: refund, details: details),
          if (refund.product != null)
            _Goods(
              refund: refund,
              details: details,
              variation: variation ?? refund.orderDetails?.variant ?? '',
            ).animateSectionEntrance(index: 2),
          RefundPricingWidget(refund: refund, details: details),
          if (details.deliverymanDetails case final DeliverymanDetails courier)
            DeliveryManInfoWidget(courier: courier),
        ],
      );
}

/// What is sent back, at what a piece of it cost in the order.
class _Goods extends StatelessWidget {
  const _Goods({
    required this.refund,
    required this.details,
    required this.variation,
  });

  final RefundModel refund;
  final RefundDetailsModel details;
  final String variation;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);
    final bool isReduced = details.discountOfAPiece > 0;

    return AuraGroupWidget(
      title: getTranslated('product_list', context)!,
      trailing: Text(
          Counted.pieces.inWords(context,
              details.requestOf(refund.id)?.quantity ?? details.quntity ?? 1),
          style: AuraType.note.copyWith(color: palette.mutedText)),
      child: Row(children: <Widget>[
        AuraPhotoWidget.arched(url: refund.goodsPhoto, size: 76),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              AuraProductNameWidget(name: refund.product!.name),
              if (variation.isNotEmpty)
                Text(ServedWords.ofKind(variation, context),
                    style: AuraType.note.copyWith(color: palette.mutedText)),
              const SizedBox(height: 6),
              AuraPriceWidget(
                isInLine: true,
                now:
                    PriceConverter.convertPrice(context, details.priceOfAPiece),
                before: isReduced
                    ? PriceConverter.convertPrice(context, details.productPrice)
                    : null,
                off: isReduced
                    ? '- ${PriceConverter.convertPrice(context, details.discountOfAPiece)}'
                    : null,
              ),
            ],
          ),
        ),
      ]),
    );
  }
}
