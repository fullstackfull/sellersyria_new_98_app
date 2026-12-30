import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_chip_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// A part of a filter: its name and what can be chosen there. A long one shows its first few until the
/// rest are asked for.
class AuraFilterPartWidget extends StatelessWidget {
  const AuraFilterPartWidget({
    super.key,
    required this.title,
    required this.children,
    this.onMore,
    this.isOpen = true,
    this.shownWhenClosed = 6,
  });

  /// Already in the words of the reader.
  final String title;
  final List<Widget> children;
  final VoidCallback? onMore;
  final bool isOpen;
  final int shownWhenClosed;

  @override
  Widget build(BuildContext context) {
    final bool isLong = onMore != null && children.length > shownWhenClosed;

    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 18, bottom: 10),
            child: Semantics(
              header: true,
              child: Text(title,
                  style: AuraType.words(
                      14.5, FontWeight.w700, AuraPalette.of(context).text)),
            ),
          ),
          Wrap(spacing: 8, runSpacing: 8, children: <Widget>[
            ...isLong && !isOpen ? children.take(shownWhenClosed) : children,
            if (isLong)
              AuraChipWidget(
                onTap: onMore!,
                isChosen: null,
                icon: isOpen ? Icons.remove_rounded : Icons.add_rounded,
                label: isOpen
                    ? getTranslated('see_less', context)!
                    : '${getTranslated('see_more', context)!} (${children.length - shownWhenClosed})',
              ),
          ]),
        ]);
  }
}
