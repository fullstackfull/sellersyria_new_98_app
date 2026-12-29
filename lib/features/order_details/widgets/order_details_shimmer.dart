import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_bones_widget.dart';

/// The page of an order while it is on its way: its stage, the goods under it, and the bill.
class OrderDetailsShimmer extends StatelessWidget {
  const OrderDetailsShimmer({super.key});

  @override
  Widget build(BuildContext context) => const SingleChildScrollView(
        physics: NeverScrollableScrollPhysics(),
        child: Column(children: <Widget>[
          AuraBonesWidget(
              of: AuraBones.stage,
              height: 330,
              padding: EdgeInsets.fromLTRB(16, 4, 16, 14)),
          AuraBonesWidget(
              of: AuraBones.row,
              count: 3,
              height: 78,
              padding: EdgeInsets.symmetric(horizontal: 16)),
          AuraBonesWidget(
              height: 200, padding: EdgeInsets.fromLTRB(16, 14, 16, 0)),
        ]),
      );
}
