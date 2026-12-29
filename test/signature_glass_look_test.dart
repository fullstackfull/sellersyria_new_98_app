import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/theme/aura_light.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// Words of the look are read by somebody at a counter all day, so each colour that carries them is measured on each ground it stands on
/// (WCAG 2.2 AA: 4.5 for words).
void main() {
  const Map<String, AuraPalette> looks = <String, AuraPalette>{
    'light': AuraPalette.light,
    'dark': AuraPalette.dark,
  };

  double ratio(Color one, Color other) {
    final double a = one.computeLuminance();
    final double b = other.computeLuminance();

    return (a > b ? a + .05 : b + .05) / (a > b ? b + .05 : a + .05);
  }

  for (final MapEntry<String, AuraPalette> look in looks.entries) {
    final AuraPalette palette = look.value;
    final Map<String, Color> grounds = <String, Color>{
      'the page': palette.background,
      'a card': palette.surface,
      'a part of a card': palette.surfaceAlt,
      'a sheet': palette.surfaceOver,
    };
    final Map<String, Color> words = <String, Color>{
      'text': palette.text,
      'the words beside a figure': palette.secondText,
      'muted text': palette.mutedText,
      'primary': palette.primary,
      'success': palette.success,
      'warning': palette.warning,
      'error': palette.error,
    };

    group('in the ${look.key} look', () {
      for (final MapEntry<String, Color> word in words.entries) {
        for (final MapEntry<String, Color> ground in grounds.entries) {
          test('${word.key} is readable on ${ground.key}', () {
            expect(ratio(word.value, ground.value), greaterThanOrEqualTo(4.5));
          });
        }
      }

      test('a button is readable', () {
        final AuraLight light = AuraLight.inBrightness(
            look.key == 'dark' ? Brightness.dark : Brightness.light);
        expect(ratio(palette.onPrimary, palette.primary),
            greaterThanOrEqualTo(4.5));
        for (final Color lamplight in light.lamp) {
          expect(ratio(light.onLamp, lamplight), greaterThanOrEqualTo(4.5));
        }
      });

      test('a badge is readable', () {
        expect(
            ratio(palette.onBadge, palette.badge), greaterThanOrEqualTo(4.5));
      });

      test('a mark is seen on a card', () {
        for (final Color mark in <Color>[
          palette.accent,
          palette.successMark,
          palette.errorMark,
          palette.before,
          ...palette.series,
        ]) {
          expect(ratio(mark, palette.surface), greaterThanOrEqualTo(3));
        }
      });
    });
  }

  test('the words on the one lit card of a page are readable', () {
    for (final Color lamplight in AuraLight.sandLamp) {
      expect(
          ratio(AuraLight.onSandLamp, lamplight), greaterThanOrEqualTo(4.5));
    }
  });

  test('the five colours of the house never change', () {
    expect(AuraPalette.forest, const Color(0xFF7B3FE4));
    expect(AuraPalette.ivory, const Color(0xFFF7F5FD));
    expect(AuraPalette.sand, const Color(0xFF26ABF2));
    expect(AuraPalette.sage, const Color(0xFFCFCDE6));
    expect(AuraPalette.rose, const Color(0xFFE07BEA));
    expect(AuraPalette.light.primary, AuraPalette.forest);
    expect(AuraPalette.dark.primary, AuraPalette.ivory);
    expect(AuraLight.day.lamp.last, AuraPalette.forest);
    expect(AuraLight.night.lamp.last, AuraPalette.sand);
  });
}
