import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_road_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_unread_widget.dart';
import 'package:syriacosmeticsmanger/features/home/controllers/seller_analytics_controller.dart';
import 'package:syriacosmeticsmanger/features/order/controllers/order_controller.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/business_analytics_filter_data.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Where the orders of the chosen period stand: the stops of their way in one line, and under it those
/// that left it. Every count opens the orders it counts.
class OrdersRoadWidget extends StatelessWidget {
  const OrdersRoadWidget({super.key, required this.onOpenOrders});

  final VoidCallback? onOpenOrders;

  static const List<String> _periods = <String>[
    'overall',
    'today',
    'this_week',
    'this_month',
    'this_year'
  ];

  @override
  Widget build(BuildContext context) {
    final SellerAnalyticsController analytics =
        context.watch<SellerAnalyticsController>();
    final BusinessAnalyticsFilterDataModel? counts =
        analytics.businessAnalyticsFilterData;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AuraSectionTitleWidget(
            title: getTranslated('where_the_orders_stand', context)!),
        AuraChoicesWidget<String>(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          choices: <String, String>{
            for (final String period in _periods)
              period: getTranslated(period, context)!,
          },
          chosen: _periods[analytics.analyticsIndex],
          onChosen: (String period) {
            analytics.setAnalyticsFilterName(period);
            analytics.setAnalyticsFilterType(_periods.indexOf(period));
          },
        ),
        const SizedBox(height: 14),
        if (counts == null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: AuraUnreadWidget.line(
              why: analytics.whyNotRead(SellerAnalyticsController.ordersPart),
              again: () => analytics
                  .getAnalyticsFilterData(_periods[analytics.analyticsIndex]),
              waiting: const AuraBonesWidget(
                  height: 158, padding: EdgeInsets.zero),
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: AuraRoadWidget(
              stops: <AuraStop>[
                _stop(context, 'pending', counts.pending, 1),
                _stop(context, 'confirmed', counts.confirmed, 7),
                _stop(context, 'processing', counts.processing, 2),
                _stop(context, 'out_for_delivery', counts.outForDelivery, 8),
                _stop(context, 'delivered', counts.delivered, 3),
              ],
              exits: <AuraStop>[
                _stop(context, 'returned', counts.returned, 4),
                _stop(context, 'cancelled', counts.canceled, 6),
                _stop(context, 'failed_title', counts.failed, 5),
              ],
            ),
          ),
      ],
    );
  }

  /// [list] is the list of the orders that shows them.
  AuraStop _stop(BuildContext context, String name, int? count, int list) =>
      AuraStop(
          name: getTranslated(name, context)!,
          count: '${count ?? 0}',
          onTap: () {
            context.read<OrderController>().setIndex(context, list);
            onOpenOrders?.call();
          });
}
