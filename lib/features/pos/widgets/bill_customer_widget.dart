import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_face_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_spoken.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/customer_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/pos_customer_id.dart';
import 'package:syriacosmeticsmanger/features/pos/screens/add_new_customer_screen.dart';
import 'package:syriacosmeticsmanger/features/pos/screens/customer_search_screen.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_letters.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';
import 'package:syriacosmeticsmanger/theme/aura_page_transitions.dart';

/// Whom the bill is for, at its head. A touch chooses another customer, the button writes a new one down.
class BillCustomerWidget extends StatelessWidget {
  const BillCustomerWidget({super.key});

  static void choose(BuildContext context) {
    AuraOpening.touched(context);
    Navigator.push(context,
        MaterialPageRoute<void>(builder: (_) => const CustomerSearchScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);
    final CustomerController customer = context.watch<CustomerController>();
    final bool isWalkIn = PosCustomerId.isWalkIn(customer.customerId);
    final String name = isWalkIn
        ? getTranslated('walk_in_customer', context)!
        : customer.customerSelectedName ?? '';
    final String phone = customer.customerSelectedMobile ?? '';
    final bool hasPhone = !isWalkIn && phone.contains(RegExp('[1-9]'));

    return Row(children: <Widget>[
      Expanded(
        child: Semantics(
          button: true,
          label: auraSpoken(<String?>[
            '${getTranslated('customer', context)}: $name',
            if (hasPhone) phone
          ]),
          excludeSemantics: true,
          child: InkWell(
            borderRadius: BorderRadius.circular(AuraShape.inner),
            onTap: () => choose(context),
            child: Row(spacing: 12, children: <Widget>[
              AuraFaceWidget(name: isWalkIn ? '' : name, size: 48),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    AuraNameText(name,
                        maxLines: AuraLetters.areLarge(context) ? 2 : 1,
                        style: AuraType.title.copyWith(color: palette.text)),
                    if (hasPhone)
                      Text(phone,
                          textDirection: TextDirection.ltr,
                          style: AuraType.note
                              .copyWith(color: palette.mutedText))
                    else
                      Text(getTranslated('choose_a_customer', context)!,
                          style:
                              AuraType.small.copyWith(color: palette.accent)),
                  ],
                ),
              ),
            ]),
          ),
        ),
      ),
      AuraRoundButtonWidget(
        icon: Icons.person_add_alt_rounded,
        label: getTranslated('add_new_customer', context)!,
        onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
                builder: (_) => const AddNewCustomerScreen())),
      ),
    ]);
  }
}
