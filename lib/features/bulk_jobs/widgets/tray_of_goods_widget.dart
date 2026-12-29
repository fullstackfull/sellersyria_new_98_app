import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_press_widget.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';
import 'package:syriacosmeticsmanger/theme/aura_motion.dart';

/// The products a change is for, taken from the shelf and set on a tray over the buttons. A tap on one puts it back.
class TrayOfGoodsWidget extends StatefulWidget {
  const TrayOfGoodsWidget(
      {super.key,
      required this.goods,
      required this.onPutBack,
      required this.onClear});

  final List<Product> goods;
  final ValueChanged<Product> onPutBack;
  final VoidCallback onClear;

  @override
  State<TrayOfGoodsWidget> createState() => _TrayOfGoodsWidgetState();
}

class _TrayOfGoodsWidgetState extends State<TrayOfGoodsWidget> {
  final ScrollController _along = ScrollController();

  static const double _picture = 46;

  @override
  void didUpdateWidget(TrayOfGoodsWidget old) {
    super.didUpdateWidget(old);
    WidgetsBinding.instance.addPostFrameCallback((_) => _showTheLast());
  }

  @override
  void dispose() {
    _along.dispose();
    super.dispose();
  }

  void _showTheLast() {
    if (!mounted || !_along.hasClients) return;
    final double end = _along.position.maxScrollExtent;
    AuraMotion.isReducedByDevice(context)
        ? _along.jumpTo(end)
        : _along.animateTo(end,
            duration: AuraMotion.lightIn, curve: AuraMotion.curve);
  }

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(children: <Widget>[
          Expanded(
            child: Row(children: <Widget>[
              Flexible(
                child: Text(getTranslated('bulk_selected', context) ?? '',
                    style:
                        AuraType.label.copyWith(color: palette.secondText)),
              ),
              const SizedBox(width: 10),
              Text('${widget.goods.length}',
                  style:
                      AuraType.figure(26, weight: 400, color: palette.text)),
            ]),
          ),
          TextButton(
            onPressed: widget.onClear,
            child: Text(getTranslated('bulk_put_all_back', context) ?? ''),
          ),
        ]),
        SizedBox(
          height: _picture + 8,
          child: ListView.separated(
            controller: _along,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(top: 6),
            itemCount: widget.goods.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, int at) => _onTheTray(widget.goods[at], palette),
          ),
        ),
        // The board they stand on.
        DecoratedBox(
          decoration: BoxDecoration(
              color: palette.strongBorder,
              borderRadius: BorderRadius.circular(2)),
          child: const SizedBox(height: 3),
        ),
        const SizedBox(height: 4),
      ],
    );
  }

  Widget _onTheTray(Product product, AuraPalette palette) =>
      TweenAnimationBuilder<double>(
        key: ValueKey<int?>(product.id),
        tween: Tween<double>(
            begin: AuraMotion.isReducedByDevice(context) ? 1 : .5, end: 1),
        duration: AuraMotion.lightOut,
        curve: AuraMotion.open,
        builder: (_, double size, Widget? child) => Transform.scale(
            scale: size, alignment: Alignment.bottomCenter, child: child),
        child: AuraPressWidget(
          label:
              '${getTranslated('bulk_put_back', context)}: ${product.name ?? ''}',
          onTap: () => widget.onPutBack(product),
          child: AuraPhotoWidget(
            url: product.thumbnailFullUrl?.path ?? '',
            width: _picture,
            height: _picture,
            corners: const BorderRadius.vertical(
                top: Radius.circular(_picture / 2), bottom: Radius.circular(4)),
          ),
        ),
      );
}
