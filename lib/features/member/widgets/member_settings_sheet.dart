import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_ask_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/language/screens/change_language_screen.dart';
import 'package:syriacosmeticsmanger/features/member/controllers/member_controller.dart';
import 'package:syriacosmeticsmanger/features/profile/widgets/theme_changer_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// What belongs to the app and not to the page: its light, its language and the way out.
class MemberSettingsSheet extends StatelessWidget {
  const MemberSettingsSheet({super.key});

  @override
  Widget build(BuildContext context) => AuraSheetWidget(
        title: getTranslated('settings', context)!,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const ThemeChangerWidget(),
            const SizedBox(height: 22),
            AuraRowsWidget(margin: EdgeInsets.zero, children: <Widget>[
              AuraRowWidget(
                icon: Icons.language_rounded,
                title: getTranslated('app_language', context)!,
                onTap: () => Navigator.of(context).pushReplacement(
                    MaterialPageRoute<void>(
                        builder: (_) => const ChooseLanguageScreen())),
              ),
              AuraRowWidget(
                icon: Icons.logout_rounded,
                title: getTranslated('logout', context)!,
                color: AuraPalette.of(context).error,
                onTap: () => _askToLeave(context),
              ),
            ]),
          ],
        ),
      );

  void _askToLeave(BuildContext context) {
    final MemberController desk = context.read<MemberController>();
    final AuthController auth = context.read<AuthController>();
    AuraAskWidget.show(
      context,
      title: getTranslated('member_sign_out_ask', context)!,
      note: getTranslated('member_sign_out_note', context)!,
      action: getTranslated('logout', context)!,
      onYes: () async {
        await auth.clearUserEmailAndPassword();
        await desk.signOut();
      },
    );
  }
}
