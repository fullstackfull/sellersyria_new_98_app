import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_days_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_fair_line_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_wayside_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/pick_aura_days.dart';
import 'package:syriacosmeticsmanger/features/transaction/controllers/transaction_controller.dart';
import 'package:syriacosmeticsmanger/features/transaction/domain/models/transaction_model.dart';
import 'package:syriacosmeticsmanger/features/transaction/widgets/transaction_shimmer_widget.dart';
import 'package:syriacosmeticsmanger/features/transaction/widgets/transaction_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/report_export_helper.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

class TransactionScreen extends StatefulWidget {
  const TransactionScreen({super.key});

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {


  void _loadData(BuildContext context){
    final TransactionController controller = Provider.of<TransactionController>(context, listen: false);
    controller.getTransactionList(context, 'all','','');
    controller.initMonthTypeList();
    controller.initYearList();
  }

  Future<void> _pickDateRange(BuildContext context, TransactionController controller) async {
    final DateTime now = DateTime.now();
    final DateTimeRange? picked = await pickAuraDays(
      context,
      first: DateTime(now.year - 5),
      last: now,
      from: controller.fromDate,
      to: controller.toDate,
    );
    if (picked != null && context.mounted) {
      await controller.applyDateRange(context, picked.start, picked.end);
    }
  }

  Future<void> _export(BuildContext context, TransactionController controller) async {
    final List<TransactionModel> list = controller.transactionList ?? <TransactionModel>[];
    if (list.isEmpty) return;

    await ReportExportHelper.shareCsv(
      context: context,
      fileNamePrefix: 'transactions',
      headers: <String>[
        getTranslated('id', context) ?? 'ID',
        getTranslated('date', context) ?? 'Date',
        getTranslated('amount', context) ?? 'Amount',
        getTranslated('currency', context) ?? 'Currency',
        getTranslated('status', context) ?? 'Status',
        getTranslated('note', context) ?? 'Note',
      ],
      rows: list.map((TransactionModel t) => <Object?>[
        t.id,
        ReportExportHelper.moment(t.createdAt),
        t.amount,
        t.currencyCode,
        getTranslated(t.approved == 1 ? 'approved' : t.approved == 2 ? 'denied' : 'pending', context),
        t.transactionNote,
      ]).toList(),
    );
  }

  static const Map<int, String> _states = <int, String>{
    0: 'all',
    1: 'pending',
    2: 'approved',
    3: 'denied',
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadData(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TransactionController>(
      builder: (BuildContext context, TransactionController requests, _) {
        final List<TransactionModel>? list = requests.transactionList;

        return Scaffold(
          appBar: CustomAppBarWidget(
            title: getTranslated('transactions', context),
            isAction: true,
            isFilter: true,
            widget: IconButton(
              tooltip: getTranslated('export_csv', context),
              onPressed: (list?.isEmpty ?? true)
                  ? null
                  : () => _export(context, requests),
              icon: const Icon(Icons.ios_share_rounded, size: 21),
            ),
          ),
          body: Column(children: <Widget>[
            const SizedBox(height: 6),
            AuraChoicesWidget<int>(
              choices: <int, String>{
                for (final MapEntry<int, String> state in _states.entries)
                  state.key: getTranslated(state.value, context) ?? '',
              },
              chosen: requests.transactionTypeIndex,
              onChosen: (int index) => requests.setIndex(context, index),
            ),
            const SizedBox(height: 4),
            AuraDaysWidget(
              from: requests.fromDate,
              to: requests.toDate,
              onPick: () => _pickDateRange(context, requests),
              onClear: () => requests.applyDateRange(context, null, null),
            ),
            Expanded(child: _road(context, requests)),
          ]),
        );
      },
    );
  }

  Widget _road(BuildContext context, TransactionController requests) {
    final List<TransactionModel>? list = requests.transactionList;
    if (list == null) {
      return AuraUnreadWidget(
        why: requests.whyNotRead(),
        again: () =>
            requests.applyDateRange(context, requests.fromDate, requests.toDate),
        waiting: const Padding(
            padding: EdgeInsets.only(top: 20),
            child: TransactionShimmerWidget()),
      );
    }
    if (list.isEmpty) {
      final bool isNarrowed =
          requests.hasDateFilter || requests.transactionTypeIndex != 0;

      return AuraEmptyWidget(
        scene: AuraScene.receipt,
        title: getTranslated('no_withdrawals_yet', context)!,
        note: getTranslated(
            isNarrowed ? 'nothing_for_this_choice' : 'withdrawals_will_stand_here',
            context),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 32),
      itemCount: list.length,
      itemBuilder: (BuildContext context, int index) {
        final DateTime? month = _monthOf(list[index]);
        final bool startsAMonth =
            index == 0 || month != _monthOf(list[index - 1]);
        final bool endsTheRoad = index == list.length - 1 ||
            month != _monthOf(list[index + 1]);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (startsAMonth && month != null)
              _monthName(context, month, isFirst: index == 0),
            TransactionWidget(
                transactionModel: list[index],
                on: endsTheRoad ? AuraRoadOn.ends : AuraRoadOn.travelled),
          ],
        );
      },
    );
  }

  DateTime? _monthOf(TransactionModel request) {
    final DateTime? day = DayNames.dateOnly(request.createdAt);

    return day == null ? null : DateTime(day.year, day.month);
  }

  /// The name of a month over the first request of it; over the first of all stands how they are sorted.
  Widget _monthName(BuildContext context, DateTime month,
      {required bool isFirst}) {
    final AuraPalette palette = AuraPalette.of(context);

    return Padding(
      padding: EdgeInsets.only(top: isFirst ? 8 : 26, bottom: 16),
      child: AuraFairLineWidget(
        words: Semantics(
          header: true,
          child: Text(DayNames.month(context, month),
              style: AuraType.words(19, FontWeight.w800, palette.text)),
        ),
        figure: isFirst
            ? Text(getTranslated('newest_first', context)!,
                style: AuraType.note.copyWith(color: palette.mutedText))
            : const SizedBox.shrink(),
      ),
    );
  }
}
