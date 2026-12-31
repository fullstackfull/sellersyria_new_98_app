import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_chart_list_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_day_bars_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_delta_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_key_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_readable_bars.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_reading_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_segments_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_skyline_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_spark_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_stage_name_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/show_aura_sheet.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_trend_models.dart';
import 'package:syriacosmeticsmanger/helper/amount_in_words.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// What was sold and ordered over the window, first on the page of the platform.
///
/// Over all markets it tells their orders and no amount, because the markets sell in currencies that are never added.
/// Of one market it tells the sales, one currency at a time, and its orders under them.
class PlatformTrendsStage extends StatelessWidget {
  const PlatformTrendsStage(
      {super.key, required this.trends, this.market, this.homeCurrency});

  final PlatformTrends trends;

  /// The only market in view.
  final PlatformMarketTrend? market;

  /// The currency the shop of [market] is written in: its sales are shown first.
  final String? homeCurrency;

  @override
  Widget build(BuildContext context) {
    final PlatformOrdersTrend orders = market?.orders ?? trends.orders;
    final List<PlatformSalesTrend> sales =
        market?.sales ?? const <PlatformSalesTrend>[];

    return AuraStageWidget(
      margin: EdgeInsets.zero,
      litBy: '${market?.market}/${trends.words.period}',
      buttons: <Widget>[
        AuraRoundButtonWidget(
          icon: Icons.format_list_bulleted_rounded,
          label: getTranslated('orders_day_by_day', context)!,
          onTap: () => _openTheDays(context, orders, trends.words),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (sales.isNotEmpty) ...<Widget>[
            _Sold(sales: sales, homeCurrency: homeCurrency),
            const SizedBox(height: 18),
            Builder(
                builder: (BuildContext context) =>
                    Divider(height: 1, color: AuraPalette.of(context).border)),
            const SizedBox(height: 16),
          ],
          _Ordered(orders: orders, words: trends.words, leads: sales.isEmpty),
        ],
      ),
    );
  }
}

/// The orders of every day, as a list for whoever would rather read them than touch them.
Future<void> _openTheDays(BuildContext context, PlatformOrdersTrend orders,
        PlatformTrendWords words) =>
    showAuraSheet<void>(
      context,
      (BuildContext context) => AuraSheetWidget(
        title: getTranslated('orders_day_by_day', context)!,
        child: AuraChartListWidget(
          order: getTranslated('latest_first', context)!,
          lines: <AuraChartLine>[
            for (final (int day, String name) in words.days.indexed)
              if (orders.perDay.elementAtOrNull(day) case final int count)
                AuraChartLine(name: name, figure: count.grouped),
          ].reversed.toList(),
        ),
      ),
    );

/// What one market sold, in one of its currencies at a time.
class _Sold extends StatefulWidget {
  const _Sold({required this.sales, required this.homeCurrency});

  final List<PlatformSalesTrend> sales;
  final String? homeCurrency;

  @override
  State<_Sold> createState() => _SoldState();
}

class _SoldState extends State<_Sold> {
  String? _chosen;

  /// Two companies may have sold in the same currency, and are not added either.
  bool get _isOneCompany =>
      widget.sales
          .map((PlatformSalesTrend sale) => sale.currency)
          .toSet()
          .length ==
      widget.sales.length;

  String _nameOf(PlatformSalesTrend sale) => _isOneCompany
      ? sale.currency
      : '${sale.currency} ${sale.legalEntity ?? ''}'.trim();

  PlatformSalesTrend get _shown => widget.sales.firstWhere(
      (PlatformSalesTrend sale) => _nameOf(sale) == _chosen,
      orElse: () => widget.sales.firstWhere(
          (PlatformSalesTrend sale) => sale.currency == widget.homeCurrency,
          orElse: () => widget.sales.first));

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);
    final PlatformSalesTrend sale = _shown;
    final String? average = sale.average;
    final String? back = sale.back;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AuraStageNameWidget(getTranslated('sales', context)!,
            note: Counted.orders.inWords(context, sale.orders)),
        AuraCountWidget(
            PlatformAdminTexts.codeFirst(sale.sold ?? '',
                language: AmountInWords.languageOf(context)),
            markColor: palette.warning),
        const SizedBox(height: 10),
        Row(children: <Widget>[
          Expanded(child: _Against(sale.change)),
          AuraSparkWidget(values: sale.heights, height: 30),
        ]),
        if (widget.sales.length > 1) ...<Widget>[
          const SizedBox(height: 16),
          AuraSegmentsWidget<String>(
            segments: <String, String>{
              for (final PlatformSalesTrend sale in widget.sales)
                _nameOf(sale): _nameOf(sale),
            },
            chosen: _nameOf(sale),
            onChosen: (String name) => setState(() => _chosen = name),
          ),
        ],
        const SizedBox(height: 14),
        if (average != null)
          _Beside(
              getTranslated('average_order', context)!,
              PlatformAdminTexts.codeFirst(average,
                  language: AmountInWords.languageOf(context))),
        if (back != null) ...<Widget>[
          const SizedBox(height: 8),
          _Beside(
              getTranslated('refunded', context)!,
              PlatformAdminTexts.codeFirst(back,
                  language: AmountInWords.languageOf(context)),
              ink: palette.error),
        ],
      ],
    );
  }
}

