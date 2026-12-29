import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_cut.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_pane_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_spoken.dart';
import 'package:syriacosmeticsmanger/theme/aura_light.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';
import 'package:syriacosmeticsmanger/theme/aura_page_transitions.dart';

/// The one solid lit card of a page: what waits for the hand of whoever holds the phone. The whole card
/// is pressed, not only the button in its corner.
class AuraLampCardWidget extends StatelessWidget {
  const AuraLampCardWidget({
    super.key,
    required this.figure,
    required this.words,
    required this.onTap,
    this.note,
    this.icon = Icons.north_east_rounded,
    this.margin = EdgeInsets.zero,
    this.minHeight = 141,
  });

  final String figure;

  /// What the figure counts, so that figure and words are read as one sentence.
  final String words;
  final String? note;
  final IconData icon;
  final VoidCallback onTap;
  final EdgeInsetsGeometry margin;
  final double minHeight;

  static const double _button = 44;

  @override
  Widget build(BuildContext context) {
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;

    return Padding(
      padding: margin,
      child: Semantics(
        button: true,
        label: auraSpoken(<String?>['$figure $words', note]),
        excludeSemantics: true,
        onTap: onTap,
        child: Stack(fit: StackFit.passthrough, children: <Widget>[
          AuraPaneWidget(
            kind: AuraPaneKind.lamp,
            corner: 26,
            cut: const AuraCut(button: _button),
            onTap: onTap,
            padding: const EdgeInsetsDirectional.fromSTEB(18, 8, 18, 14),
            child: ConstrainedBox(
              constraints:
                  BoxConstraints(minHeight: minHeight - 22, minWidth: 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: _button),
                    child: AuraCountWidget(figure,
                        size: 62, weight: 200, color: AuraLight.onSandLamp),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(words,
                          style: AuraType.words(
                                  15.5, FontWeight.w800, AuraLight.onSandLamp)
                              .copyWith(height: 1.3)),
                      if (note != null)
                        Text(note!,
                            style: AuraType.note
                                .copyWith(color: const Color(0xFF3C326A))),
                    ],
                  ),
                ],
              ),
            ),
          ),
          PositionedDirectional(
            top: 0,
            end: 0,
            child: Transform.flip(
              flipX: isRtl,
              child: AuraRoundButtonWidget(
                icon: icon,
                label: words,
                look: AuraRoundLook.dark,
                size: _button,
                onTap: () {
                  AuraOpening.touched(context);
                  onTap();
                },
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
