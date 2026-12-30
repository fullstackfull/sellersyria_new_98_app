import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_scene_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// A list that has nothing in it, said in the words of one translation key.
class NoDataScreen extends StatelessWidget {
  const NoDataScreen({
    super.key,
    this.title = 'nothing_found',
    this.scene = AuraScene.searchNone,
    this.padding = const EdgeInsets.all(16),
  });

  final String? title;
  final AuraScene scene;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => AuraEmptyWidget(
        scene: scene,
        title: getTranslated(title, context)!,
        padding: padding,
      );
}
