import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_journey_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_stage_widget.dart';
import 'package:syriacosmeticsmanger/features/returns/domain/models/return_models.dart';
import 'package:syriacosmeticsmanger/features/returns/enums/return_stand_enum.dart';
import 'package:syriacosmeticsmanger/features/returns/widgets/return_widgets.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// The head of a return: the parcel as it stands now, what is in it, and the way back to the shelf.
class ReturnStageWidget extends StatelessWidget {
  const ReturnStageWidget({super.key, required this.shipment});

  final ReturnShipmentModel shipment;

  @override
  Widget build(BuildContext context) => AuraStageWidget(
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
        child: Builder(builder: _inside),
      );

  Widget _inside(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);
    final ReturnStand stand = shipment.stand;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                AuraFigureText('${shipment.qty}',
                    size: 58, color: palette.text),
                Text(getTranslated('quantity', context)!,
                    style: AuraType.note.copyWith(color: palette.mutedText)),
                const SizedBox(height: 10),
                Text(shipment.goodsName(context),
                    style: AuraType.title
                        .copyWith(height: 1.45, color: palette.text)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          AuraSceneWidget(stand.scene, size: 132),
        ]),
        const SizedBox(height: 18),
        if (stand == ReturnStand.unknown)
          Text(ReturnStand.inWords(context, shipment.status),
              style: AuraType.label.copyWith(color: stand.colorOf(context)))
        else
          AuraJourneyWidget(
            at: stand == ReturnStand.rejected
                ? 0
                : ReturnStand.way.indexOf(stand),
            left: stand == ReturnStand.rejected ? _step(context, stand) : null,
            steps: <AuraStep>[
              for (final ReturnStand stop in ReturnStand.way)
                _step(context, stop),
            ],
          ),
      ],
    );
  }

  AuraStep _step(BuildContext context, ReturnStand stand) =>
      AuraStep(icon: stand.icon, name: stand.nameOf(context));
}
