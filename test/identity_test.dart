import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura_logo_widget.dart';
import 'package:syriacosmeticsmanger/theme/aura_identity.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// Who the shop is stands in `brand/brand.json` and nowhere else; `lib/theme/aura_identity.dart` is what
/// `scripts/brand/apply.php` made of it for the app.
void main() {
  final Map<String, dynamic> brand =
      json.decode(File('brand/brand.json').readAsStringSync())
          as Map<String, dynamic>;
  final String pubspec = File('pubspec.yaml').readAsStringSync();

  dynamic of(String path) => path
      .split('.')
      .fold<dynamic>(brand, (dynamic part, String name) => part?[name]);
  Color colour(String path) =>
      Color(int.parse('FF${(of(path) as String).substring(1)}', radix: 16));

  const Map<String, BrandDrawing> drawings = <String, BrandDrawing>{
    'on_light': AuraIdentity.logoOnLight,
    'on_dark': AuraIdentity.logoOnDark,
    'sign_on_light': AuraIdentity.signOnLight,
    'sign_on_dark': AuraIdentity.signOnDark,
  };

  test('the app calls the shop what its card calls it', () {
    expect(AuraIdentity.nameIn('ar'), of('name.ar'));
    expect(AuraIdentity.nameIn('en'), of('name.en'));
    expect(AuraIdentity.nameIn(null), of('name.en'));
  });

  test('it is written in the letters of the card', () {
    expect(AuraType.arabic, of('fonts.ar.name'));
    expect(AuraType.latin, of('fonts.en.name'));
    expect(AuraIdentity.arabicLettersId, of('fonts.ar.id'));
    expect(AuraIdentity.latinLettersId, of('fonts.en.id'));
  });

  test('its name in words is written in the ink of the card', () {
    expect(AuraIdentity.inkOnLight, colour('roles.light.text'));
    expect(AuraIdentity.inkOnDark, colour('roles.dark.text'));
  });

  test(
      'every drawing of the logo has the shape and the least width of the card',
      () {
    drawings.forEach((String which, BrandDrawing drawing) {
      final Map<String, dynamic> size =
          of('logos.$which') as Map<String, dynamic>;
      final int? least =
          of('least.${which.startsWith('sign') ? 'sign' : 'logo'}') as int?;

      expect(drawing.shape,
          closeTo((size['width'] as num) / (size['height'] as num), .001),
          reason: which);
      if (least != null) expect(drawing.least, least, reason: which);
    });
  });

  test('every file it names is there and goes into the app', () {
    for (final BrandDrawing drawing in drawings.values) {
      expect(File(drawing.file).existsSync(), isTrue, reason: drawing.file);
      final String folder =
          drawing.file.substring(0, drawing.file.lastIndexOf('/'));
      expect(pubspec, contains('\n    - $folder/\n'));
    }
  });

  test('its families are there in every weight, with their licence', () {
    for (final String letters in const <String>[
      AuraType.arabic,
      AuraType.latin,
      AuraType.figures
    ]) {
      final RegExpMatch? block = RegExp(
              '    - family: $letters\n      fonts:\n((?:        - asset: .*\n(?:          weight: .*\n)?)+)')
          .firstMatch(pubspec);
      expect(block, isNotNull, reason: letters);
      final List<String> files = RegExp(r'asset: (\S+)')
          .allMatches(block![1]!)
          .map((RegExpMatch file) => file[1]!)
          .toList();
      final String licence = '${File(files.first).parent.path}/OFL.txt';

      expect(
          <String>[...files, licence]
              .where((String file) => !File(file).existsSync()),
          isEmpty);
      expect(pubspec, contains('\n    - $licence\n'));
      for (final int weight in <int>[
        if (letters != AuraType.figures) ...<int>[400, 700]
      ]) {
        expect(block[1], contains('weight: $weight\n'), reason: letters);
      }
    }
  });

  group('no drawing of the brand stands smaller than its guide allows', () {
    for (final bool onDark in const <bool>[false, true]) {
      final BrandDrawing logo =
          onDark ? AuraIdentity.logoOnDark : AuraIdentity.logoOnLight;
      final BrandDrawing sign =
          onDark ? AuraIdentity.signOnDark : AuraIdentity.signOnLight;

      test('in a room of any size, on ${onDark ? 'dark' : 'pale'}', () {
        for (double height = 8; height <= 240; height += 4) {
          for (double width = 8; width <= 400; width += 4) {
            final StandingMark mark = AuraLogoWidget.fitted(
                height: height, width: width, onDark: onDark);
            final String reason = '$width by $height: $mark';

            expect(mark.size.width, lessThanOrEqualTo(width + .01),
                reason: reason);
            expect(mark.size.height, lessThanOrEqualTo(height + .01),
                reason: reason);
            final bool mayLogo =
                math.min(width, height * logo.shape) >= logo.least;
            expect(mark.drawing, mayLogo ? logo : anyOf(isNull, sign),
                reason: reason);
            if (mark.drawing case final BrandDrawing drawing?) {
              expect(mark.size.width, greaterThanOrEqualTo(drawing.least),
                  reason: reason);
              expect(mark.size.aspectRatio, closeTo(drawing.shape, .001),
                  reason: reason);
            }
          }
        }
      });
    }
  });

  testWidgets('whoever hears a page hears the name of the shop',
      (WidgetTester tester) async {
    for (final String language in const <String>['ar', 'en']) {
      AuraType.readIn(language);
      await tester.pumpWidget(MaterialApp(
          home: Center(
              child: AuraLogoWidget.atTheHead(key: ValueKey(language)))));

      expect(tester.getSemantics(find.byType(AuraLogoWidget)).label,
          AuraIdentity.nameIn(language));
    }
    AuraType.readIn('ar');
  });
}
