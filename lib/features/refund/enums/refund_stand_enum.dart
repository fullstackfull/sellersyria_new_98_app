import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_state_mark.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// Where a request for money stands: how it is drawn, and which word says it.
enum RefundStand {
  waiting('pending', AuraState.waiting),
  approved('approved', AuraState.confirmed),
  refunded('refunded', AuraState.delivered),
  rejected('rejected', AuraState.gone);

  const RefundStand(this.word, this.mark);

  /// As the server writes it, which is also the name of its word.
  final String word;
  final AuraState mark;

  static RefundStand of(String? status) => values.firstWhere(
        (RefundStand stand) => stand.word == status?.toLowerCase(),
        orElse: () => waiting,
      );

  Color colorOf(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);

    return switch (this) {
      waiting => palette.warning,
      approved => palette.secondText,
      refunded => palette.success,
      rejected => palette.error,
    };
  }
}
