import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_icon_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_page_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_paper_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_photo_stack_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_unread_widget.dart';
import 'package:syriacosmeticsmanger/features/member/controllers/member_controller.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/own_goods.dart';
import 'package:syriacosmeticsmanger/features/member/screens/own_list_screen.dart';
import 'package:syriacosmeticsmanger/features/member/widgets/member_ways.dart';
import 'package:syriacosmeticsmanger/features/member/widgets/share_own_page.dart';
import 'package:syriacosmeticsmanger/features/member/widgets/where_the_changes_are_widget.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';

/// The products a member recommends, in the lists they stand in on the page.
class OwnGoodsScreen extends StatefulWidget {
  const OwnGoodsScreen({super.key});

  @override
  State<OwnGoodsScreen> createState() => _OwnGoodsScreenState();
}

class _OwnGoodsScreenState extends State<OwnGoodsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<MemberController>().readGoods();
    });
  }

  void _open([OwnList? list]) =>
      openForMember<void>(context, OwnListScreen(list: list));

  @override
  Widget build(BuildContext context) {
    final MemberController desk = context.watch<MemberController>();
    final OwnGoods? goods = desk.goods;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AuraPageBarWidget(
        name: getTranslated('member_my_products', context)!,
        offers: goods == null || desk.isLocked
            ? null
            : Padding(
                padding: const EdgeInsetsDirectional.only(end: 12),
                child: AuraRoundButtonWidget(
                  icon: Icons.add_rounded,
                  label: getTranslated('member_new_list', context)!,
                  look: AuraRoundLook.lamp,
                  onTap: _open,
                ),
              ),
      ),
      body: goods == null
          ? AuraUnreadWidget(
              why: desk.whyNotRead(MemberPart.goods),
              again: desk.readGoods,
              waiting: const AuraBonesWidget(of: AuraBones.row, count: 4))
          : RefreshIndicator(
              onRefresh: desk.readAgain,
              child: ListView(
                padding: const EdgeInsets.only(
                    top: 8, bottom: Dimensions.floatingNavClearance),
                children: <Widget>[
                  if (desk.page!.changes.written.isNotEmpty)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 16),
                      child: WhereTheChangesAreWidget(),
                    ),
                  if (goods.lists.isEmpty) _nothing(desk),
                  for (final OwnList list in goods.lists)
                    _ListOnThePage(
                      list: list,
                      kind: goods.kinds[list.kind],
                      onTap: desk.isLocked ? null : () => _open(list),
                    ),
                ],
              ),
            ),
    );
  }

  Widget _nothing(MemberController desk) => AuraEmptyWidget(
        scene: AuraScene.shelf,
        title: getTranslated('member_no_products_yet', context)!,
        note: getTranslated('member_no_products_yet_note', context),
        action: desk.isLocked
            ? null
            : FilledButton(
                onPressed: _open,
                child: Text(getTranslated('member_new_list', context)!)),
      );
}

class _ListOnThePage extends StatelessWidget {
  const _ListOnThePage(
      {required this.list, required this.kind, required this.onTap});

  final OwnList list;
  final String? kind;
  final VoidCallback? onTap;

  static const int _seen = 4;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);

    return AuraPaperWidget(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: <Widget>[
                    Text(list.heading,
                        style: AuraType.title.copyWith(color: palette.text)),
                    if (kind != null && kind != list.heading)
                      Text(kind!,
                          style: AuraType.note
                              .copyWith(color: palette.secondText)),
                  ],
                ),
              ),
              if (!list.isShown)
                AuraPillWidget(
                    text: getTranslated('member_list_is_hidden', context)!,
                    color: palette.mutedText),
              if (onTap != null)
                Icon(Icons.chevron_right_rounded,
                    size: 22, color: palette.mutedText),
            ],
          ),
          const SizedBox(height: 14),
          Row(spacing: 12, children: <Widget>[
            if (list.products.isNotEmpty)
              AuraPhotoStackWidget(
                urls: <String>[
                  for (final OwnProduct product in list.products.take(_seen))
                    product.picture
                ],
                count: list.products.length,
              ),
            Expanded(
              child: Text(
                  list.products.isEmpty
                      ? getTranslated('member_list_is_empty', context)!
                      : Counted.products.inWords(context, list.products.length),
                  style: AuraType.note.copyWith(color: palette.secondText)),
            ),
            if (list.share case final String share)
              Builder(
                builder: (BuildContext context) => AuraIconButtonWidget(
                  icon: Icons.ios_share_rounded,
                  label: getTranslated('member_share', context)!,
                  onTap: () => shareOwnPage(context, share),
                ),
              ),
          ]),
        ],
      ),
    );
  }
}
