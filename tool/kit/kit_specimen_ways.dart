import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_search_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_bubble_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_busy_mark_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_chart_list_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_chip_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_deed_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_history_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_journey_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_key_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_paper_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_photo_stack_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_price_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_product_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_shares_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_stars_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_state_mark.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_stepper_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_swipe_hint_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_tick_tiles_widget.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// What goes on: the way of one order, what happened to it, the goods in it, what customers gave and wrote.
class KitSpecimenWays extends StatefulWidget {
  const KitSpecimenWays({super.key});

  @override
  State<KitSpecimenWays> createState() => _KitSpecimenWaysState();
}

class _KitSpecimenWaysState extends State<KitSpecimenWays> {
  final TextEditingController _searched = TextEditingController();
  int _pieces = 2;

  @override
  void dispose() {
    _searched.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);

    return Material(
      type: MaterialType.transparency,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 22,
          children: <Widget>[
            CustomSearchFieldWidget(
              controller: _searched,
              hint: 'رقم الطلب أو الاسم أو الجوال',
              prefix: '',
              iconPressed: () {},
              isFilter: true,
              filterAction: () {},
            ),
            AuraCardWidget(
              child: Column(spacing: 18, children: <Widget>[
                Row(children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        AuraFigureText('102999',
                            size: 20, weight: 450, color: palette.text),
                        Text('زياد تستاني، 5 قطع',
                            style: AuraType.note
                                .copyWith(color: palette.mutedText)),
                      ],
                    ),
                  ),
                  const AuraPhotoStackWidget(
                      urls: <String>['', '', ''], count: 5),
                ]),
                AuraJourneyWidget.ofOrder(context, 'confirmed'),
                CustomButtonWidget(btnTxt: 'ابدأ التجهيز', onTap: () {}),
              ]),
            ),
            AuraJourneyWidget.ofOrder(context, 'pending'),
            AuraJourneyWidget.ofOrder(context, 'delivered'),
            AuraJourneyWidget.ofOrder(context, 'canceled'),
            const AuraJourneyWidget(at: 1, steps: <AuraStep>[
              AuraStep(icon: Icons.edit_outlined, name: 'المنتج'),
              AuraStep(icon: Icons.sell_outlined, name: 'السعر والمخزون'),
              AuraStep(icon: Icons.image_outlined, name: 'الصور'),
            ]),
            AuraCardWidget(
              child: AuraHistoryWidget(happenings: <AuraHappening>[
                AuraHappening(
                    name: 'وصل الطلب',
                    when: 'اليوم، 10:48 ص',
                    icon: AuraState.waiting.icon),
                AuraHappening(
                    name: 'قبِله المتجر',
                    when: 'اليوم، 10:52 ص',
                    note: 'سارة، المتجر',
                    icon: AuraState.confirmed.icon),
                AuraHappening(
                    name: 'يُجهَّز الآن',
                    when: 'اليوم، 11:05 ص',
                    icon: AuraState.prepared.icon,
                    happened: AuraHappened.last),
                AuraHappening(
                    name: 'خارج للتوصيل',
                    icon: AuraState.onTheRoad.icon,
                    happened: AuraHappened.ahead),
                AuraHappening(
                    name: 'وصل إلى العميل',
                    icon: AuraState.delivered.icon,
                    happened: AuraHappened.ahead),
              ]),
            ),
            AuraCardWidget(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(children: <Widget>[
                AuraProductRowWidget(
                    url: '',
                    name: 'ماء ورد من لونارا باي',
                    brand: 'Lunara Bay',
                    note: 'قطعتان، الواحدة 96.00 SAR',
                    figure: '192.00 SAR',
                    onTap: () {}),
                const Divider(height: 1, indent: 86, endIndent: 16),
                AuraProductRowWidget(
                    url: '',
                    name: 'Kohlune Rose water shampoo 1074',
                    note: 'بيع منه 8',
                    warning: 'ينفد خلال 6 أيام',
                    figure: '75.50 SAR',
                    onTap: () {}),
              ]),
            ),
            AuraCardWidget(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: <Widget>[
                  Row(spacing: 12, children: <Widget>[
                    Text('4.3',
                        style: AuraType.figure(40, color: palette.text)),
                    const AuraStarsWidget(rating: 4.3, size: 20),
                  ]),
                  const AuraSharesWidget(shares: <AuraShare>[
                    AuraShare(name: 'ممتاز', part: .72, figure: '72%'),
                    AuraShare(name: 'جيد', part: .18, figure: '18%'),
                    AuraShare(name: 'ضعيف', part: .1, figure: '10%'),
                  ]),
                ],
              ),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                AuraStepperWidget(
                    quantity: _pieces,
                    most: 5,
                    onChanged: (int now) => setState(() => _pieces = now)),
                AuraChipWidget(label: 'وردي', isChosen: true, onTap: () {}),
                AuraChipWidget(label: 'مرجاني', count: 4, onTap: () {}),
                AuraChipWidget(
                    label: 'هذا الأسبوع',
                    icon: Icons.close_rounded,
                    does: 'كل الأيام',
                    isChosen: null,
                    onTap: () {}),
                const AuraBusyMarkWidget(),
              ],
            ),
            const Column(spacing: 6, children: <Widget>[
              AuraBubbleWidget(
                  isMine: false,
                  isLastOfRun: false,
                  child: Text('السلام عليكم، متى يصل الطلب؟')),
              AuraBubbleWidget(
                  isMine: false, when: '10:48', child: Text('رقمه 102999')),
              AuraBubbleWidget(
                  isMine: true,
                  when: '10:52',
                  child: Text('وعليكم السلام، يخرج اليوم مع المندوب.')),
            ]),
            AuraChoicesWidget<String>(
              padding: EdgeInsets.zero,
              chosen: 'pending',
              choices: const <String, String>{
                'all': 'الكل',
                'pending': 'بانتظارك',
                'confirmed': 'مؤكد',
                'processing': 'قيد التجهيز',
              },
              counts: const <String, int>{'all': 14, 'pending': 3},
              onChosen: (_) {},
            ),
            AuraTickTilesWidget(ticks: <AuraTick>[
              AuraTick(
                  name: 'مدفوع',
                  icon: Icons.payments_outlined,
                  isOn: true,
                  onChanged: (_) {}),
              AuraTick(
                  name: 'لم يُدفع بعد',
                  icon: Icons.hourglass_empty_rounded,
                  isOn: false,
                  onChanged: (_) {}),
            ]),
            AuraPaperWidget(
              padding: const EdgeInsets.all(16),
              onTap: () {},
              child: const AuraPriceWidget(
                  now: 'SAR 76.00',
                  before: 'SAR 80.00',
                  off: '-5%',
                  size: 26,
                  isInLine: true),
            ),
            AuraDeedSheetWidget(
              title: 'إلغاء الطلب 102999؟',
              action: 'ألغِ الطلب',
              done: 'أُلغي الطلب',
              refused: 'لم يُلغَ الطلب',
              isGrave: true,
              onDeed: () async => null,
              child: const Text('يُخبَر العميل بذلك، ولا يمكن الرجوع عنه.'),
            ),
            const AuraSwipeHintWidget(
                list: 'specimen',
                padding: EdgeInsets.zero,
                words: 'اسحب الطلب نحو النهاية لقبوله، ونحو البداية للاتصال.'),
            AuraKeyWidget(marks: <String, Color>{
              'هذا الشهر': palette.successMark,
              'الشهر الماضي': palette.before,
            }),
            const AuraCardWidget(
              child: AuraChartListWidget(
                order: 'الأحدث أولًا',
                lines: <AuraChartLine>[
                  AuraChartLine(
                      name: 'الاثنين 28 ديسمبر',
                      figure: '0.00 SAR',
                      note: '0 طلب'),
                  AuraChartLine(
                      name: 'الأحد 27 ديسمبر',
                      figure: '1,919.80 SAR',
                      note: '9 طلبات'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
