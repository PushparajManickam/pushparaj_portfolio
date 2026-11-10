import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pushparaj_portfolio/app.dart';
import 'package:pushparaj_portfolio/theme/theme_controller.dart';

void main() {
  test('theme follows system initially and persists an explicit choice',
      () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller = ThemeController(prefs);
    expect(controller.mode, ThemeMode.system);
    await controller.toggle(Brightness.light);
    expect(ThemeController(prefs).mode, ThemeMode.dark);
    await controller.toggle(Brightness.dark);
    expect(ThemeController(prefs).mode, ThemeMode.light);
  });

  for (final width in [375.0, 768.0, 1440.0]) {
    testWidgets('layout and navigation at $width px', (tester) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await tester
          .pumpWidget(PortfolioApp(themeController: ThemeController(prefs)));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Pushparaj Manickam'), findsOneWidget);
      await tester.tap(find.text('View selected work'));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('Selected work')).dy, lessThan(180));
      if (width < 1000) {
        await tester.tap(find.byTooltip('Open navigation'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Contact').last);
      } else {
        await tester.tap(find.widgetWithText(TextButton, 'Contact'));
      }
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('Let’s talk mobile engineering.')).dy,
          lessThan(900));
      await tester.tap(find.byTooltip('Switch to dark theme'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Switch to light theme'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}

