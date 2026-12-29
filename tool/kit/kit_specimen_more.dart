import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_answer_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_bottle_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_count_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_figures_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_levels_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_main_figure_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_niche_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_night_panel_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_quantity_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_readable_bars.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_rings_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_segments_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_skyline_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_stage_name_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_stock_niche_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_swipe_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_urgency_mark.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_waiting_widget.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// The parts of the kit that pages are filled with, once each, with figures that are nobody's.
class KitSpecimenMore extends StatelessWidget {
  const KitSpecimenMore({super.key});

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);

    return Material(
      type: MaterialType.transparency,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 18,
          children: <Widget>[
            const AuraNightPanelWidget(
              child: AuraMainFigureWidget(
                  name: 'الرصيد القابل للسحب',
                  value: 'SAR 12,480.50',
                  note: 'يصل خلال يومين'),
            ),
            AuraWaitingWidget(
              figure: '13',
              words: 'طلبًا بانتظار قبولك',
              onTap: () {},
              after: <AuraCountPillWidget>[
                AuraCountPillWidget(
                    figure: '1,204', words: 'بانتظار التجهيز', onTap: () {}),
                AuraCountPillWidget(
                    figure: '2', words: 'طلبات استرداد', onTap: () {}),
              ],
            ),
            const AuraNothingWaitsWidget(words: 'لا شيء بانتظارك هنا'),
            AuraStageWidget(
              buttons: <Widget>[
                AuraRoundButtonWidget(
                    icon: Icons.format_list_bulleted_rounded,
                    label: 'list',
                    onTap: () {}),
              ],
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  AuraStageNameWidget('المبيعات', note: '145 طلبًا'),
                  AuraCountWidget('186,252,500SYP'),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 14,
              children: <Widget>[
                for (final AuraUrgency urgency in AuraUrgency.values)
                  AuraUrgencyMark(urgency),
                AuraNameText('Aura Trading Co.',
                    style: AuraType.note.copyWith(color: palette.secondText)),
              ],
            ),
            AuraStageWidget(
              child: AuraSkylineWidget(
                label: 'sales',
                chosen: 24,
                onChosen: (_) {},
                written: (double most) => 'SAR ${most.round()},000',
                bars: <AuraBar>[
                  for (int day = 0; day < 31; day++)
                    AuraBar(
                      value: day > 24 ? null : 3 + (day * 7) % 11,
                      before: 4 + (day * 5) % 8,
                      wentBack: day > 24 ? null : (day * 3) % 5 * .3,
                      spoken: '$day',
                      name: switch (day) {
                        0 => '1 ديسمبر',
                        15 => '16 ديسمبر',
                        30 => '31 ديسمبر',
                        _ => null,
                      },
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: <Widget>[
                  AuraSegmentsWidget<int>(segments: const <int, String>{
                    0: 'اليوم',
                    1: 'هذا الأسبوع',
                    2: 'هذا الشهر'
                  }, chosen: 1, onChosen: (_) {}),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 10,
                      children: <Widget>[
                        for (final (int product, int left, String? note)
                            in <(int, int, String?)>[
                          (1, 32, null),
                          (2, 4, 'ينفد خلال 6 أيام'),
                          (3, 0, null),
                        ])
                          AuraStockNicheWidget(
                            product: product,
                            left: left,
                            limit: 10,
                            name: 'صابون للاستحمام القطن',
                            brand: 'Amberleaf',
                            note: note,
                            onTap: () {},
                            onMore: () {},
                          ),
                      ],
                    ),
                  ),
                  Row(spacing: 10, children: <Widget>[
                    for (final (
                          AuraBottle bottle,
                          double level,
                          AuraLevel state
                        ) in <(AuraBottle, double, AuraLevel)>[
                      (AuraBottle.jar, .6, AuraLevel.plenty),
                      (AuraBottle.pump, .9, AuraLevel.plenty),
                      (AuraBottle.square, 0, AuraLevel.gone),
                    ])
                      Expanded(
                        child: AuraNicheWidget(
                          height: 128,
                          child: AuraBottleWidget(
                              bottle: bottle, level: level, state: state),
                        ),
                      ),
                  ]),
                  AuraQuantityWidget(
                      quantity: 12, words: 'قطع في المخزن', onChanged: (_) {}),
                  AuraSwipeRowWidget(
                    towardsEnd: AuraSwipeAct(
                        icon: Icons.check_rounded,
                        label: 'اقبل',
                        onDone: () {}),
                    towardsStart: AuraSwipeAct(
                        icon: Icons.call_outlined,
                        label: 'اتصل',
                        isForward: false,
                        onDone: () {}),
                    child: Container(
                      height: 84,
                      alignment: Alignment.center,
                      decoration:
                          AuraShape.paper(context, corner: AuraShape.stage),
                      child: Text('طلب 100259',
                          style:
                              AuraType.label.copyWith(color: palette.text)),
                    ),
                  ),
                  Wrap(spacing: 8, runSpacing: 8, children: <Widget>[
                    for (final (String status, String text)
                        in <(String, String)>[
                      ('pending', 'بانتظار القبول'),
                      ('confirmed', 'مؤكد'),
                      ('processing', 'يُجهّز'),
                      ('out_for_delivery', 'مع المندوب'),
                      ('delivered', 'وصل'),
                      ('canceled', 'ملغي'),
                    ])
                      AuraPillWidget.ofOrder(context,
                          status: status, text: text),
                  ]),
                  AuraFiguresWidget(
                      margin: EdgeInsets.zero,
                      figures: <AuraFigure>[
                        AuraFigure(
                            name: 'المبيعات',
                            value: 'SAR 8,737.61',
                            icon: Icons.payments_outlined,
                            onTap: () {}),
                        const AuraFigure(name: 'الطلبات', value: '184'),
                        AuraFigure(
                            name: 'المرتجعات',
                            value: '12',
                            color: palette.error),
                        const AuraFigure(
                            name: 'متوسط التجهيز', value: 'يومان'),
                      ]),
                  const AuraGroupWidget(
                    title: 'المبالغ',
                    margin: EdgeInsets.zero,
                    child: Column(children: <Widget>[
                      AuraFactWidget(
                          name: 'مجموع المنتجات', value: 'SAR 310.00'),
                      AuraFactWidget(name: 'طريقة الدفع', value: 'بطاقة'),
                      AuraFactWidget(
                          name: 'المجموع', value: 'SAR 318.00', isStrong: true),
                    ]),
                  ),
                  AuraRowsWidget(
                    title: 'المتجر',
                    margin: EdgeInsets.zero,
                    children: <Widget>[
                      AuraRowWidget(
                          icon: Icons.storefront_outlined,
                          title: 'بيانات المتجر',
                          note: 'الاسم والشعار والعنوان',
                          onTap: () {}),
                      AuraRowWidget(
                          icon: Icons.lock_outline_rounded,
                          title: 'الأمان',
                          onTap: () {}),
                    ],
                  ),
                  const AuraNoticeWidget(
                      icon: Icons.info_outline_rounded,
                      title: 'المتجر متوقف',
                      margin: EdgeInsets.zero,
                      child: Text('لا يصلك أي طلب جديد حتى تعيد فتحه.')),
                  CustomButtonWidget(btnTxt: 'احفظ', onTap: () {}),
                  CustomButtonWidget(
                      btnTxt: 'لاحقًا',
                      backgroundColor: palette.mutedText,
                      onTap: () {}),
                  const CustomButtonWidget(btnTxt: 'لا يمكن بعد'),
                  const Center(child: AuraRingsWidget()),
                ],
              ),
            ),
            AuraChoicesWidget(
              choices: const <int, String>{
                0: 'الكل',
                1: 'بانتظارك',
                2: 'مؤكدة',
                3: 'مع المندوب'
              },
              counts: const <int, int>{0: 2979, 1: 66, 2: 55, 3: 66},
              chosen: 1,
              onChosen: (_) {},
            ),
            AuraSectionTitleWidget(
                title: 'الأكثر مبيعًا',
                note: 'آخر ثلاثين يومًا',
                onViewAll: () {}),
            const AuraBonesWidget(of: AuraBones.stage, height: 230),
            const AuraBonesWidget(of: AuraBones.niches, height: 128),
            const AuraBonesWidget(of: AuraBones.row, count: 2),
            const AuraEmptyWidget(
                scene: AuraScene.bagEmpty,
                title: 'لا توجد طلبات بعد',
                note: 'يظهر هنا كل طلب جديد لحظة وصوله.'),
            const Padding(
              padding: EdgeInsets.all(16),
              child: AuraAnswerWidget.done(
                  title: 'قُبل الطلب', note: 'انتقل إلى التجهيز.'),
            ),
            const Padding(
              padding: EdgeInsets.all(16),
              child: AuraAnswerWidget.refused(
                  title: 'لم يُقبل الطلب', note: 'أُلغي من العميل قبل قليل.'),
            ),
            AuraSheetWidget(
              title: 'طلب 100259',
              actions: <Widget>[
                FilledButton(onPressed: () {}, child: const Text('اقبل الطلب')),
              ],
              child: const Text('محتوى الورقة'),
            ),
            Wrap(
              alignment: WrapAlignment.center,
              children: <Widget>[
                for (final AuraScene scene in AuraScene.values)
                  AuraSceneWidget(scene, size: 96),
              ],
            ),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              children: <Widget>[
                for (final AuraStrip strip in AuraStrip.values)
                  AuraStripWidget(strip, height: 88, level: .6),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
