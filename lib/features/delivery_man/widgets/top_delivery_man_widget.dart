import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_face_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_stars_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/top_delivery_man.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/helper/rider_words.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/delivery_man_details_screen.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// A delivery man under the podium: his place, his face, his stars and how many orders he delivered.
class TopDeliveryManWidget extends StatelessWidget {
  const TopDeliveryManWidget(
      {super.key, this.deliveryMan, required this.place});

  final DeliveryMan? deliveryMan;

  /// His place among the best, from one.
  final int place;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);
    final DeliveryMan rider = deliveryMan!;

    return AuraPressWidget(
      onTap: () => openRider(context, rider),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(children: <Widget>[
          SizedBox(
            width: 30,
            child: Text('$place',
                textAlign: TextAlign.center,
                style: AuraType.figure(20,
                    weight: 300, color: palette.mutedText)),
          ),
          const SizedBox(width: 10),
          AuraFaceWidget(
              name: rider.fullName,
              address: rider.imageFullUrl?.path,
              size: 46),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 3,
              children: <Widget>[
                AuraNameText(rider.fullName,
                    maxLines: 2,
                    style: AuraType.label
                        .copyWith(fontSize: 15.5, color: palette.text)),
                if (rider.stars case final double stars)
                  AuraStarsWidget(rating: stars, size: 15),
              ],
            ),
          ),
          const SizedBox(width: 12),
          AuraFigureText('${rider.deliveredOrderCount ?? 0}', size: 21),
        ]),
      ),
    );
  }
}

void openRider(BuildContext context, DeliveryMan rider) => Navigator.push(
    context,
    MaterialPageRoute<void>(
        builder: (_) => DeliveryManDetailsScreen(deliveryMan: rider)));
