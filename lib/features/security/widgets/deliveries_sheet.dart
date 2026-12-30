import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_history_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/show_aura_sheet.dart';
import 'package:syriacosmeticsmanger/features/security/controllers/security_controller.dart';
import 'package:syriacosmeticsmanger/features/security/domain/models/security_models.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Shows what was sent to [system], or to all of them, and what each answered.
Future<void> showDeliveries(BuildContext context, SecurityController security,
    {WebhookModel? system}) {
  security.showDeliveriesFor(system?.id);

  return showAuraSheet<void>(context, (_) => _Deliveries(system: system));
}

/// One message to a system, as it is told in a list: what it was about, when, and what came back.
AuraHappening happeningOf(BuildContext context, WebhookDeliveryModel sent,
    {String? to}) {
  String fact(String word, Object value) =>
      '${getTranslated(word, context)}: $value';
  final String quote =
      <String?>[sent.error, sent.responseBody].nonNulls.join('\n').trim();
  final bool isWaiting =
      !sent.delivered && sent.responseCode == null && sent.attempts == 0;

  return AuraHappening(
    name: getTranslated(sent.event, context)!,
    icon: sent.delivered
        ? Icons.check_rounded
        : isWaiting
            ? Icons.hourglass_top_rounded
            : Icons.close_rounded,
    happened: sent.delivered
        ? AuraHappened.once
        : isWaiting
            ? AuraHappened.ahead
            : AuraHappened.wrong,
    when: DayNames.dayAndHour(context, sent.createdAt),
    note: <String>[
      if (to != null) fact('sent_to', auraApart(to)),
      if (isWaiting)
        getTranslated('on_its_way_to_the_system', context)!
      else if (sent.responseCode == null)
        getTranslated('no_answer', context)!
      else
        fact('answered_with', sent.responseCode!),
      if (sent.attempts > 1) fact('attempts', sent.attempts),
      if (sent.nextAttemptAt != null)
        fact('next_attempt', DayNames.dayAndHour(context, sent.nextAttemptAt)),
      if (quote.isNotEmpty) '«${auraApart(quote)}»',
    ].join('\n'),
  );
}

class _Deliveries extends StatelessWidget {
  const _Deliveries({this.system});

  final WebhookModel? system;

  @override
  Widget build(BuildContext context) {
    final SecurityController security = context.watch<SecurityController>();
    final List<WebhookDeliveryModel>? sent = security.deliveriesOf;

    return AuraSheetWidget(
      title: getTranslated(
          system == null ? 'recent_deliveries' : 'deliveries', context)!,
      child: sent == null
          ? AuraUnreadWidget.line(
              why: security.refusalOf('deliveries'),
              again: () => security.showDeliveriesFor(system?.id),
              waiting: const AuraBonesWidget(
                  height: 58, count: 4, padding: EdgeInsets.zero),
            )
          : sent.isEmpty
              ? AuraEmptyWidget(
                  scene: AuraScene.van,
                  sceneSize: 120,
                  title: getTranslated(
                      'nothing_has_been_sent_to_this_yet', context)!)
              : AuraHistoryWidget(happenings: <AuraHappening>[
                  for (final WebhookDeliveryModel one in sent)
                    happeningOf(context, one,
                        to: system == null
                            ? security.webhooks
                                .where((WebhookModel system) =>
                                    system.id == one.webhookId)
                                .firstOrNull
                                ?.name
                            : null),
                ]),
    );
  }
}
