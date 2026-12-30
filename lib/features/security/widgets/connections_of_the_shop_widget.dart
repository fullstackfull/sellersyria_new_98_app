import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_busy_mark_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_history_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_more_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_pane_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_section_widget.dart';
import 'package:syriacosmeticsmanger/features/security/controllers/security_controller.dart';
import 'package:syriacosmeticsmanger/features/security/domain/models/security_models.dart';
import 'package:syriacosmeticsmanger/features/security/domain/rights_in_words.dart';
import 'package:syriacosmeticsmanger/features/security/widgets/deliveries_sheet.dart';
import 'package:syriacosmeticsmanger/features/security/widgets/key_of_a_system_widget.dart';
import 'package:syriacosmeticsmanger/features/security/widgets/key_sheet.dart';
import 'package:syriacosmeticsmanger/features/security/widgets/line_to_a_system_widget.dart';
import 'package:syriacosmeticsmanger/features/security/widgets/system_sheet.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/listed.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// What other systems have to do with the shop: the keys they open it with, and the lines on which it tells
/// them what happens.
class ConnectionsOfTheShopWidget extends StatelessWidget {
  const ConnectionsOfTheShopWidget({super.key, required this.security});

  final SecurityController security;

  static const int _lastSent = 4;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AuraSectionTitleWidget(
            title: getTranslated('api_keys', context)!,
            note: getTranslated(
                'a_key_is_shown_once_and_can_never_be_read_again', context),
            padding: const EdgeInsetsDirectional.only(start: 4, bottom: 12),
          ),
          if (security.keys.isEmpty) _nothing(context, 'no_keys_yet'),
          for (final ApiKeyModel key in security.keys)
            _KeyCard(
              apiKey: key,
              may: key.scopes.isEmpty
                  ? getTranslated('can_read_nothing', context)!
                  : rightsInWords(
                      context, key.scopes, security.permissionGroups),
              onRevoke: key.usable
                  ? () => askToRevokeKey(context, security, key)
                  : null,
            ),
          AuraSectionTitleWidget(
            title: getTranslated('webhooks', context)!,
            note: getTranslated(
                'we_call_these_when_something_happens_in_your_shop', context),
            padding:
                const EdgeInsetsDirectional.only(start: 4, top: 22, bottom: 12),
          ),
          if (security.webhooks.isEmpty) _nothing(context, 'no_endpoints_yet'),
          for (final WebhookModel system in security.webhooks)
            _SystemCard(system: system, security: security),
          if (security.deliveries.isNotEmpty) ...<Widget>[
            AuraSectionTitleWidget(
              title: getTranslated('recent_deliveries', context)!,
              padding: const EdgeInsetsDirectional.only(
                  start: 4, top: 22, bottom: 12),
              trailing: TextButton(
                onPressed: () => showDeliveries(context, security),
                child: Text(getTranslated('show_all', context)!),
              ),
            ),
            AuraHistoryWidget(happenings: <AuraHappening>[
              for (final WebhookDeliveryModel sent
                  in security.deliveries.take(_lastSent))
                happeningOf(context, sent,
                    to: security.webhooks
                        .where((WebhookModel system) =>
                            system.id == sent.webhookId)
                        .firstOrNull
                        ?.name),
            ]),
          ],
        ],
      );

  Widget _nothing(BuildContext context, String words) => Padding(
        padding: const EdgeInsetsDirectional.only(start: 4, bottom: 6),
        child: Text(getTranslated(words, context)!,
            style: AuraType.note
                .copyWith(color: AuraPalette.of(context).mutedText)),
      );
}

class _KeyCard extends StatelessWidget {
  const _KeyCard({required this.apiKey, required this.may, this.onRevoke});

  final ApiKeyModel apiKey;
  final String may;
  final VoidCallback? onRevoke;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);
    final TextStyle quiet =
        AuraType.note.copyWith(height: 1.5, color: palette.secondText);

    return AuraPaneWidget(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          KeyOfASystemWidget(
              begins: 'sk_seller_${apiKey.prefix}', isUsable: apiKey.usable),
          const SizedBox(height: 4),
          Row(children: <Widget>[
            Expanded(
              child: AuraNameText(apiKey.name,
                  maxLines: 2,
                  style: AuraType.title.copyWith(
                      color: apiKey.usable ? palette.text : palette.mutedText)),
            ),
            if (onRevoke == null)
              Text(getTranslated('revoked', context)!,
                  style: AuraType.label.copyWith(color: palette.error))
            else
              AuraMoreWidget(actions: <AuraAction>[
                AuraAction(
                    icon: Icons.block_rounded,
                    name: getTranslated('revoke', context)!,
                    onTap: onRevoke!,
                    isDanger: true),
              ]),
          ]),
          Text(may, style: quiet),
          const SizedBox(height: 6),
          // A key nothing has ever used can usually go: that is worth more than a date.
          Text(
              apiKey.neverUsed
                  ? getTranslated('never_used', context)!
                  : '${getTranslated('last_used', context)}: '
                      '${DayNames.ago(context, apiKey.lastUsedAt)}',
              style: AuraType.small.copyWith(
                  color:
                      apiKey.neverUsed ? palette.warning : palette.mutedText)),
        ],
      ),
    );
  }
}

