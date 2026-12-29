import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura_logo_widget.dart';
import 'package:syriacosmeticsmanger/theme/aura_letters.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// The head of a page: its name, before it the way back, or the sign of the shop on a page one does not come back from, and after it
/// what the page itself offers.
class AuraPageBarWidget extends StatelessWidget
    implements PreferredSizeWidget {
  const AuraPageBarWidget({
    super.key,
    required this.name,
    this.onBack,
    this.offers,
    this.isInTheMiddle = true,
  })  : head = null,
        height = 56;

  /// A head that says more than a name, such as who one talks to.
  const AuraPageBarWidget.withHead({
    super.key,
    required Widget this.head,
    this.onBack,
    this.height = 56,
  })  : name = '',
        offers = null,
        isInTheMiddle = false;

  final String name;
  final Widget? head;
  final double height;

  /// Null where nothing lies behind the page.
  final VoidCallback? onBack;
  final Widget? offers;
  final bool isInTheMiddle;

  @override
  Size get preferredSize => Size.fromHeight(height);

  @override
  Widget build(BuildContext context) => AppBar(
        toolbarHeight: height,
        titleSpacing: head == null ? 8 : 0,
        title: head ??
            _PageName(name,
                style: AuraType.words(
                    19, FontWeight.w800, AuraPalette.of(context).text)),
        centerTitle: isInTheMiddle,
        leadingWidth: 68,
        leading: onBack == null
            ? const Padding(
                padding: EdgeInsetsDirectional.only(start: 10),
                child: Center(
                    child: AuraLogoWidget(height: 30, width: 56, isSign: true)),
              )
            : Center(
                child: AuraRoundButtonWidget(
                  icon: Icons.arrow_back_ios,
                  label: MaterialLocalizations.of(context).backButtonTooltip,
                  size: 44,
                  onTap: onBack,
                ),
              ),
        actions: <Widget>[if (offers case final Widget offers) offers],
      );
}

/// One line where it fits, and two smaller ones where it does not: a name between two buttons is not cut, and no word of it is broken.
class _PageName extends StatelessWidget {
  const _PageName(this.name, {required this.style});

  final String name;
  final TextStyle style;

  static const double _onTwoLines = 15.5;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (BuildContext context, BoxConstraints room) {
          final TextPainter line = TextPainter(
            text: TextSpan(text: name, style: style),
            maxLines: 1,
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
          )..layout(maxWidth: room.maxWidth);
          final bool fits = !line.didExceedMaxLines;
          line.dispose();
          final TextStyle small =
              style.copyWith(fontSize: _onTwoLines, height: 1.25);
          final double word =
              AuraLetters.widestWord(context, <String>[name], small);

          return Text(
            name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: fits ? null : TextAlign.center,
            style: fits
                ? style
                : word <= room.maxWidth
                    ? small
                    : small.copyWith(
                        fontSize: _onTwoLines * room.maxWidth / word * .98),
          );
        },
      );
}
