import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_pill_widget.dart';
import 'package:syriacosmeticsmanger/features/ai/controllers/ai_controller.dart';
import 'package:syriacosmeticsmanger/features/ai/widgets/helper_pen_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// How often the helper may still be asked.
class GeneratesLeftCount extends StatelessWidget {
  const GeneratesLeftCount({super.key});

  @override
  Widget build(BuildContext context) {
    if (!HelperPenWidget.isOffered(context)) return const SizedBox.shrink();
    final int? left =
        context.select<AiController, int?>((AiController helper) => helper.genLimit);

    return left == null
        ? const SizedBox.shrink()
        : Center(
            child: AuraPillWidget(
              text: '${getTranslated('generates_left', context)}: $left',
              color: AuraPalette.of(context).primary,
            ),
          );
  }
}
