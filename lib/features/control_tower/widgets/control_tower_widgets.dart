import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_fair_line_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_figures_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_figure_text.dart';
import 'package:syriacosmeticsmanger/data/model/currency_figures.dart';
import 'package:syriacosmeticsmanger/features/control_tower/domain/models/control_tower_models.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// What waits for the seller, in numbers that were counted, and the money that could be drawn today.
class TowerWaitingWidget extends StatelessWidget {
  const TowerWaitingWidget({super.key, required this.briefing});

  final DailyBriefingModel briefing;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AuraSectionTitleWidget(
            title: getTranslated('waiting_for_you', context)!,
            padding: const EdgeInsets.only(top: 26, bottom: 12)),
        AuraFiguresWidget(figures: <AuraFigure>[
          for (final (String name, int count) in <(String, int)>[
            ('awaiting_shipment', briefing.awaitingShipment),
            ('sla_at_risk', briefing.slaAtRisk),
            ('returns_to_answer', briefing.returnsToAnswer),
            ('low_stock_products', briefing.lowStockProducts),
          ])
            AuraFigure(name: getTranslated(name, context)!, value: '$count'),
        ]),
        const SizedBox(height: 18),
        AuraFairLineWidget(
          words: Text(getTranslated('withdrawable_balance', context)!,
              style: AuraType.label.copyWith(color: palette.text)),
          // A dash where the server refused to add two currencies, and the reason under it: a nought
          // here is a figure a seller acts on (K-04.2).
          figure: AuraFigureText(
              briefing.withdrawable == null ? '—' : PriceConverter.convertPrice(context, briefing.withdrawable),
              size: 24),
        ),
        if (briefing.totalsRefused) ...<Widget>[
          Text(getTranslated(briefing.totalsRefusedBecause!, context) ?? briefing.totalsRefusedBecause!,
              style: AuraType.small
                  .copyWith(height: 1.6, color: palette.mutedText)),
          for (final CurrencyFiguresModel group in briefing.balanceByCurrency)
            AuraFairLineWidget(
              words: Text(group.currencyCode,
                  style: AuraType.note.copyWith(color: palette.secondText)),
              figure: AuraFigureText(
                  group['withdrawable'] == null
                      ? '—'
                      : PriceConverter.amountOfCurrency(
                          context, group['withdrawable']!, group.currencyCode),
                  size: 20),
            ),
        ],
      ],
    );
  }
}