class _SystemCard extends StatefulWidget {
  const _SystemCard({required this.system, required this.security});

  final WebhookModel system;
  final SecurityController security;

  @override
  State<_SystemCard> createState() => _SystemCardState();
}

class _SystemCardState extends State<_SystemCard> {
  bool _isTrying = false;

  WebhookModel get _system => widget.system;

  Future<void> _try() async {
    setState(() => _isTrying = true);
    final String? refusal = await widget.security
        .testWebhook(_system.id, _system.events.firstOrNull ?? '');
    if (!mounted) return;
    setState(() => _isTrying = false);
    if (refusal != null) {
      showCustomSnackBarWidget(refusal, context, isError: true);
      return;
    }
    await showDeliveries(context, widget.security, system: _system);
  }

  Future<void> _turn() async {
    final String? refusal = await widget.security
        .setWebhookStatus(_system.id, _system.isActive ? 'paused' : 'active');
    if (refusal != null && mounted) {
      showCustomSnackBarWidget(refusal, context, isError: true);
    }
  }

  /// A line nothing was ever sent on says so, rather than looking as if it held.
  String _health(BuildContext context) {
    if (_system.isDisabled) {
      return getTranslated(
          _system.disabledReason ?? 'webhook_disabled', context)!;
    }
    if (_system.neverCalled) {
      return getTranslated('nothing_has_been_sent_to_this_yet', context)!;
    }
    return _system.consecutiveFailures > 0
        ? '${getTranslated('failing_since', context)}: '
            '${DayNames.dayAndHour(context, _system.lastFailureAt)}'
        : '${getTranslated('last_delivered', context)}: '
            '${DayNames.ago(context, _system.lastSuccessAt)}';
  }

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);
    final LineToASystem line = LineToASystem.of(_system);

    return AuraPaneWidget(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          LineToASystemWidget(line: line),
          const SizedBox(height: 10),
          Row(children: <Widget>[
            Expanded(
              child: AuraNameText(_system.name,
                  maxLines: 2,
                  style: AuraType.title.copyWith(color: palette.text)),
            ),
            AuraMoreWidget(actions: _actions(context)),
          ]),
          Text(_health(context),
              style: AuraType.label.copyWith(
                  height: 1.45,
                  color: switch (line) {
                    LineToASystem.arrives => palette.success,
                    LineToASystem.breaks => palette.error,
                    _ => palette.secondText,
                  })),
          const SizedBox(height: 4),
          Text(
              '${getTranslated('tell_it_when', context)}: '
              '${listed(context, _system.events.map((String event) => getTranslated(event, context)))}',
              style: AuraType.note
                  .copyWith(height: 1.5, color: palette.secondText)),
          Text(_system.url,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textDirection: TextDirection.ltr,
              textAlign: Directionality.of(context) == TextDirection.rtl
                  ? TextAlign.right
                  : TextAlign.left,
              style: AuraType.note
                  .copyWith(height: 1.5, color: palette.mutedText)),
          const SizedBox(height: 12),
          Row(spacing: 10, children: <Widget>[
            Expanded(
              child: OutlinedButton(
                onPressed: _isTrying ? null : _try,
                child: _isTrying
                    ? const AuraBusyMarkWidget()
                    : Text(getTranslated('send_test', context)!),
              ),
            ),
            Expanded(
              child: TextButton(
                onPressed: () =>
                    showDeliveries(context, widget.security, system: _system),
                child: Text(getTranslated('deliveries', context)!),
              ),
            ),
          ]),
        ],
      ),
    );
  }

  List<AuraAction> _actions(BuildContext context) => <AuraAction>[
        AuraAction(
            icon: Icons.edit_outlined,
            name: getTranslated('edit', context)!,
            onTap: () =>
                showWebhookSheet(context, widget.security, webhook: _system)),
        AuraAction(
            icon: _system.isActive
                ? Icons.pause_rounded
                : Icons.play_arrow_rounded,
            name:
                getTranslated(_system.isActive ? 'pause' : 'resume', context)!,
            onTap: _turn),
        AuraAction(
            icon: Icons.delete_outline_rounded,
            name: getTranslated('delete', context)!,
            onTap: () => deleteSystem(context, widget.security, _system),
            isDanger: true),
      ];
}
