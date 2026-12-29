import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/amounts_in_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_photo_stack_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_stamp_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_unread_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/invoice_model.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/receipt_sum.dart';
import 'package:syriacosmeticsmanger/features/pos/screens/invoice_print_screen.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/receipt_content_widget.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// The receipt of a sale that was just made: what the cashier hands back, and under it the paper that goes with the goods.
class InVoiceScreen extends StatefulWidget {
  const InVoiceScreen({super.key, this.orderId});

  final int? orderId;

  @override
  State<InVoiceScreen> createState() => _InVoiceScreenState();
}

class _InVoiceScreenState extends State<InVoiceScreen> {
  @override
  void initState() {
    super.initState();
    _read();
  }

  Future<void> _read() async {
    await context.read<CartController>().getInvoiceData(widget.orderId);
    if (mounted) await context.read<ShopController>().getShopInfo();
  }

  @override
  Widget build(BuildContext context) {
    final CartController till = context.watch<CartController>();
    final InvoiceModel? sale = till.invoice;

    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('invoice', context)),
      body: sale == null
          ? AuraUnreadWidget(
              why: till.whyNotRead(CartController.receipt),
              again: _read,
              waiting: const _StillInTheMachine())
          : _receipt(context, sale),
      bottomNavigationBar: sale == null ? null : _foot(context, sale),
    );
  }

  Widget _receipt(BuildContext context, InvoiceModel sale) {
    final ReceiptSum sum = ReceiptSum.of(sale);
    final ReceiptInk ink = ReceiptInk.ofThePage(AuraPalette.of(context));

    return AmountsInWidget(
      currencyCode: sale.currencyCode,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: <Widget>[
          _HandBackWidget(sale: sale, sum: sum),
          AuraReceiptWidget(
            margin: const EdgeInsets.only(top: 12),
            lines: <Widget>[
              ReceiptContentWidget(
                  shop: context.watch<ShopController>().shopModel,
                  sale: sale,
                  sum: sum,
                  orderId: widget.orderId,
                  ink: ink),
            ],
            foot: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: <Widget>[
                ReceiptThanksWidget(ink: ink),
                AuraStampWidget(
                    words: getTranslated('paid', context)!, size: 84),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _foot(BuildContext context, InvoiceModel sale) =>
      AuraBottomBarWidget(children: <Widget>[
        OutlinedButton.icon(
          onPressed: () => InVoicePrintScreen.show(context,
              sale: sale,
              shop: context.read<ShopController>().shopModel,
              orderId: widget.orderId),
          icon: const Icon(Icons.print_outlined, size: 20),
          label: Text(getTranslated('print', context)!),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).maybePop(),
          child: Text(getTranslated('next_sale', context)!),
        ),
      ]);
}

/// The one figure the cashier needs while the customer still stands there.
class _HandBackWidget extends StatelessWidget {
  const _HandBackWidget({required this.sale, required this.sum});

  final InvoiceModel sale;
  final ReceiptSum sum;

  @override
  Widget build(BuildContext context) {
    final bool isSomethingLeft = double.parse(
            PriceConverter.convertPriceWithoutSymbol(context, sum.change)) >
        0;
    final List<String> pictures = <String>[
      for (final InvoiceLine line in sale.lines)
        if ((line.picture ?? '').isNotEmpty) line.picture!,
    ];

    return AuraStageWidget(
      margin: EdgeInsets.zero,
      child: Builder(
        builder: (BuildContext context) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(spacing: 12, children: <Widget>[
              Expanded(
                child: Text(
                    getTranslated(
                        isSomethingLeft
                            ? 'give_back_to_the_customer'
                            : 'paid_in_full',
                        context)!,
                    style: AuraType.title
                        .copyWith(color: AuraPalette.of(context).text)),
              ),
              if (pictures.isNotEmpty)
                AuraPhotoStackWidget(
                    urls: pictures, count: sale.lines.length),
            ]),
            const SizedBox(height: 6),
            AuraCountWidget(PriceConverter.convertPrice(
                context, isSomethingLeft ? sum.change : sum.total)),
          ],
        ),
      ),
    );
  }
}

/// While the sale is read back, the paper is still to come.
class _StillInTheMachine extends StatelessWidget {
  const _StillInTheMachine();

  @override
  Widget build(BuildContext context) => const SingleChildScrollView(
        physics: NeverScrollableScrollPhysics(),
        child: Column(spacing: 14, children: <Widget>[
          AuraBonesWidget(of: AuraBones.stage, count: 1, height: 150),
          AuraBonesWidget(of: AuraBones.row, count: 6),
        ]),
      );
}
