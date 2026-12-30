import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_history_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_paper_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_stamp_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura_logo_widget.dart';
import 'package:syriacosmeticsmanger/features/auth/screens/auth_screen.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// The application as the platform received it: stamped, with the way it goes from here.
class RegisterSuccessfulWidget extends StatelessWidget {
  const RegisterSuccessfulWidget({super.key});

  String _sentence(BuildContext context) => <String>[
        'shop_register_message1',
        'been_sent',
        'successfully',
        'to_admin'
      ].map((String part) => getTranslated(part, context)!).join(' ');

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);

    return Material(
      type: MaterialType.transparency,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: AuraPaperWidget(
              padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 16,
                        runSpacing: 16,
                        children: <Widget>[
                          const AuraLogoWidget.atTheHead(),
                          AuraStampWidget(
                              words: getTranslated('received', context)!,
                              icon: Icons.check_rounded,
                              color: palette.success,
                              lands: true),
                        ]),
                    const SizedBox(height: 22),
                    Text(_sentence(context),
                        style: AuraType.words(
                                20, FontWeight.w800, palette.text)
                            .copyWith(height: 1.45)),
                    const SizedBox(height: 20),
                    AuraHistoryWidget(happenings: <AuraHappening>[
                      AuraHappening(
                          name: getTranslated('application_sent', context)!,
                          icon: Icons.send_outlined,
                          happened: AuraHappened.last),
                      AuraHappening(
                          name: getTranslated('platform_reads_it', context)!,
                          icon: Icons.visibility_outlined,
                          happened: AuraHappened.ahead),
                      AuraHappening(
                          name:
                              getTranslated('shop_register_message2', context)!,
                          icon: Icons.mail_outline_rounded,
                          happened: AuraHappened.ahead),
                    ]),
                    const SizedBox(height: 14),
                    FilledButton(
                      onPressed: () => Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute<void>(
                              builder: (_) => const AuthScreen()),
                          (Route<dynamic> route) => false),
                      child: Text(getTranslated('ok', context)!),
                    ),
                  ]),
            ),
          ),
        ),
      ),
    );
  }
}
