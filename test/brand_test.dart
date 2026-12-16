import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pushparaj_portfolio/brand/brand_logo.dart';
import 'package:pushparaj_portfolio/brand/brand_mark.dart';
import 'package:pushparaj_portfolio/brand/brand_svg.dart';

/// Endpoints of the pen strokes, in drawing order, for each geometry.
List<Offset> points(BrandGeometry g) =>
    [for (final op in g.ops) Offset(op.x, op.y)];

BrandMarkPainter painterOf(WidgetTester tester) => tester
    .widget<CustomPaint>(find.descendant(
        of: find.byType(BrandMark), matching: find.byType(CustomPaint)))
    .painter as BrandMarkPainter;

void main() {
  for (final (name, g) in [
    ('pm', BrandGeometry.pm),
    ('pmBold', BrandGeometry.pmBold),
  ]) {
    group('$name geometry', () {
      final p = points(g);
      test('M diagonals sit at 45°, like Flutter beams', () {
        for (final (a, b) in [(p[5], p[6]), (p[6], p[7])]) {
          expect((b.dx - a.dx).abs(), (b.dy - a.dy).abs());
        }
      });
      test('gap above the M is wider than the stroke (no "R" reading)', () {
        final bowlClose = p[4].dy, mStart = p[5].dy;
        expect(mStart - bowlClose, greaterThan(g.strokeWidth));
      });
      test('mark is centred on the grid', () {
        final xs = p.map((o) => o.dx), ys = p.map((o) => o.dy);
        // The bowl bulges right of its endpoints by its radius.
        final bowl = g.ops.whereType<ArcOp>().first;
        final right =
            [...xs, bowl.x + bowl.radius].reduce((a, b) => a > b ? a : b);
        final left = xs.reduce((a, b) => a < b ? a : b);
        expect((left + right) / 2, closeTo(50, 2.5));
        final top = ys.reduce((a, b) => a < b ? a : b);
        final bottom = ys.reduce((a, b) => a > b ? a : b);
        expect((top + bottom) / 2, closeTo(50, 0.01));
      });
    });
  }

  test('SVG path output', () {
    expect(BrandSvg.strokes(BrandGeometry.pm), [
      'M30 86 L30 14 L42 14 A13 13 0 0 1 42 40 L30 40',
      'M30 54 L50 74 L70 54 L70 86',
    ]);
  });

  test('HTML loader draws the current mark', () {
    final html = File('web/index.html').readAsStringSync();
    for (final d in BrandSvg.strokes(BrandGeometry.pm)) {
      expect(html, contains('d="$d"'));
    }
  });

  test('favicon.svg is up to date (re-run the brand export if not)', () {
    // Git on Windows may check the file out with CRLF line endings.
    final onDisk =
        File('web/favicon.svg').readAsStringSync().replaceAll('\r\n', '\n');
    expect(onDisk, BrandSvg.favicon());
  });

  testWidgets('intro draws the mark on once, then holds', (tester) async {
    await tester.pumpWidget(const Center(child: BrandMark(intro: true)));
    expect(painterOf(tester).progress, 0);
    await tester.pump(const Duration(milliseconds: 700));
    expect(painterOf(tester).progress, inExclusiveRange(0, 1));
    await tester.pump(const Duration(milliseconds: 700));
    expect(painterOf(tester).progress, 1);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('reduced motion shows the finished mark immediately',
      (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(const Center(child: BrandMark(intro: true)));
    expect(painterOf(tester).progress, 1);
    expect(tester.hasRunningAnimations, isFalse);
  });
}
