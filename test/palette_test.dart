import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pushparaj_portfolio/theme/tokens.dart';

/// WCAG 2.x contrast ratio between two opaque colours.
double contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  for (final (name, p) in [
    ('dark', PortfolioPalette.dark),
    ('light', PortfolioPalette.light),
  ]) {
    group('$name palette meets WCAG AA', () {
      final grounds = {
        'background': p.background,
        'surface': p.surface,
        'surfaceRaised': p.surfaceRaised,
      };
      for (final MapEntry(key: g, value: ground) in grounds.entries) {
        for (final (role, colour) in [
          ('text', p.text),
          ('muted', p.muted),
          ('accent', p.accent),
        ]) {
          test('$role on $g', () {
            expect(contrast(colour, ground), greaterThanOrEqualTo(4.5));
          });
        }
      }
      // Gradient buttons and chips put onAccent on every gradient stop.
      for (final (stop, colour) in [
        ('accent', p.accent),
        ('accent2', p.accent2)
      ]) {
        test('onAccent on $stop', () {
          expect(contrast(p.onAccent, colour), greaterThanOrEqualTo(4.5));
        });
      }
    });
  }

  test('brand lavender is the dark accent and the light border', () {
    expect(PortfolioPalette.dark.accent, Lavender.brand);
    expect(PortfolioPalette.light.border, Lavender.brand);
  });
}
