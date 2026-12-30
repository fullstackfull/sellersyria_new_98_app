import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_product_name_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_stage_widget.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product_details/screens/product_details_screen.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_light.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';
import 'package:syriacosmeticsmanger/theme/aura_motion.dart';

/// The three that sold most, on blocks as high as their places: the first in the middle and in the light.
class BestSellersPodiumWidget extends StatelessWidget {
  const BestSellersPodiumWidget({super.key, required this.first});

  final List<Product> first;

  static const int places = 3;

  /// How the places stand from one end of the stage to the other, with the height of each block.
  static const List<(int, double)> _blocks = <(int, double)>[
    (1, 62),
    (0, 96),
    (2, 42),
  ];

  @override
  Widget build(BuildContext context) => AuraStageWidget(
        padding: const EdgeInsets.fromLTRB(12, 22, 12, 0),
        child: Column(children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              for (final (int place, double height) in _blocks)
                Expanded(
                  child: _Winner(
                      product: first[place], place: place, block: height),
                ),
            ],
          ),
          Builder(
            builder: (BuildContext context) => Container(
              padding: const EdgeInsets.fromLTRB(4, 14, 4, 18),
              decoration: BoxDecoration(
                  border: Border(
                      top: BorderSide(
                          color: AuraPalette.of(context).strongBorder))),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  for (final (int place, _) in _blocks)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: AuraProductNameWidget(
                            name: first[place].name,
                            brand: first[place].brand?.name,
                            maxLines: 5,
                            style: AuraType.small.copyWith(
                                height: 1.4,
                                color: AuraPalette.of(context).text)),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ]),
      );
}

class _Winner extends StatelessWidget {
  const _Winner({
    required this.product,
    required this.place,
    required this.block,
  });

  final Product product;
  final int place;
  final double block;

  bool get _isFirst => place == 0;

  @override
  Widget build(BuildContext context) => MergeSemantics(
        child: AuraPressWidget(
          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => ProductDetailsScreen(productModel: product))),
          child: Column(children: <Widget>[
            AuraPhotoWidget(
                url: product.thumbnailFullUrl?.path ?? '',
                width: _isFirst ? 94 : 76,
                height: _isFirst ? 112 : 88,
                corners: BorderRadius.vertical(
                    top: Radius.circular(_isFirst ? 47 : 38)),
                label: product.name),
            _Block(
                height: block,
                isLit: _isFirst,
                sold: product.totalQtySold ?? 0),
          ]),
        ),
      );
}

/// The block a winner stands on, which rises to its height once.
class _Block extends StatelessWidget {
  const _Block({required this.height, required this.isLit, required this.sold});

  final double height;
  final bool isLit;
  final int sold;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);
    final Color ink = isLit ? AuraLight.onSandLamp : palette.text;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: AuraMotion.isReducedByDevice(context)
          ? Duration.zero
          : AuraMotion.grow,
      curve: AuraMotion.curve,
      builder: (BuildContext context, double risen, Widget? figure) =>
          Container(
        width: double.infinity,
        height: 34 + (height - 34) * risen,
        margin: const EdgeInsets.symmetric(horizontal: 3),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
          gradient: isLit ? AuraLight.lampOf(AuraLight.sandLamp) : null,
          color: isLit ? null : palette.fill,
        ),
        child: figure,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
          AuraFigureText(sold.grouped, size: isLit ? 32 : 22, color: ink),
          if (isLit)
            Text(getTranslated('sold', context)!,
                style: AuraType.small.copyWith(color: ink)),
        ]),
      ),
    );
  }
}
