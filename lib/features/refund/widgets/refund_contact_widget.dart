import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_face_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_round_button_widget.dart';
import 'package:syriacosmeticsmanger/helper/open_outside.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// Someone a refund is about, one touch away from being called or written to. Only the ways there are.
class RefundContactWidget extends StatelessWidget {
  const RefundContactWidget({
    super.key,
    required this.name,
    required this.image,
    this.phone,
    this.email,
  });

  final String name;
  final String? image;
  final String? phone;
  final String? email;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);
    final String number = phone ?? '';
    final String address = email ?? '';

    return Row(children: <Widget>[
      AuraFaceWidget(name: name, address: image, size: 50),
      const SizedBox(width: 13),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(name, style: AuraType.title.copyWith(color: palette.text)),
            if (number.isNotEmpty)
              Text(number,
                  textDirection: TextDirection.ltr,
                  style: AuraType.note.copyWith(color: palette.secondText)),
          ],
        ),
      ),
      if (address.isNotEmpty)
        AuraRoundButtonWidget(
          icon: Icons.mail_outline_rounded,
          label: '${getTranslated('email', context)} $name',
          onTap: () =>
              openOutside(context, '${Uri(scheme: 'mailto', path: address)}'),
        ),
      if (number.isNotEmpty) ...<Widget>[
        const SizedBox(width: 8),
        AuraRoundButtonWidget(
          icon: Icons.call_outlined,
          label: '${getTranslated('call', context)} $name',
          onTap: () => openOutside(context, 'tel:$number'),
        ),
      ],
    ]);
  }
}
