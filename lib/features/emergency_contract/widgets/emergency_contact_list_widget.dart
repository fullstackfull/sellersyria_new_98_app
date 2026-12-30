import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_stage_name_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_unread_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/emergency_contract/controllers/emergency_contact_controller.dart';
import 'package:syriacosmeticsmanger/features/emergency_contract/domain/models/emergency_contact_model.dart';
import 'package:syriacosmeticsmanger/features/emergency_contract/widgets/emergency_contact_card_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// The numbers for an emergency in two places: those a delivery man sees stand in the light, those kept
/// to the shop under them. The switch of a number moves it over.
class EmergencyContactListViewWidget extends StatelessWidget {
  const EmergencyContactListViewWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final EmergencyContactController contacts =
        context.watch<EmergencyContactController>();
    final List<ContactList> all = contacts.isSearchActive
        ? contacts.contactSearchList
        : contacts.contactList;
    final List<(int, ContactList)> placed = all.indexed.toList();
    final List<(int, ContactList)> shown =
        placed.where(((int, ContactList) one) => one.$2.status == 1).toList();
    final List<(int, ContactList)> kept =
        placed.where(((int, ContactList) one) => one.$2.status != 1).toList();

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: all.isEmpty
          ? <Widget>[_nothing(context, contacts)]
          : <Widget>[
              if (shown.isNotEmpty) _seen(context, shown),
              if (kept.isNotEmpty) ...<Widget>[
                AuraSectionTitleWidget(
                    title: getTranslated('they_do_not_see_these', context)!,
                    padding: const EdgeInsets.fromLTRB(4, 26, 4, 14)),
                _cards(kept),
              ],
            ],
    );
  }

  Widget _seen(BuildContext context, List<(int, ContactList)> shown) =>
      AuraStageWidget(
        margin: EdgeInsets.zero,
        litBy: shown.length,
        padding: const EdgeInsets.fromLTRB(16, 18, 8, 14),
        child: Builder(
          builder: (BuildContext context) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              AuraStageNameWidget(getTranslated('they_see_these', context)!,
                  buttons: 0),
              const SizedBox(height: 18),
              _cards(shown),
            ],
          ),
        ),
      );

  Widget _cards(List<(int, ContactList)> contacts) =>
      Column(children: <Widget>[
        for (final (int at, (int, ContactList) one) in contacts.indexed) ...<Widget>[
          if (at > 0) const AuraDottedLineWidget(height: 26),
          EmergencyContactCardWidget(
                  key: ValueKey<int?>(one.$2.id),
                  contactList: one.$2,
                  index: one.$1)
              .animateListEntrance(at),
        ],
      ]);

  Widget _nothing(BuildContext context, EmergencyContactController contacts) {
    if (contacts.isLoading) {
      return const AuraBonesWidget(
          height: 116, count: 5, padding: EdgeInsets.zero);
    }
    if (contacts.isUnread) {
      return AuraUnreadWidget(
          why: getTranslated('was_not_read', context),
          again: contacts.getEmergencyContactList);
    }

    return AuraEmptyWidget(
      scene: contacts.isSearchActive ? AuraScene.searchNone : AuraScene.bell,
      title: getTranslated(
          contacts.isSearchActive ? 'no_contact_matches' : 'no_contact_yet',
          context)!,
      note: contacts.isSearchActive
          ? null
          : getTranslated('no_contact_yet_note', context),
    );
  }
}
