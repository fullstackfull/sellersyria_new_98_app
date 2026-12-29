import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_chip_widget.dart';
import 'package:syriacosmeticsmanger/theme/aura_motion.dart';

/// One of several choices in a row that is pushed with the finger: the state of a list, a kind of goods.
/// The chosen one is always brought into sight.
class AuraChoicesWidget<T> extends StatefulWidget {
  const AuraChoicesWidget({
    super.key,
    required this.choices,
    required this.chosen,
    required this.onChosen,
    this.counts = const <Never, int>{},
    this.padding = const EdgeInsets.symmetric(horizontal: 20),
    this.clipBehavior = Clip.hardEdge,
    this.spacing = 7,
    this.drawnAs,
  });

  /// Each choice and the words it is offered with.
  final Map<T, String> choices;
  final T? chosen;
  final ValueChanged<T> onChosen;

  /// How many things wait behind a choice, where that is known.
  final Map<T, int> counts;
  final EdgeInsetsGeometry padding;

  /// [Clip.none] for a row inside the margins of a page, which then runs out to the edges of the screen.
  final Clip clipBehavior;
  final double spacing;

  /// Another look for a choice than the chip: a market as a door with its flag. It hears the touch itself.
  final Widget Function(T choice, String words,
      {required bool isChosen, required VoidCallback onTap})? drawnAs;

  @override
  State<AuraChoicesWidget<T>> createState() => _AuraChoicesWidgetState<T>();
}

class _AuraChoicesWidgetState<T> extends State<AuraChoicesWidget<T>> {
  /// Where each choice stands, so that a light goes out in one while it goes on in the next.
  final Map<T, GlobalKey> _places = <T, GlobalKey>{};

  @override
  void initState() {
    super.initState();
    _bringIntoSight(isAtOnce: true);
  }

  @override
  void didUpdateWidget(AuraChoicesWidget<T> old) {
    super.didUpdateWidget(old);
    if (old.chosen != widget.chosen) {
      _bringIntoSight();
    } else if (old.choices.length != widget.choices.length) {
      _bringIntoSight(isAtOnce: true);
    }
  }

  void _bringIntoSight({bool isAtOnce = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final BuildContext? chip = _places[widget.chosen]?.currentContext;
      if (!mounted || chip == null) return;
      final ScrollableState? row = Scrollable.maybeOf(chip);
      final RenderObject? box = chip.findRenderObject();
      if (row == null || box == null) return;
      // Only this row moves: `Scrollable.ensureVisible` would push the page along with it.
      row.position.ensureVisible(box,
          alignment: .5,
          duration:
              isAtOnce ? Duration.zero : AuraMotion.of(context).duration,
          curve: AuraMotion.travel);
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: widget.padding,
      clipBehavior: widget.clipBehavior,
      child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: widget.spacing,
          children: <Widget>[
            for (final MapEntry<T, String> choice in widget.choices.entries)
              KeyedSubtree(
                key: _places.putIfAbsent(choice.key, GlobalKey.new),
                child: _drawn(choice.key, choice.value),
              ),
          ]),
    );
  }

  Widget _drawn(T choice, String words) {
    final bool isChosen = choice == widget.chosen;
    void choose() => widget.onChosen(choice);

    return widget.drawnAs
            ?.call(choice, words, isChosen: isChosen, onTap: choose) ??
        AuraChipWidget(
          label: words,
          count: widget.counts[choice],
          isChosen: isChosen,
          onTap: choose,
        );
  }
}
