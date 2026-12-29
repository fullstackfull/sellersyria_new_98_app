import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_scene_widget.dart';
import 'package:syriacosmeticsmanger/localization/app_localization.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// How far goods have come on their way back to the shelf, and how that is drawn.
enum ReturnStand {
  authorized(
      'authorized', AuraScene.parcel, Icons.assignment_return_outlined),
  inTransit('in_transit', AuraScene.van, Icons.local_shipping_outlined),
  received('received', AuraScene.parcelOpen, Icons.inventory_2_outlined),
  restocked('restocked', AuraScene.shelf, Icons.check_rounded),
  rejected('rejected', AuraScene.candleOut, Icons.close_rounded),

  /// A state the app has no picture for: the server names it.
  unknown('', AuraScene.parcel, Icons.hourglass_empty_rounded);

  const ReturnStand(this._named, this.scene, this.icon);

  /// What the server calls it.
  final String _named;
  final AuraScene scene;
  final IconData icon;

  /// The way of goods that are taken back.
  static const List<ReturnStand> way = <ReturnStand>[
    authorized,
    inTransit,
    received,
    restocked,
  ];

  static ReturnStand of(String status) =>
      values.firstWhere((ReturnStand stand) => stand._named == status,
          orElse: () => unknown);

  String nameOf(BuildContext context) => inWords(context, _named);

  /// The word of a state, or the name the server gives it where the app has none.
  static String inWords(BuildContext context, String status) {
    final String name = 'return_status_$status';
    final String words = getTranslated(name, context) ?? name;

    return words == name ? status.toTitleCase() : words;
  }

  Color colorOf(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);

    return switch (this) {
      restocked => palette.success,
      received => palette.secondText,
      rejected => palette.error,
      _ => palette.warning,
    };
  }
}
