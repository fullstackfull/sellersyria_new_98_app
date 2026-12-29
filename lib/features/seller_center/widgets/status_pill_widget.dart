import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_pill_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// A KYC or payout status as a coloured pill, so the same state always reads
/// the same colour wherever it appears.
class StatusPillWidget extends StatelessWidget {
  final String status;
  const StatusPillWidget({super.key, required this.status});

  static Color colorOf(BuildContext context, String status) {
    final AuraPalette palette = AuraPalette.of(context);

    return switch (status) {
      'verified' || 'approved' || 'paid' || 'not_required' => palette.success,
      'pending' || 'requested' || 'under_review' || 'processing' => palette.warning,
      'rejected' || 'failed' || 'expired' => palette.error,
      _ => palette.mutedText,
    };
  }

  @override
  Widget build(BuildContext context) =>
      AuraPillWidget(text: getTranslated(status, context) ?? status, color: colorOf(context, status));
}
