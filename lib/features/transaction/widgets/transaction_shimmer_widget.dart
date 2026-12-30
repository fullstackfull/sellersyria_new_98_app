import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_bones_widget.dart';

/// The road of the withdrawals while it is asked for.
class TransactionShimmerWidget extends StatelessWidget {
  const TransactionShimmerWidget({super.key, this.count = 6});

  final int count;

  @override
  Widget build(BuildContext context) =>
      AuraBonesWidget(of: AuraBones.row, count: count);
}
