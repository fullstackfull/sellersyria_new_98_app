import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_press_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_light.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';
import 'package:syriacosmeticsmanger/theme/aura_motion.dart';

/// The ways a value can be changed, as the keys of a till: its sign in large, and under it what it does.
class KeysOfAChangeWidget extends StatelessWidget {
  const KeysOfAChangeWidget({
    super.key,
    required this.modes,
    required this.chosen,
    required this.onChosen,
    required this.currencyMark,
  });

  final List<String> modes;
  final String chosen;
  final ValueChanged<String> onChosen;

  /// Written on the keys that take an amount of money.
  final String currencyMark;

  static const double _gap = 8;

  /// What stands before the value and after it.
  static (String, String) signsOf(String mode, String currencyMark) =>
      switch (mode) {
        'increase_percent' => ('+', '%'),
        'decrease_percent' => ('−', '%'),
        'increase_amount' => ('+', currencyMark),
        'decrease_amount' => ('−', currencyMark),
        'increase' => ('+', ''),
        'decrease' => ('−', ''),
        _ => ('=', ''),
      };

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) =>
            Column(spacing: _gap, children: <Widget>[
          for (final List<String> row in _rows(box.maxWidth))
            _row(context, row),
        ]),
      );

  /// A price has five ways: one figure for all products over the four that move the price they have. Where there is room, and for the
  /// three ways of a stock, all stand beside each other.
  List<List<String>> _rows(double width) => modes.length < 4 || width > 520
      ? <List<String>>[modes]
      : <List<String>>[
          <String>[modes.first],
          for (int from = 1; from < modes.length; from += 2)
            modes.skip(from).take(2).toList(),
        ];

  /// The keys of a row are as high as the highest of them.
  Widget _row(BuildContext context, List<String> modes) => IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _gap,
          children: <Widget>[
            for (final String mode in modes)
              Expanded(
                child: _Key(
                  signs: signsOf(mode, currencyMark),
                  words: getTranslated('bulk_mode_$mode', context) ?? mode,
                  isChosen: mode == chosen,
                  onTap: () => onChosen(mode),
                ),
              ),
          ],
        ),
      );
}

class _Key extends StatelessWidget {
  const _Key(
      {required this.signs,
      required this.words,
      required this.isChosen,
      required this.onTap});

  final (String, String) signs;
  final String words;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);
    final AuraLight light = AuraLight.of(context);
    final Color ink = isChosen ? light.onLamp : palette.text;

    return Semantics(
      button: true,
      selected: isChosen,
      child: AuraPressWidget(
        onTap: () {
          AuraHaptics.selection();
          onTap();
        },
        child: AnimatedContainer(
          duration: AuraMotion.of(context).duration,
          constraints: const BoxConstraints(minHeight: 72),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            color: isChosen ? null : palette.fill,
            gradient: isChosen ? AuraLight.lampOf(light.lamp) : null,
            borderRadius: BorderRadius.circular(AuraShape.inner),
            border:
                Border.all(color: isChosen ? light.lampEdge : palette.border),
          ),
          child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                ExcludeSemantics(
                  child: Text.rich(
                    TextSpan(
                        text: signs.$1,
                        style: AuraType.figure(26, weight: 400, color: ink),
                        children: <InlineSpan>[
                          if (signs.$2.isNotEmpty)
                            TextSpan(
                                text: ' ${signs.$2}',
                                style: AuraType.figure(14,
                                    weight: 600, color: ink)),
                        ]),
                    textDirection: TextDirection.ltr,
                  ),
                ),
                Text(words,
                    textAlign: TextAlign.center,
                    style: AuraType.small.copyWith(height: 1.35, color: ink)),
              ]),
        ),
      ),
    );
  }
}
