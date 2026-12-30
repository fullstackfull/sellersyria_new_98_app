import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_icon_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_pane_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// Something the reader has to know before going on, in the colour of how pressing it is.
class AuraNoticeWidget extends StatelessWidget {
  const AuraNoticeWidget({
    super.key,
    required this.icon,
    required this.child,
    this.title,
    this.color,
    this.action,
    this.onClose,
    this.margin = const EdgeInsets.only(bottom: 12),
  });

  final IconData icon;
  final String? title;
  final Widget child;
  final Color? color;
  final Widget? action;

  /// Puts the notice away; its mark stands in the corner.
  final VoidCallback? onClose;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);
    final Color tone = color ?? palette.warning;

    return AuraPaneWidget(
      margin: margin,
      padding: const EdgeInsets.fromLTRB(14, 13, 16, 14),
      corner: 20,
      colour: Color.alphaBlend(tone.withValues(alpha: .1), palette.surface),
      edge: tone.withValues(alpha: .3),
      child:
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Icon(icon, size: 20, color: tone),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (title != null)
                  Text(title!,
                      style: AuraType.words(15, FontWeight.w800, tone)),
                DefaultTextStyle.merge(
                  style: AuraType.words(14, FontWeight.w500, palette.text)
                      .copyWith(height: 1.55),
                  child: child,
                ),
                if (action != null) ...<Widget>[
                  const SizedBox(height: 10),
                  action!,
                ],
              ]),
        ),
        if (onClose != null)
          Transform.translate(
            offset: Directionality.of(context) == TextDirection.rtl
                ? const Offset(-8, -8)
                : const Offset(8, -8),
            child: AuraIconButtonWidget(
              icon: Icons.close_rounded,
              label: getTranslated('close', context)!,
              onTap: onClose,
            ),
          ),
      ]),
    );
  }
}
