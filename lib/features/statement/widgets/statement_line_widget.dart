import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_fair_line_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_figure_text.dart';
import 'package:syriacosmeticsmanger/features/order_details/screens/order_details_screen.dart';
import 'package:syriacosmeticsmanger/features/statement/domain/models/statement_models.dart';
import 'package:syriacosmeticsmanger/features/statement/widgets/balance_thread_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// One line of the ledger: what it was and by how much, the order or the payout it belongs to, and what
/// the balance became with it. The day stands over its first line; beside every line runs the thread of
/// the balance.
class StatementLineWidget extends StatelessWidget {
  const StatementLineWidget({
    super.key,
    required this.entry,
    required this.line,
    required this.threads,
    this.before,
  });

  final StatementEntryModel entry;
  final int line;
  final BalanceThreads threads;

  /// The line above it.
  final StatementEntryModel? before;

  DateTime? get _day => DayNames.dateOnly(entry.createdAt);

  bool get _startsADay =>
      _day != null && _day != DayNames.dateOnly(before?.createdAt);

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);

    return CustomPaint(
      painter: _MarginPainter(
        thread: BalanceThreadPainter(
          threads: threads,
          line: line,
          currency: entry.currencyCode ?? '',
          colours: <Color>[palette.successMark, palette.accent],
          rest: palette.border,
          isLeftToRight: Directionality.of(context) == TextDirection.ltr,
        ),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: _MarginPainter.width),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (_startsADay)
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(4, 20, 16, 2),
                child: Semantics(
                  header: true,
                  child: Text(DayNames.near(context, _day!),
                      style:
                          AuraType.label.copyWith(color: palette.mutedText)),
                ),
              ),
            _whatItWas(context),
          ],
        ),
      ),
    );
  }

  Widget _whatItWas(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);
    final TextStyle quiet =
        AuraType.note.copyWith(fontSize: 13, color: palette.mutedText);

    // Every line opens the thing that produced it, which is what makes the balance checkable rather
    // than merely visible.
    return InkWell(
      onTap: entry.orderId == null
          ? null
          : () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => OrderDetailsScreen(orderId: entry.orderId))),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(4, 11, 16, 11),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 3,
          children: <Widget>[
            AuraFairLineWidget(
              words: Text(
                  getTranslated('ledger_${entry.entryType}', context) ??
                      entry.entryType,
                  style: AuraType.label
                      .copyWith(fontSize: 15, color: palette.text)),
              figure: _amount(context),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: <Widget>[
                Expanded(
                    child: Text(DayNames.hour(context, entry.createdAt),
                        style: quiet)),
                // What the balance became: read from the ledger, not added up here.
                Text('${getTranslated('balance', context)}  ', style: quiet),
                AuraFigureText(
                    PriceConverter.convertPrice(context, entry.balanceAfter),
                    size: 15,
                    color: palette.secondText,
                    markColor: palette.mutedText),
              ],
            ),
            if (_origin(context).isNotEmpty)
              Text(_origin(context), style: quiet),
            // Money still inside the return window, and when it comes out.
            if (entry.isPending && entry.availableAt != null)
              Text(
                  '${getTranslated('available_on', context)} '
                  '${DayNames.day(context, entry.availableAt)}',
                  style: quiet.copyWith(
                      fontWeight: FontWeight.w700, color: palette.warning)),
          ],
        ),
      ),
    );
  }

  Widget _amount(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);
    final String amount = PriceConverter.convertPrice(
        context, entry.isCredit ? entry.credit : entry.debit);

    return AuraFigureText(
      '\u2066${entry.isCredit ? '+' : '−'} $amount\u2069',
      size: 18,
      weight: 500,
      color: entry.isCredit ? palette.success : palette.text,
      markColor: palette.mutedText,
    );
  }

  /// Whether the server's own words say something that the line does not say already.
  bool get _isMoreToldOfIt {
    final String told = entry.description?.trim() ?? '';

    return told.isNotEmpty &&
        !(entry.orderId != null &&
            RegExp('^\\D{0,14}${entry.orderId}\$').hasMatch(told));
  }

  String _origin(BuildContext context) => <String>[
        if (entry.orderId != null)
          '${getTranslated('order', context) ?? ''} ${auraApart('#${entry.orderId}')}',
        if (entry.payoutReference case final String payout) auraApart(payout),
        if (entry.settlementReference case final String settlement)
          auraApart(settlement),
        if (_isMoreToldOfIt) auraApart(entry.description!),
      ].join('\n');
}

/// Leaves the margin of the paper to the thread.
class _MarginPainter extends CustomPainter {
  const _MarginPainter({required this.thread});

  static const double width = 58;

  final BalanceThreadPainter thread;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..translate(thread.isLeftToRight ? 12 : size.width - width + 12, 0);
    thread.paint(canvas, Size(width - 24, size.height));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MarginPainter old) => thread.shouldRepaint(old.thread);
}