/// The orders of the window, and of any day of it while a finger lies on it.
class _Ordered extends StatelessWidget {
  const _Ordered(
      {required this.orders, required this.words, required this.leads});

  final PlatformOrdersTrend orders;
  final PlatformTrendWords words;

  /// Whether the orders are what the stage is about, or stand under the sales.
  final bool leads;

  /// More days than this are drawn as a skyline.
  static const int _mostTubes = 16;

  bool get _isSkyline => orders.perDay.length > _mostTubes;

  bool get _hasNothingToDraw => !orders.perDay
      .followedBy(orders.perDayBefore)
      .any((int? count) => (count ?? 0) > 0);

  @override
  Widget build(BuildContext context) {
    if (_hasNothingToDraw) return _NoOrders(period: words.period);

    return AuraReadingWidget(
        builder: (BuildContext context, AuraReading reading) {
      final AuraPalette palette = AuraPalette.of(context);
      final int? day = reading.place;
      final int count =
          day == null ? orders.count : orders.perDay.elementAtOrNull(day) ?? 0;
      final String name = day == null
          ? getTranslated('orders', context)!
          : words.days.elementAtOrNull(day) ?? '';

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (leads) ...<Widget>[
            AuraStageNameWidget(name, note: day == null ? words.period : null),
            AuraCountWidget(count.grouped,
                isUnderFinger: reading.isUnderFinger),
          ] else
            Row(children: <Widget>[
              Expanded(
                child: Text(name,
                    maxLines: 2,
                    style: AuraType.label.copyWith(color: palette.text)),
              ),
              AuraCountWidget(count.grouped,
                  size: 30,
                  align: AlignmentDirectional.centerEnd,
                  isUnderFinger: reading.isUnderFinger),
            ]),
          const SizedBox(height: 10),
          _Against(day == null ? orders.change : null),
          const SizedBox(height: 16),
          _chart(context, reading),
          if (orders.perDayBefore.isNotEmpty) ...<Widget>[
            const SizedBox(height: 14),
            AuraKeyWidget(marks: <String, Color>{
              getTranslated('orders', context)!:
                  _isSkyline ? palette.accent : palette.leaf,
              getTranslated('the_period_before', context)!: palette.text,
            }),
          ],
        ],
      );
    });
  }

  Widget _chart(BuildContext context, AuraReading reading) {
    final String label = getTranslated('orders_day_by_day', context)!;
    final List<AuraBar> bars = <AuraBar>[
      for (final (int day, int? count) in orders.perDay.indexed)
        AuraBar(
          value: count,
          before: orders.perDayBefore.elementAtOrNull(day),
          spoken: '${words.days.elementAtOrNull(day) ?? ''}: '
              '${Counted.orders.inWords(context, count ?? 0)}',
          name: _isNamed(day, orders.perDay.length)
              ? words.marks.elementAtOrNull(day)
              : null,
        ),
    ];
    final int chosen = reading.place ??
        bars.lastIndexWhere((AuraBar bar) => bar.value != null);

    return _isSkyline
        ? AuraSkylineWidget(
            label: label,
            bars: bars,
            chosen: chosen,
            onChosen: reading.onChosen,
            onLetGo: reading.onLetGo,
            height: leads ? 150 : 104)
        : AuraDayBarsWidget(
            label: label,
            bars: bars,
            chosen: chosen,
            onChosen: reading.onChosen,
            onLetGo: reading.onLetGo,
            height: leads ? 138 : 104);
  }

  static bool _isNamed(int day, int days) =>
      day == 0 || day == days ~/ 2 || day == days - 1;
}

class _NoOrders extends StatelessWidget {
  const _NoOrders({required this.period});

  final String? period;

  @override
  Widget build(BuildContext context) => Column(children: <Widget>[
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AuraStageNameWidget(getTranslated('orders', context)!,
              note: period),
        ),
        AuraEmptyWidget(
            scene: AuraScene.lipstickChart,
            sceneSize: 132,
            padding: const EdgeInsets.only(bottom: 8),
            title: getTranslated('no_orders_these_days', context)!),
      ]);
}

/// How the figure stands beside the same number of days before. The room is kept where there is nothing to say.
class _Against extends StatelessWidget {
  const _Against(this.change);

  final int? change;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 26),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          heightFactor: 1,
          child: change == null
              ? null
              : AuraDeltaWidget.percent(
                  change: change!,
                  against: getTranslated('against_the_period_before', context)),
        ),
      );
}

class _Beside extends StatelessWidget {
  const _Beside(this.words, this.figure, {this.ink});

  final String words;
  final String figure;
  final Color? ink;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);

    return MergeSemantics(
      child: Row(children: <Widget>[
        Expanded(
          child: Text(words,
              style: AuraType.note.copyWith(color: ink ?? palette.secondText)),
        ),
        AuraFigureText(figure,
            size: 17, weight: 450, color: ink ?? palette.text),
      ]),
    );
  }
}
