import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_face_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_stage_widget.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/features/profile/domain/models/profile_info.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// Who is signed in, and at the foot of it the market they work in. The whole of it leads to their profile.
class WhoIsHereWidget extends StatelessWidget {
  const WhoIsHereWidget({super.key, required this.onTap, this.foot});

  final VoidCallback onTap;
  final Widget? foot;

  static const double _face = 64;

  @override
  Widget build(BuildContext context) {
    final ProfileInfoModel? seller =
        context.watch<ProfileController>().userInfoModel;
    final String name = '${seller?.fName ?? ''} ${seller?.lName ?? ''}'.trim();

    return AuraStageWidget(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      onTap: onTap,
      buttons: <Widget>[
        AuraRoundButtonWidget(
          icon: Icons.arrow_forward_rounded,
          label: getTranslated('my_profile', context)!,
          look: AuraRoundLook.lamp,
          onTap: onTap,
        ),
      ],
      child: Column(spacing: 18, children: <Widget>[
        Row(spacing: 14, children: <Widget>[
          AuraFaceWidget(
              size: _face, name: name, address: seller?.imageFullUrl?.path),
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (name.isNotEmpty)
                    AuraNameText(name,
                        maxLines: 2,
                        style: AuraType.words(
                                20, FontWeight.w800, AuraPalette.dark.text)
                            .copyWith(height: 1.3)),
                  Text(getTranslated('profile', context)!,
                      style: AuraType.note
                          .copyWith(color: AuraPalette.dark.secondText)),
                ]),
          ),
          const SizedBox(width: 44),
        ]),
        if (foot != null) foot!,
      ]),
    );
  }
}
