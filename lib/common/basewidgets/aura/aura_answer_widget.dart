import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_spoken.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// What the server said to something that mattered: a scene, a sentence, and the way on. The hand feels
/// it once, when it appears.
class AuraAnswerWidget extends StatefulWidget {
  /// It is done. Two halves close into one, unless [strip] tells the thing itself: a parcel that is packed, a
  /// door that opens.
  const AuraAnswerWidget.done({
    super.key,
    required this.title,
    this.note,
    this.action,
    this.strip = AuraStrip.ringsLink,
  }) : isDone = true;

  /// It was refused or did not get there, and [note] says why.
  const AuraAnswerWidget.refused({
    super.key,
    required this.title,
    this.note,
    this.action,
  })  : strip = null,
        isDone = false;

  final String title;
  final String? note;
  final Widget? action;
  final AuraStrip? strip;
  final bool isDone;

  @override
  State<AuraAnswerWidget> createState() => _AuraAnswerWidgetState();
}

class _AuraAnswerWidgetState extends State<AuraAnswerWidget> {
  @override
  void initState() {
    super.initState();
    widget.isDone ? AuraHaptics.success() : AuraHaptics.error();
  }

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);
    final AuraStrip? strip = widget.strip;

    return Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
      if (strip == null)
        const AuraSceneWidget(AuraScene.ringsApart, size: 140)
      else
        AuraSceneLight(
            size: 160, child: AuraStripWidget(strip, height: 104)),
      const SizedBox(height: 8),
      Semantics(
        liveRegion: true,
        container: true,
        label: auraSpoken(<String?>[widget.title, widget.note]),
        excludeSemantics: true,
        child: Column(children: <Widget>[
          Text(widget.title,
              textAlign: TextAlign.center,
              style: AuraType.words(20, FontWeight.w800,
                      widget.isDone ? palette.text : palette.error)
                  .copyWith(height: 1.3)),
          if (widget.note?.isNotEmpty ?? false)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(widget.note!,
                  textAlign: TextAlign.center,
                  style:
                      AuraType.words(14, FontWeight.w500, palette.secondText)
                          .copyWith(height: 1.55)),
            ),
        ]),
      ),
      if (widget.action != null)
        Padding(padding: const EdgeInsets.only(top: 18), child: widget.action),
    ]);
  }
}
