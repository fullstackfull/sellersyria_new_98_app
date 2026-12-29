import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/show_aura_photos.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_details_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// The photographs the courier took at the door, large enough to see what is on them. One is pressed to
/// look at it closely and to go through the others.
class ProofsOfDeliveryWidget extends StatelessWidget {
  const ProofsOfDeliveryWidget({super.key, required this.images});

  final List<VerificationImages> images;

  @override
  Widget build(BuildContext context) {
    final List<String> photos = <String>[
      for (final VerificationImages image in images)
        if (image.imageFullUrl?.path?.isNotEmpty ?? false)
          image.imageFullUrl!.path!,
    ];
    if (photos.isEmpty) return const SizedBox.shrink();
    final String name = getTranslated('completed_service_picture', context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AuraSectionTitleWidget(
            title: name, padding: const EdgeInsets.fromLTRB(4, 12, 4, 10)),
        SizedBox(
          height: 176,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: photos.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (BuildContext context, int index) => GestureDetector(
              onTap: () {
                AuraHaptics.light();
                showAuraPhotos(context, photos, at: index);
              },
              child: Semantics(
                button: true,
                child: AuraPhotoWidget(
                  url: photos[index],
                  width: photos.length == 1 ? 280 : 132,
                  height: 176,
                  corners: BorderRadius.circular(20),
                  label: '$name ${index + 1}',
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
