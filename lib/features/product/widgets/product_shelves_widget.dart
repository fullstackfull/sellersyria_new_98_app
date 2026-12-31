import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_chip_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_fair_line_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_pane_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_swipe_hint_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_vessel_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lazy_paginated_list_view.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/addProduct/screens/add_product_tab_view_screen.dart';
import 'package:syriacosmeticsmanger/features/order/screens/order_screen.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/filter_model.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/screens/stock_out_product_screen.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_on_shelf_widget.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';

/// The shelves of the shop, board under board, and over them the button that puts another product on them.
class ProductShelvesWidget extends StatefulWidget {
  const ProductShelvesWidget({
    super.key,
    required this.onClearSearch,
    this.onChosen,
  });

  final VoidCallback onClearSearch;

  /// Where one product is to be chosen instead of opened.
  final ValueChanged<Product>? onChosen;

  @override
  State<ProductShelvesWidget> createState() => _ProductShelvesWidgetState();
}

class _ProductShelvesWidgetState extends State<ProductShelvesWidget> {
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    context.read<ProductController>().readPageOfProducts(context, 1);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ProductController products = context.watch<ProductController>();
    final List<Product>? shelf = products.sellerProductModel?.products;

    if (shelf == null) {
      return AuraUnreadWidget(
        why: products.whyNotRead(ProductController.ofTheShop),
        again: () => products.showProducts(context),
        waiting: const OrderShimmer(),
      );
    }

    return RefreshIndicator(
      onRefresh: () => products.readPageOfProducts(context, 1),
      child: shelf.isEmpty
          ? _NothingHere(
              products: products, onClearSearch: widget.onClearSearch)
          : _shelves(products, shelf),
    );
  }

  Widget _shelves(ProductController products, List<Product> shelf) =>
      LazyPaginatedListView(
        scrollController: _scroll,
        pageSize: 20,
        totalSize: products.sellerProductModel!.totalSize,
        offset: products.sellerProductModel!.offset,
        itemCount: shelf.length,
        padding: const EdgeInsets.only(bottom: Dimensions.floatingNavClearance),
        onPaginate: (int page) => products.readPageOfProducts(context, page),
        header: widget.onChosen == null ? _Head(products: products) : null,
        itemBuilder: (_, int index) => ProductOnShelfWidget(
                key: ValueKey<int?>(shelf[index].id),
                product: shelf[index],
                onChosen: widget.onChosen)
            .animateListEntrance(index),
      );
}

/// How many stand here and in which order, where those are that run out, and what a swipe does.
class _Head extends StatelessWidget {
  const _Head({required this.products});

  final ProductController products;

  static String _order(String? sorting) => switch (sorting) {
        'oldest' => 'oldest_first',
        'best-selling' => 'best_selling_first',
        'most-favorite' => 'most_reviewed_first',
        _ => 'latest_first',
      };

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);
    final FilterModel filter = products.filterModel;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const _RunningLow(),
        AuraSwipeHintWidget(
          list: ProductOnShelfWidget.list,
          words: getTranslated('swipe_a_product', context)!,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
          child: AuraFairLineWidget(
            words: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                    Counted.products.inWords(
                        context, products.sellerProductModel?.totalSize ?? 0),
                    style: AuraType.title.copyWith(color: palette.text)),
                Text(getTranslated(_order(filter.sorting), context)!,
                    style: AuraType.small.copyWith(color: palette.mutedText)),
              ],
            ),
            figure: const _Add(),
          ),
        ),
        if (filter.count > 0)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: AuraChipWidget(
                icon: Icons.close_rounded,
                label: getTranslated('filter_is_on', context)!,
                does: getTranslated('clear_filter', context),
                isChosen: null,
                onTap: () => products.showProducts(context,
                    filter: FilterModel(isApproved: filter.isApproved)),
              ),
            ),
          ),
      ],
    );
  }
}

/// The door to what is running out, with its bottles.
class _RunningLow extends StatelessWidget {
  const _RunningLow();

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);
    final int? count = context.select((ProductController products) =>
        products.stockLimitStatus?.productCount ??
        products.stockOutProductPageSize);

    return AuraPaneWidget(
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      padding: const EdgeInsetsDirectional.fromSTEB(18, 0, 10, 0),
      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => const StockOutProductScreen())),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          for (final (int bottle, int left, double height)
              in const <(int, int, double)>[(2, 4, 58), (4, 0, 50), (1, 6, 54)])
            Padding(
              padding: const EdgeInsetsDirectional.only(top: 12, end: 3),
              child: AuraVesselWidget(
                  product: bottle, left: left, limit: 5, height: height),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: AuraFairLineWidget(
                words: Text(getTranslated('limited_stocks', context)!,
                    style: AuraType.label.copyWith(
                        fontWeight: FontWeight.w800, color: palette.text)),
                figure: (count ?? 0) > 0
                    ? AuraFigureText(count!.grouped,
                        size: 24, color: palette.warning)
                    : const SizedBox.shrink(),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 19),
            child: Icon(Icons.chevron_right_rounded,
                size: 22, color: palette.mutedText),
          ),
        ],
      ),
    );
  }
}

/// Puts another product on the shelves. It stands over them and never on one.
class _Add extends StatelessWidget {
  const _Add();

  @override
  Widget build(BuildContext context) => FilledButton.icon(
        style: FilledButton.styleFrom(
            minimumSize: const Size(0, AuraShape.touch),
            padding: const EdgeInsetsDirectional.fromSTEB(14, 0, 18, 0)),
        onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const AddProductTabView())),
        icon: const Icon(Icons.add_rounded, size: 20),
        label: Text(getTranslated('add_new', context)!),
      );
}

/// Nothing stands here: because of what was searched for, of a filter or of the state that was chosen, or because the
/// shop has nothing yet.
class _NothingHere extends StatelessWidget {
  const _NothingHere({required this.products, required this.onClearSearch});

  final ProductController products;
  final VoidCallback onClearSearch;

  @override
  Widget build(BuildContext context) => CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: <Widget>[
          SliverFillRemaining(hasScrollBody: false, child: _why(context)),
        ],
      );

  Widget _why(BuildContext context) {
    if (products.filterModel.count > 0) {
      return AuraEmptyWidget(
        scene: AuraScene.searchNone,
        title: getTranslated('no_product_fits_the_filter', context)!,
        action: OutlinedButton(
            onPressed: () => products.showProducts(context,
                filter:
                    FilterModel(isApproved: products.filterModel.isApproved)),
            child: Text(getTranslated('clear_filter', context)!)),
      );
    }
    if (products.searched.isNotEmpty) {
      return AuraEmptyWidget(
        scene: AuraScene.searchNone,
        title: getTranslated('no_product_has_this_name', context)!,
        action: OutlinedButton(
            onPressed: onClearSearch,
            child: Text(getTranslated('clear', context)!)),
      );
    }
    return switch (products.filterModel.isApproved) {
      'denied' => AuraEmptyWidget(
          scene: AuraScene.star,
          title: getTranslated('no_product_was_refused', context)!,
          action: const _Add()),
      'new_product' => AuraEmptyWidget(
          scene: AuraScene.hourglass,
          title: getTranslated('no_product_waits', context)!,
          action: const _Add()),
      _ => AuraEmptyWidget(
          scene: AuraScene.shelf,
          title: getTranslated('no_product_found', context)!,
          action: const _Add()),
    };
  }
}
