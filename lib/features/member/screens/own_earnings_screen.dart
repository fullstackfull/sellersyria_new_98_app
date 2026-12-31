import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_page_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_stage_name_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_unread_widget.dart';
import 'package:syriacosmeticsmanger/features/member/controllers/member_controller.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/own_figures.dart';
import 'package:syriacosmeticsmanger/features/member/widgets/member_ways.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/listed.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';

/// The commission of a member: what is expected, what the shop approved and what was paid, each currency for itself.
class OwnEarningsScreen extends StatefulWidget {
  const OwnEarningsScreen({super.key});

  @override
  State<OwnEarningsScreen> createState() => _OwnEarningsScreenState();
}

class _OwnEarningsScreenState extends State<OwnEarningsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<MemberController>().readEarnings();
    });
  }

  @override
  Widget build(BuildContext context) {
    final MemberController desk = context.watch<MemberController>();
    final OwnEarnings? earnings = desk.earnings;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AuraPageBarWidget(
          name: getTranslated('member_my_earnings', context)!),
      body: earnings == null
          ? AuraUnreadWidget(
              why: desk.whyNotRead(MemberPart.earnings),
              again: desk.readEarnings,
              waiting:
                  const AuraBonesWidget(of: AuraBones.stage, height: 220))
          : RefreshIndicator(
              onRefresh: desk.readEarnings,
              child: ListView(
                padding: const EdgeInsets.only(
                    top: 8, bottom: Dimensions.floatingNavClearance),
                children: _parts(desk, earnings),
              ),
            ),
    );
  }

  List<Widget> _parts(MemberController desk, OwnEarnings earnings) => <Widget>[
        if (earnings.isTrial)
          AuraNoticeWidget(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            icon: Icons.info_outline_rounded,
            title: getTranslated('member_trial', context),
            child: Text(getTranslated('member_trial_note', context)!,
                style: AuraType.note.copyWith(
                    height: 1.55, color: AuraPalette.of(context).text)),
          ),
        if (earnings.sums.isEmpty)
          AuraEmptyWidget(
            scene: AuraScene.lipstickChart,
            title: getTranslated('member_no_earnings_yet', context)!,
            note: getTranslated('member_no_earnings_yet_note', context),
          )
        else
          _Sums(sums: earnings.sums),
        if (earnings.payments.isNotEmpty)
          AuraRowsWidget(
            title: getTranslated('member_payments', context),
            margin: const EdgeInsets.fromLTRB(16, 24, 16, 0),
            children: <Widget>[
              for (final OwnPayment payment in earnings.payments)
                AuraRowWidget(
                  icon: Icons.payments_outlined,
                  title: payment.paidOn == null
                      ? payment.reference
                      : DayNames.named(context, payment.paidOn!),
                  note: payment.paidOn == null ? null : payment.reference,
                  trailing: _Amount(payment.amount),
                ),
            ],
          ),
        if (earnings.lines.isNotEmpty) ...<Widget>[
          AuraSectionTitleWidget(
              title: getTranslated('member_products_sold', context)!,
              note: getTranslated('member_latest_first', context)),
          AuraCardWidget(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Column(children: <Widget>[
              for (final OwnEarning line in earnings.lines) _Line(line: line),
            ]),
          ),
        ],
        if (earnings.page < earnings.lastPage)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: OutlinedButton(
              onPressed: desk.isReadingMore ? null : desk.readMoreEarnings,
              child: Text(getTranslated(
                  desk.isReadingMore ? 'loading' : 'see_more', context)!),
            ),
          ),
      ];
}

class _Sums extends StatelessWidget {
  const _Sums({required this.sums});

  final List<OwnSum> sums;

  @override
  Widget build(BuildContext context) => AuraStageWidget(
        child: Builder(builder: (BuildContext context) {
          final AuraPalette palette = AuraPalette.of(context);
          String written(OwnSum sum, double amount) => amountForMember(
              context, OwnAmount(amount: amount, currency: sum.currency));

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              AuraStageNameWidget(getTranslated('member_expected', context)!,
                  buttons: 0),
              for (final (int at, OwnSum sum) in sums.indexed) ...<Widget>[
                if (at > 0)
                  Divider(height: 30, color: palette.border)
                else
                  const SizedBox(height: 8),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: AuraFigureText(written(sum, sum.expected),
                      size: sums.length > 1 ? 32 : 42, color: palette.text),
                ),
                const SizedBox(height: 8),
                if (sum.approved case final double approved)
                  AuraFactWidget(
                      name: getTranslated('member_approved_sum', context)!,
                      value: written(sum, approved)),
                if (sum.paid case final double paid)
                  AuraFactWidget(
                      name: getTranslated('member_paid_sum', context)!,
                      value: written(sum, paid)),
              ],
            ],
          );
        }),
      );
}

class _Line extends StatelessWidget {
  const _Line({required this.line});

  final OwnEarning line;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: <Widget>[
                Text(line.product,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AuraType.label
                        .copyWith(height: 1.4, color: palette.text)),
                Text(
                    listed(context, <String?>[
                      line.state,
                      if (line.month case final DateTime month)
                        DayNames.month(context, month),
                    ]),
                    style: AuraType.note.copyWith(
                        color: line.isLost
                            ? palette.error
                            : line.isApproved
                                ? palette.success
                                : palette.secondText)),
              ],
            ),
          ),
          _Amount(line.amount, isDimmed: line.isLost),
        ],
      ),
    );
  }
}

class _Amount extends StatelessWidget {
  const _Amount(this.amount, {this.isDimmed = false});

  final OwnAmount amount;
  final bool isDimmed;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);

    return AuraFigureText(
      amountForMember(context, amount),
      size: 17,
      weight: 450,
      color: isDimmed ? palette.mutedText : palette.text,
    );
  }
}
