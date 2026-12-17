import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pushparaj_portfolio/ambient/ambient_background.dart';
import 'package:pushparaj_portfolio/ambient/ambient_field.dart';
import 'package:pushparaj_portfolio/theme/portfolio_theme.dart';

/// The ambient layer over a long scrollable page, nothing else animating.
Future<(ScrollController, ValueNotifier<Offset?>)> pumpAmbient(
    WidgetTester tester) async {
  final scroll = ScrollController();
  final pointer = ValueNotifier<Offset?>(null);
  addTearDown(scroll.dispose);
  addTearDown(pointer.dispose);
  await tester.pumpWidget(MaterialApp(
    theme: portfolioTheme(Brightness.dark),
    home: Scaffold(
      body: Stack(children: [
        Positioned.fill(
            child: AmbientBackground(scroll: scroll, pointer: pointer)),
        SingleChildScrollView(
          controller: scroll,
          child: const SizedBox(height: 6000, width: double.infinity),
        ),
      ]),
    ),
  ));
  return (scroll, pointer);
}

AmbientField fieldOf(WidgetTester tester) => (tester
        .widget<CustomPaint>(find.descendant(
            of: find.byType(AmbientBackground),
            matching: find.byType(CustomPaint)))
        .painter! as AmbientPainter)
    .field;

Future<void> idle(WidgetTester tester, Duration d) async {
  for (var t = Duration.zero; t < d; t += const Duration(milliseconds: 100)) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('sleeps at rest, wakes on scroll, sleeps again', (tester) async {
    final (scroll, _) = await pumpAmbient(tester);
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse, reason: 'idle on load');

    scroll.jumpTo(600);
    await tester.pump();
    expect(tester.hasRunningAnimations, isTrue, reason: 'woken by scroll');

    await idle(tester, const Duration(seconds: 4));
    expect(tester.hasRunningAnimations, isFalse, reason: 'settled again');
  });

  testWidgets(
      'cursor glow follows the pointer, then the layer sleeps '
      'while the pointer rests', (tester) async {
    final (_, pointer) = await pumpAmbient(tester);
    pointer.value = const Offset(300, 200);
    await tester.pump();
    expect(tester.hasRunningAnimations, isTrue);

    await idle(tester, const Duration(seconds: 4));
    final field = fieldOf(tester);
    expect(field.glowOpacity, 1);
    expect(field.glow, const Offset(300, 200));
    expect(tester.hasRunningAnimations, isFalse);

    pointer.value = null;
    await idle(tester, const Duration(seconds: 4));
    expect(field.glowOpacity, 0);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('reduced motion never ticks and shows no glow', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final (scroll, pointer) = await pumpAmbient(tester);

    scroll.jumpTo(900);
    pointer.value = const Offset(100, 100);
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
    expect(fieldOf(tester).glowOpacity, 0);
    expect(fieldOf(tester).scroll, 900, reason: 'aurora still tracks scroll');
  });

  test('near particles parallax further than far ones', () {
    final field = AmbientField(capacity: 2)..resize(const Size(1000, 1000), 2);
    field.z[0] = 0.2;
    field.z[1] = 1.0;
    // Park both mid-screen with no drift so only parallax moves them.
    for (var i = 0; i < 2; i++) {
      field.y[i] = 500;
      field.driftX[i] = field.driftY[i] = 0;
    }
    field.scrollTo(100, 5000);
    field.tick(0.016);
    final farMoved = 500 - field.y[0], nearMoved = 500 - field.y[1];
    expect(farMoved, greaterThan(0));
    expect(nearMoved, greaterThan(farMoved * 2));
  });
}
