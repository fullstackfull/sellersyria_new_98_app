import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_segments_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// How much comes off a price: the figure, typed as large as it will stand on the ticket, and beside it
/// whether it is a share of the price or an amount of money.
class AuraOffFieldWidget extends StatelessWidget {
  const AuraOffFieldWidget({
    super.key,
    required this.controller,
    required this.currencyMark,
    this.isPercent = true,
    this.onPercent,
    this.fault,
    this.onChanged,
    this.digits,
    this.textInputAction = TextInputAction.next,
  });

  final TextEditingController? controller;

  /// The currency an amount is meant in.
  final String currencyMark;
  final bool isPercent;

  /// Hears whether it is a share now. Without it nothing but a share can be taken off.
  final ValueChanged<bool>? onPercent;
  final String? fault;
  final ValueChanged<String>? onChanged;

  /// How many digits it may have, if there is an end to them.
  final int? digits;
  final TextInputAction textInputAction;

  static const double _height = 58;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);

    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
      Expanded(
        child: TextFormField(
          controller: controller,
          onChanged: onChanged,
          textAlign: TextAlign.center,
          textInputAction: textInputAction,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.allow(RegExp('[0-9.]')),
            if (digits != null) LengthLimitingTextInputFormatter(digits),
          ],
          style: AuraType.figure(34, weight: 300, color: palette.text),
          decoration: InputDecoration(
            hintText: '0',
            hintStyle:
                AuraType.figure(34, weight: 300, color: palette.mutedText),
            errorText: fault,
            errorMaxLines: 3,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
        ),
      ),
      const SizedBox(width: 12),
      Semantics(
        label: getTranslated('discount_type', context),
        child: AuraSegmentsWidget<bool>(
          isWide: false,
          height: _height,
          segments: <bool, String>{
            if (onPercent != null) false: currencyMark,
            true: '%',
          },
          chosen: isPercent || onPercent == null,
          onChosen: onPercent ?? (_) {},
        ),
      ),
    ]);
  }
}
