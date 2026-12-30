import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_section_widget.dart';
import 'package:syriacosmeticsmanger/features/action_center/controllers/action_center_controller.dart';
import 'package:syriacosmeticsmanger/features/action_center/domain/models/seller_insight_model.dart';
import 'package:syriacosmeticsmanger/features/action_center/screens/action_center_screen.dart';
import 'package:syriacosmeticsmanger/features/action_center/widgets/action_center_widgets.dart';
import 'package:syriacosmeticsmanger/features/action_center/widgets/insight_action_handler.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// What needs attention, on the home.
///
/// It is not there at all while nothing waits. A card that is always there stops being read; one that
/// only comes when something is wrong is worth looking at.
class ActionCenterCardWidget extends StatelessWidget {
  const ActionCenterCardWidget({super.key});

  /// How many it names before it stops listing and starts counting.
  static const int _named = 3;

  @override
  Widget build(BuildContext context) => Consumer<ActionCenterController>(
        builder: (BuildContext context, ActionCenterController actions, _) {
          final List<SellerInsightModel> waiting = actions.insights;
          if (waiting.isEmpty) return const SizedBox.shrink();
          final int notNamed = waiting.length - _named;

          return Column(children: <Widget>[
            AuraSectionTitleWidget(
              title: getTranslated('action_center', context)!,
              trailing: actions.urgentCount > 0
                  ? Badge(label: Text('${actions.urgentCount}'))
                  : null,
              onViewAll: () => _openAll(context),
            ),
            AuraCardWidget(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(children: <Widget>[
                for (final SellerInsightModel insight in waiting.take(_named))
                  InsightRowWidget(
                    insight: insight,
                    onTap: () => InsightActionHandler.open(context, insight),
                  ),
                if (notNamed > 0) _more(context, notNamed),
              ]),
            ),
          ]);
        },
      );

  Widget _more(BuildContext context, int count) => InkWell(
        onTap: () => _openAll(context),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(66, 14, 12, 14),
          child: Row(children: <Widget>[
            Expanded(
              child: Text('+$count ${getTranslated('more_waiting', context)}',
                  style: AuraType.label
                      .copyWith(color: AuraPalette.of(context).warning)),
            ),
            Icon(Icons.chevron_right_rounded,
                size: 20, color: AuraPalette.of(context).mutedText),
          ]),
        ),
      );

  void _openAll(BuildContext context) => Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const ActionCenterScreen()));
}
