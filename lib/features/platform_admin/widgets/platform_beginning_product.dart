import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_bottle_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_levels_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_niche_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_stage_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// A product while it is written down: a bottle that fills with every field that is needed, beside the name and the code
/// as they are typed. Once a picture is chosen it stands in the niche instead.
class PlatformBeginningProduct extends StatelessWidget {
  const PlatformBeginningProduct(
      {super.key,
      required this.name,
      required this.code,
      required this.picture,
      required this.filled,
      required this.note});

  final String name;
  final String code;
  final PlatformPickedPicture? picture;

  /// How much of what is needed is there, from nothing to one.
  final double filled;
  final String note;

  @override
  Widget build(BuildContext context) => AuraStageWidget(
        margin: EdgeInsets.zero,
        child: Builder(builder: (BuildContext context) {
          final AuraPalette palette = AuraPalette.of(context);

          return Row(children: <Widget>[
            AuraNicheWidget(
              width: 96,
              height: 128,
              child: Stack(
                  alignment: AlignmentDirectional.bottomEnd,
                  children: <Widget>[
                    if (picture case final PlatformPickedPicture picture)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 22, 8, 8),
                        child: Image.memory(picture.bytes, fit: BoxFit.contain),
                      ),
                    AuraBottleWidget(
                      bottle: AuraBottle.drop,
                      level: filled,
                      state: filled == 0
                          ? AuraLevel.gone
                          : filled < 1
                              ? AuraLevel.low
                              : AuraLevel.plenty,
                      height: picture == null ? 92 : 44,
                    ),
                  ]),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    AuraNameText(name,
                        maxLines: 3,
                        style:
                            AuraType.words(17, FontWeight.w800, palette.text)
                                .copyWith(height: 1.35)),
                    if (code.isNotEmpty)
                      Text(code,
                          textDirection: TextDirection.ltr,
                          style: AuraType.words(
                                  13, FontWeight.w600, palette.accent)
                              .copyWith(height: 1.7, letterSpacing: 1.4)),
                    const SizedBox(height: 6),
                    Text(note,
                        style: AuraType.note
                            .copyWith(height: 1.5, color: palette.secondText)),
                  ]),
            ),
          ]);
        }),
      );
}
