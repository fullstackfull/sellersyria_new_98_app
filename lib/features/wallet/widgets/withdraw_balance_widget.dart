import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_edit_dialog_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_stage_name_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/show_aura_sheet.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura_logo_widget.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/features/profile/domain/models/profile_info.dart';
import 'package:syriacosmeticsmanger/features/statement/screens/statement_screen.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// The balance as the card it is paid out to: what can be taken out now, whose it is, and the way to the
/// entries it was made of.
class WithdrawBalanceWidget extends StatelessWidget {
  const WithdrawBalanceWidget({super.key, required this.wallet, this.owner});

  final Wallet? wallet;

  /// The name on the card.
  final String? owner;

  @override
  Widget build(BuildContext context) {
    final Wallet? wallet = this.wallet;
    final (String amount, String? currencies) = wallet == null
        ? ('—', null)
        : balanceApart(PriceConverter.amountOfBalance(
            context, wallet.totalEarning ?? 0, wallet.currencies,
            truncate: true));

    return AuraStageWidget(
      litBy: amount,
      padding: EdgeInsets.zero,
      buttons: <Widget>[
        AuraRoundButtonWidget(
          icon: Icons.receipt_long_outlined,
          label: getTranslated('statement', context)!,
          onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                  builder: (BuildContext context) => const StatementScreen())),
        ),
      ],
      child: CustomPaint(
        painter: _LinesOnTheCard(
            isRtl: Directionality.of(context) == TextDirection.rtl),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              AuraStageNameWidget(getTranslated('balance_withdraw', context)!),
              const SizedBox(height: 14),
              AuraCountWidget(amount,
                  size: 54, markColor: AuraPalette.dark.accent),
              if (currencies != null) CurrenciesTogetherWidget(currencies),
              const SizedBox(height: 34),
              Row(spacing: 16, children: <Widget>[
                const _Chip(),
                Expanded(
                  child: Text(owner ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AuraType.label
                          .copyWith(color: AuraPalette.dark.secondText)),
                ),
                const AuraLogoWidget(
                    height: 30, width: 56, onDark: true, isSign: true),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}

/// The balance and the currencies it holds, apart: the figure stays whole and its currencies are said
/// under it.
(String, String?) balanceApart(String balance) {
  final int at = balance.indexOf(' (');

  return at < 0
      ? (balance, null)
      : (
          balance.substring(0, at),
          balance.substring(at + 2, balance.length - 1)
        );
}

/// Says under a balance that the sales of several currencies stand in it, side by side.
class CurrenciesTogetherWidget extends StatelessWidget {
  const CurrenciesTogetherWidget(this.currencies, {super.key});

  final String currencies;

  @override
  Widget build(BuildContext context) => Text(
        getTranslated('balance_of_several_currencies', context)!
            .replaceAll('{currencies}', '\u2066$currencies\u2069'),
        style: AuraType.note
            .copyWith(color: AuraPalette.of(context).secondText),
      );
}

/// Asks how much of the balance is taken out, and where to.
Future<void> askForAWithdrawal(BuildContext context) {
  final double balance = Provider.of<ProfileController>(context, listen: false)
          .userInfoModel
          ?.wallet
          ?.totalEarning ??
      0;

  return showAuraSheet<void>(
      context, (_) => CustomEditDialogWidget(totalEarning: balance));
}

/// Fine round lines, as they are printed on a bank card. They come out of its far upper corner and end above the line of the name.
class _LinesOnTheCard extends CustomPainter {
  const _LinesOnTheCard({required this.isRtl});

  final bool isRtl;

  static const int _lines = 9;

  /// How far the first and the last line stand from the corner, as a part of the height of the card.
  static const double _first = .18;
  static const double _last = .68;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRRect(RRect.fromRectAndRadius(
        Offset.zero & size, const Radius.circular(AuraShape.stage)));
    for (int line = 0; line < _lines; line++) {
      final double along = line / (_lines - 1);
      canvas.drawCircle(
          Offset(isRtl ? 0 : size.width, 0),
          size.height * (_first + (_last - _first) * along),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2
            ..color =
                AuraPalette.dark.accent.withValues(alpha: .34 * (1 - along)));
    }
  }

  @override
  bool shouldRepaint(_LinesOnTheCard old) => old.isRtl != isRtl;
}

/// The chip of a bank card, in the sand of the house.
class _Chip extends StatelessWidget {
  const _Chip();

  @override
  Widget build(BuildContext context) => const SizedBox(
      width: 40, height: 29, child: CustomPaint(painter: _ChipPainter()));
}

class _ChipPainter extends CustomPainter {
  const _ChipPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final RRect chip =
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(7));
    canvas.drawRRect(
        chip,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              Color(0xFFC0E5FB),
              AuraPalette.sand,
              Color(0xFF3E8EC6)
            ],
          ).createShader(Offset.zero & size));

    final Paint line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = const Color(0x8C142F48);
    final Rect middle = Rect.fromCenter(
        center: size.center(Offset.zero),
        width: size.width * .36,
        height: size.height * .5);
    canvas.drawRRect(
        RRect.fromRectAndRadius(middle, const Radius.circular(4)), line);
    for (final double y in <double>[size.height * .34, size.height * .66]) {
      canvas
        ..drawLine(Offset(0, y), Offset(middle.left, y), line)
        ..drawLine(Offset(middle.right, y), Offset(size.width, y), line);
    }
    canvas
      ..drawLine(Offset(middle.center.dx, 0), middle.topCenter, line)
      ..drawLine(middle.bottomCenter, Offset(middle.center.dx, size.height), line);
  }

  @override
  bool shouldRepaint(_ChipPainter old) => false;
}
