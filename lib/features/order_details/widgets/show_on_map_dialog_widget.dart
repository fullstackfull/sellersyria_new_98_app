import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/features/order/widgets/place_map_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// The place an order goes to, on a map that can be moved. An address nobody pointed out on a map says so.
class ShowOnMapDialogWidget extends StatelessWidget {
  const ShowOnMapDialogWidget({super.key, required this.billingAddressData});

  final BillingAddressData? billingAddressData;

  LatLng? get _place {
    final double? lat =
        double.tryParse('${billingAddressData?.latitude}'.trim());
    final double? lng =
        double.tryParse('${billingAddressData?.longitude}'.trim());
    return lat == null || lng == null || (lat == 0 && lng == 0)
        ? null
        : LatLng(lat, lng);
  }

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);
    final LatLng? place = _place;

    return AuraSheetWidget(
      title: getTranslated('location', context)!,
      child: place == null
          ? Center(
              child: AuraEmptyWidget(
                scene: AuraScene.pin,
                title: getTranslated('no_location_available', context)!,
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (billingAddressData?.address != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Text(billingAddressData!.address!,
                        style: AuraType.note
                            .copyWith(height: 1.5, color: palette.secondText)),
                  ),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AuraShape.card),
                  child: SizedBox(
                    height: 360,
                    child: PlaceMapWidget(
                      place: place,
                      zoom: 15,
                      marks: <Widget>[
                        MarkerLayer(markers: <Marker>[
                          Marker(
                              point: place,
                              width: 46,
                              height: 46,
                              child: const PlacePinWidget()),
                        ]),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                    'OpenStreetMap   ${place.latitude.toStringAsFixed(5)}, ${place.longitude.toStringAsFixed(5)}',
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.center,
                    style: AuraType.small.copyWith(
                        fontWeight: FontWeight.w500, color: palette.mutedText)),
              ],
            ),
    );
  }
}
