import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_notice_widget.dart';
import 'package:syriacosmeticsmanger/features/inventory/domain/models/inventory_models.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/helper/date_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// What must be sold before a day, or can no longer be sold because that day is over.
class BatchesThatExpireWidget extends StatelessWidget {
  const BatchesThatExpireWidget(
      {super.key, required this.batches, required this.isOver});

  final List<ProductBatchModel> batches;
  final bool isOver;

  @override
  Widget build(BuildContext context) {
    if (batches.isEmpty) return const SizedBox.shrink();
    final AuraPalette palette = AuraPalette.of(context);

    return AuraNoticeWidget(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      icon: Icons.event_busy_outlined,
      color: isOver ? palette.error : palette.warning,
      title:
          getTranslated(isOver ? 'expired_batches' : 'expiring_soon', context)!,
      child: Column(children: <Widget>[
        for (final ProductBatchModel batch in batches)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(batch.batchNumber ?? '#${batch.id}',
                        style: AuraType.label.copyWith(color: palette.text)),
                    if (batch.expiryDate != null)
                      Text(
                          '${getTranslated(isOver ? 'expired_since' : 'expires', context)} '
                          '${DateConverter.isoStringToLocalDateOnly(batch.expiryDate!)}',
                          style: AuraType.note
                              .copyWith(color: palette.secondText)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              AuraFigureText(batch.quantity.grouped,
                  size: 24, color: palette.text),
            ]),
          ),
      ]),
    );
  }
}
