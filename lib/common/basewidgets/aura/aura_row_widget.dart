import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_card_widget.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// Things that belong together, one under the other on one pane with a hairline between them.
class AuraRowsWidget extends StatelessWidget {
  const AuraRowsWidget({
    super.key,
    required this.children,
    this.title,
    this.margin = const EdgeInsets.only(bottom: 20),
  });

  final List<Widget> children;

  /// Over the pane, already in the words of the reader.
  final String? title;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);

    return Padding(
      padding: margin,
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (title != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 4, bottom: 10),
                child: Semantics(
                  header: true,
                  child: Text(title!,
                      style: AuraType.title.copyWith(color: palette.text)),
                ),
              ),
            AuraCardWidget(
              padding: EdgeInsets.zero,
              child: Column(children: <Widget>[
                for (final (int index, Widget child)
                    in children.indexed) ...<Widget>[
                  if (index > 0)
                    const Divider(height: 1, indent: 16, endIndent: 16),
                  child,
                ],
              ]),
            ),
          ]),
    );
  }
}

/// One line that leads somewhere or holds a switch: its picture, its name, a word about it.
class AuraRowWidget extends StatelessWidget {
  const AuraRowWidget({
    super.key,
    required this.title,
    this.icon,
    this.leading,
    this.note,
    this.trailing,
    this.onTap,
    this.color,
  });

  final String title;
  final IconData? icon;

  /// In the place of [icon], where a thing has a face or a logo of its own.
  final Widget? leading;
  final String? note;

  /// In the place of the arrow of a row that leads somewhere.
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);

    return InkWell(
      onTap: onTap,
      highlightColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 60),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 14, 10),
          child: Row(children: <Widget>[
            if (leading != null) ...<Widget>[
              leading!,
              const SizedBox(width: 14)
            ] else if (icon != null) ...<Widget>[
              Icon(icon, size: 23, color: color ?? palette.primary),
              const SizedBox(width: 14),
            ],
            Expanded(
              child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AuraType.words(
                                15, FontWeight.w700, color ?? palette.text)
                            .copyWith(height: 1.35)),
                    if (note?.isNotEmpty ?? false)
                      Text(note!,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: AuraType.note.copyWith(
                              height: 1.45, color: palette.mutedText)),
                  ]),
            ),
            if (trailing != null || onTap != null) const SizedBox(width: 12),
            trailing ??
                (onTap == null
                    ? const SizedBox()
                    : Icon(Icons.arrow_forward_ios_rounded,
                        size: 15, color: palette.mutedText)),
          ]),
        ),
      ),
    );
  }
}
