import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_state_mark.dart';
import 'package:syriacosmeticsmanger/features/order_details/controllers/order_details_controller.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_parcel_model.dart';
import 'package:syriacosmeticsmanger/helper/copy_number.dart';
import 'package:syriacosmeticsmanger/helper/open_outside.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// The parcels the platform sends for this order, each with its state, this shop's goods in it and the number it is followed by. Nothing
/// where it sends none.
class OrderParcelsWidget extends StatelessWidget {
  const OrderParcelsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final List<OrderParcelModel> parcels =
        context.watch<OrderDetailsController>().parcels;
    if (parcels.isEmpty) return const SizedBox.shrink();

    return AuraGroupWidget(
      title: getTranslated('the_parcels_of_this_order', context)!,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final (int place, OrderParcelModel parcel)
              in parcels.indexed) ...<Widget>[
            if (place > 0) const Divider(height: 25),
            _Parcel(parcel),
          ],
        ],
      ),
    );
  }
}

class _Parcel extends StatelessWidget {
  const _Parcel(this.parcel);

  final OrderParcelModel parcel;

  static AuraState _markOf(String state) => switch (state) {
        'booked' => AuraState.confirmed,
        'processing' => AuraState.prepared,
        'in_transit' ||
        'out_for_delivery' ||
        'partially_delivered' =>
          AuraState.onTheRoad,
        'delivered' => AuraState.delivered,
        'returned' || 'cancelled' => AuraState.gone,
        _ => AuraState.waiting,
      };

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);
    final String? number = parcel.trackingNumber;
    final Uri? page = parcel.trackingPage;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: AuraStateMark(_markOf(parcel.state), size: 24),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('${getTranslated('parcel', context)} ${parcel.number}',
                  style: AuraType.words(16, FontWeight.w700)
                      .copyWith(color: palette.text)),
              Text(parcel.stateInWords,
                  style: AuraType.note.copyWith(color: palette.secondText)),
              const SizedBox(height: 6),
              for (final ({String name, int quantity}) item in parcel.goods)
                Text('\u2068${item.name}\u2069 × ${item.quantity}',
                    style: AuraType.note.copyWith(color: palette.text)),
              if (number != null) ...<Widget>[
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: AuraFigureText(number,
                      size: 17, weight: 450, color: palette.secondText),
                ),
              ],
            ],
          ),
        ),
        if (number != null) ...<Widget>[
          const SizedBox(width: 8),
          AuraRoundButtonWidget(
            icon: Icons.content_copy_rounded,
            label:
                '${getTranslated('copy', context)} ${getTranslated('tracking_number', context)}',
            onTap: () => copyNumber(context, number),
          ),
        ],
        if (page != null) ...<Widget>[
          const SizedBox(width: 8),
          AuraRoundButtonWidget(
            icon: Icons.open_in_new_rounded,
            label:
                '${getTranslated('follow_the_parcel', context)} ${parcel.number}',
            onTap: () => openOutside(context, '$page'),
          ),
        ],
      ],
    );
  }
}
