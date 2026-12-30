import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_stage_widget.dart';

/// The stage of a page that has no button in its corner.
class AuraNightPanelWidget extends StatelessWidget {
  const AuraNightPanelWidget({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(20),
    this.margin = const EdgeInsets.symmetric(horizontal: 16),
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) => AuraStageWidget(
      onTap: onTap, padding: padding, margin: margin, child: child);
}
