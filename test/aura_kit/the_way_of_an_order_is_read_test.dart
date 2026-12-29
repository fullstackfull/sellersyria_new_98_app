import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_history_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_journey_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_road_widget.dart';

import '../support/a_part_of_the_kit.dart';

void main() {
  Widget journey(int at, {AuraStep? left}) => AuraJourneyWidget(
        at: at,
        left: left,
        steps: const <AuraStep>[
          AuraStep(icon: Icons.check_rounded, name: 'New'),
          AuraStep(icon: Icons.check_rounded, name: 'Taken'),
          AuraStep(icon: Icons.check_rounded, name: 'Home'),
        ],
      );
  Widget road(List<String> names, {ValueChanged<String>? onTap}) =>
      AuraRoadWidget(stops: <AuraStop>[
        for (final (int index, String name) in names.indexed)
          AuraStop(
              name: name, count: '${index + 3}', onTap: () => onTap?.call(name))
      ]);
  double topOf(WidgetTester tester, String words) =>
      tester.getTopLeft(find.text(words)).dy;

  group('the names under the road of the orders', () {
    testWidgets('stand beside each other where every word has its room',
        (WidgetTester tester) async {
      await showPart(tester, road(<String>['New', 'Taken', 'Home']),
          isStill: true);

      expect(topOf(tester, 'Taken'), topOf(tester, 'New'));
    });

    testWidgets('stand lower in turn instead of breaking in the middle',
        (WidgetTester tester) async {
      const List<String> names = <String>[
        'Pending',
        'Accepted',
        'Packing',
        'Shipped',
        'Arrived'
      ];
      await showPart(tester, road(names), isStill: true);

      expect(topOf(tester, 'Accepted'), greaterThan(topOf(tester, 'Pending')));
      expect(topOf(tester, 'Packing'), topOf(tester, 'Pending'));
      for (final String name in names) {
        final Rect words = tester.getRect(find.text(name));
        expect(words.left, greaterThanOrEqualTo(0), reason: name);
        expect(words.right, lessThanOrEqualTo(390), reason: name);
        expect(words.height, lessThan(26), reason: '$name is on one line');
      }
    });

    testWidgets('stand under each other in very large letters, and still open',
        (WidgetTester tester) async {
      final List<String> opened = <String>[];
      await showPart(
          tester,
          road(<String>['Pending', 'Out for delivery', 'Arrived'],
              onTap: opened.add),
          isStill: true,
          textScale: 2);

      expect(topOf(tester, 'Out for delivery'),
          greaterThan(topOf(tester, 'Pending') + 30));
      await tester.tap(find.text('Out for delivery'));
      await tester.pump();
      expect(opened, <String>['Out for delivery']);
    });
  });

  group('the way of one order', () {
    testWidgets('says where it stands and how far that is',
        (WidgetTester tester) async {
      final SemanticsHandle hearing = tester.ensureSemantics();
      await showPart(tester, journey(1), isStill: true);

      expect(tester.getSemantics(find.byType(AuraJourneyWidget)),
          isSemantics(label: 'Taken', value: '2 / 3'));
      hearing.dispose();
    });

    testWidgets('ends where the order left it', (WidgetTester tester) async {
      final SemanticsHandle hearing = tester.ensureSemantics();
      await showPart(
          tester,
          journey(0,
              left: const AuraStep(
                  icon: Icons.close_rounded, name: 'Cancelled')),
          isStill: true);

      expect(find.text('Taken'), findsNothing);
      final SemanticsNode said =
          tester.getSemantics(find.byType(AuraJourneyWidget));
      expect(said.label, contains('New'));
      expect(said.label, contains('Cancelled'));
      expect(said.value, isEmpty);
      hearing.dispose();
    });

    testWidgets('its light travels to the next step, or is there at once',
        (WidgetTester tester) async {
      await showPart(tester, journey(0));
      await showPart(tester, journey(1));
      await tester.pump(const Duration(milliseconds: 16));
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pumpAndSettle();

      await showPart(tester, journey(1), isStill: true);
      await showPart(tester, journey(2), isStill: true);
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('names what the server calls the states of an order',
        (WidgetTester tester) async {
      final SemanticsHandle hearing = tester.ensureSemantics();
      Future<SemanticsNode> stand(String status) async {
        await showPart(
            tester,
            Builder(
                builder: (BuildContext context) =>
                    AuraJourneyWidget.ofOrder(context, status)),
            isStill: true);
        return tester.getSemantics(find.byType(AuraJourneyWidget));
      }

      expect((await stand('pending')).value, '1 / 5');
      expect((await stand('processing')).value, '3 / 5');
      expect((await stand('out_for_delivery')).value, '4 / 5');
      expect((await stand('delivered')).value, '5 / 5');
      expect((await stand('canceled')).label, contains('cancelled'));
      expect((await stand('failed')).label, contains('failed_title'));
      expect((await stand('returned')).label, contains('returned'));
      hearing.dispose();
    });
  });

  testWidgets('what happened is read as one thing each, in its order',
      (WidgetTester tester) async {
    final SemanticsHandle hearing = tester.ensureSemantics();
    await showPart(
      tester,
      const AuraHistoryWidget(happenings: <AuraHappening>[
        AuraHappening(name: 'Arrived', when: 'Today, 10:48'),
        AuraHappening(
            name: 'Taken',
            when: 'Today, 10:52',
            note: 'By Sara',
            happened: AuraHappened.last),
      ]),
    );

    expect(
        find.bySemanticsLabel(
            RegExp('Taken\nToday, 10:52\nBy Sara', multiLine: true)),
        findsOneWidget);
    expect(topOf(tester, 'Taken'), greaterThan(topOf(tester, 'Arrived')));
    hearing.dispose();
  });
}
