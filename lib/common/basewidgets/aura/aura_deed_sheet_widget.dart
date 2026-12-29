import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_answer_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_sheet_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// Does something that moves money, stock or an order: says what follows from it, sends it while nothing
/// but its button waits, and tells in the same place what came of it.
class AuraDeedSheetWidget extends StatefulWidget {
  const AuraDeedSheetWidget({
    super.key,
    required this.title,
    required this.child,
    required this.action,
    required this.onDeed,
    required this.done,
    required this.refused,
    this.about,
    this.isReady = true,
    this.mayGo,
    this.filled,
    this.icon,
    this.strip = AuraStrip.ringsLink,
    this.isGrave = false,
    this.onward,
  });

  final String title;

  /// What it is done to, which stays in sight when the answer comes. It is told whether it is done.
  final Widget Function(BuildContext context, bool isDone)? about;

  /// What follows from it, or what is still to be filled in. The answer takes its place.
  final Widget child;

  /// On the button.
  final String action;
  final IconData? icon;

  /// Whether there is anything to send. The sheet shows by itself what is still missing.
  final bool isReady;

  /// Whether what was filled in can be sent; the fields say themselves what they lack.
  final bool Function()? mayGo;

  /// What is filled in, where there is something to be filled in. The fields stay in sight under a refusal then, to be
  /// put right, and the refusal goes once something else is filled in.
  final Object? filled;

  /// Sends it. Answers nothing when it is done, and otherwise why it was not, or an empty word where [refused] says it all.
  final Future<String?> Function() onDeed;

  /// What is true once it is done, and what to say when it was refused.
  final String done;
  final String refused;
  final AuraStrip strip;

  /// It takes something away or cannot be taken back: its button is rose and not lit.
  final bool isGrave;

  /// The ways on once it is done, where there is more to do than to close the sheet.
  final List<Widget> Function(BuildContext context)? onward;

  @override
  State<AuraDeedSheetWidget> createState() => _AuraDeedSheetWidgetState();
}

class _AuraDeedSheetWidgetState extends State<AuraDeedSheetWidget> {
  bool _isSent = false;
  bool _isDone = false;
  String? _why;

  bool get _isForm => widget.filled != null;
  bool get _isRefusedForGood => _why != null && !_isForm;

  @override
  void didUpdateWidget(AuraDeedSheetWidget old) {
    super.didUpdateWidget(old);
    if (old.filled != widget.filled) _why = null;
  }

  Future<void> _send() async {
    FocusScope.of(context).unfocus();
    if (!(widget.mayGo?.call() ?? true)) return setState(() {});

    setState(() {
      _isSent = true;
      _why = null;
    });
    final String? refusal = await widget.onDeed();
    // What was done may have closed the sheet itself.
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? true)) return;
    setState(() {
      _isSent = false;
      _isDone = refusal == null;
      _why = refusal;
    });
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: !_isSent,
        child: AuraSheetWidget(
          title: widget.title,
          above: _why != null && _isForm
              ? AuraNoticeWidget(
                  icon: Icons.error_outline_rounded,
                  color: AuraPalette.of(context).error,
                  title: widget.refused,
                  margin: EdgeInsets.zero,
                  child: _why!.isEmpty ? const SizedBox.shrink() : Text(_why!))
              : null,
          actions: <Widget>[
            if (_isRefusedForGood)
              OutlinedButton(
                  onPressed: () => setState(() => _why = null),
                  child: Text(getTranslated('retry', context)!)),
            if (_isDone && widget.onward != null)
              ...widget.onward!(context)
            else if (_isDone || _isRefusedForGood)
              FilledButton(
                  onPressed: () => Navigator.pop(context, _isDone),
                  child: Text(getTranslated('close', context)!))
            else
              _button(context),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (widget.about != null) widget.about!(context, _isDone),
              AuraGrowWidget(
                child: _isDone
                    ? AuraAnswerWidget.done(
                        title: widget.done, strip: widget.strip)
                    : _isRefusedForGood
                        ? AuraAnswerWidget.refused(
                            title: widget.refused, note: _why)
                        : widget.child,
              ),
            ],
          ),
        ),
      );

  Widget _button(BuildContext context) => widget.isGrave
      ? AuraGraveButtonWidget(
          text: widget.action,
          icon: widget.icon,
          isBusy: _isSent,
          onPressed: widget.isReady ? _send : null)
      : AuraBusyButtonWidget(
          text: widget.action,
          icon: widget.icon,
          isBusy: _isSent,
          onPressed: widget.isReady ? _send : null);
}

/// A button for what takes something away: rose, outlined, and never the lit one of its page.
class AuraGraveButtonWidget extends StatelessWidget {
  const AuraGraveButtonWidget({
    super.key,
    required this.text,
    required this.onPressed,
    this.icon,
    this.isBusy = false,
  });

  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);

    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        foregroundColor: palette.error,
        side: BorderSide(color: palette.errorMark),
      ),
      onPressed: isBusy ? null : onPressed,
      child: isBusy
          ? SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(
                  strokeWidth: 2.2, color: palette.error))
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (icon != null) ...<Widget>[
                  Icon(icon, size: 19),
                  const SizedBox(width: 8),
                ],
                Flexible(
                    child: Text(text,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis)),
              ],
            ),
    );
  }
}
