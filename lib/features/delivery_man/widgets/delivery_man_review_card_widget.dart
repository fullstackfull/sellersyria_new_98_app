import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_bubble_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_face_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_stars_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/delivery_man_review_model.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/helper/rider_words.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// What a customer said of a delivery man after an order came.
class DeliveryManReviewCardWidget extends StatelessWidget {
  const DeliveryManReviewCardWidget({super.key, required this.reviewModel});

  final DeliveryManReview reviewModel;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);
    final customer = reviewModel.customer;
    final String name = customer == null
        ? getTranslated('customer_not_available', context)!
        : riderName(customer.fName, customer.lName);
    final String said = reviewModel.comment?.trim() ?? '';

    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: <Widget>[
          Row(spacing: 10, children: <Widget>[
            AuraFaceWidget(
                name: name, address: customer?.imageFullUrl?.path, size: 40),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  AuraNameText(name,
                      maxLines: 1,
                      style: AuraType.label.copyWith(color: palette.text)),
                  Text(
                      '${getTranslated('order_no', context)} '
                      '\u2066#${reviewModel.orderId}\u2069',
                      style: AuraType.note
                          .copyWith(fontSize: 13, color: palette.mutedText)),
                ],
              ),
            ),
            AuraStarsWidget(rating: reviewModel.rating ?? 0, size: 16),
          ]),
          if (said.isNotEmpty)
            AuraBubbleWidget(
              isMine: false,
              when: DayNames.day(context, reviewModel.createdAt),
              child: Text(auraApart(said)),
            )
          else
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 50),
              child: Text(DayNames.day(context, reviewModel.createdAt),
                  style: AuraType.note
                      .copyWith(fontSize: 13, color: palette.mutedText)),
            ),
        ],
      ),
    );
  }
}
