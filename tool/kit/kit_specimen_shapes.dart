import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_calendar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_ring_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_stamp_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_ticket_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_wheel_widget.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// The shapes of AURA's own world that carry something: rings, tickets, receipts, stamps, a calendar.
class KitSpecimenShapes extends StatelessWidget {
  const KitSpecimenShapes({super.key});

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);

    Widget ticket(String worth, String name, String until, bool isSpent) =>
        AuraTicketWidget(
          isSpent: isSpent,
          onTap: () {},
          worth: AuraFigureText(worth,
              size: 34,
              color: isSpent ? palette.mutedText : palette.accentBright),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(name,
                  style: AuraType.title.copyWith(
                      color: isSpent ? palette.secondText : palette.text)),
              const SizedBox(height: 4),
              Text(until,
                  style: AuraType.note.copyWith(color: palette.secondText)),
            ],
          ),
        );

    return Material(
      type: MaterialType.transparency,
      child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 22,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: <Widget>[
                  AuraRingWidget(
                    part: .92,
                    before: .8,
                    spoken: '92%',
                    child:
                        AuraFigureText('92%', size: 34, color: palette.text),
                  ),
                  AuraRingWidget(
                    part: .38,
                    isOfConcern: true,
                    spoken: '38%',
                    child:
                        AuraFigureText('38%', size: 34, color: palette.text),
                  ),
                ],
              ),
              ticket('15%', 'RAMADAN15', 'حتى 28 فبراير، 214 مرة', false),
              ticket('40 SAR', 'WELCOME40', 'انتهى في 3 ديسمبر', true),
              AuraReceiptWidget(
                head: Text('طلب 100259',
                    style: AuraType.title.copyWith(color: palette.text)),
                lines: const <Widget>[
                  AuraFactWidget(name: 'مجموع المنتجات', value: '310.00 SAR'),
                  AuraFactWidget(name: 'التوصيل', value: '18.00 SAR'),
                  AuraFactWidget(
                      name: 'خصم الرمز RAMADAN15',
                      value: '\u2066-46.50 SAR\u2069'),
                ],
                foot: Row(children: <Widget>[
                  Expanded(
                    child: Text('دُفع بالبطاقة، 22 ديسمبر',
                        style: AuraType.note
                            .copyWith(color: palette.secondText)),
                  ),
                  const AuraStampWidget(words: 'مدفوع', size: 84),
                ]),
                total: const AuraFactWidget(
                    name: 'الإجمالي', value: '281.50 SAR', isStrong: true),
              ),
              AuraCalendarWidget(
                first: DateTime(2024),
                last: DateTime(2026, 12, 28),
                from: DateTime(2026, 12, 9),
                to: DateTime(2026, 12, 22),
                isSpan: true,
                onChosen: (_, __) {},
              ),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(spacing: 10, children: <Widget>[
                  Expanded(
                    child: AuraWheelWidget(
                        label: 'hour',
                        isRound: true,
                        values: <String>[
                          for (int hour = 1; hour < 13; hour++) '$hour',
                        ],
                        chosen: 9,
                        onChosen: (_) {}),
                  ),
                  Expanded(
                    child: AuraWheelWidget(
                        label: 'minute',
                        isRound: true,
                        values: <String>[
                          for (int minute = 0; minute < 60; minute++)
                            '$minute'.padLeft(2, '0'),
                        ],
                        chosen: 30,
                        onChosen: (_) {}),
                  ),
                ]),
              ),
            ],
          )),
    );
  }
}
