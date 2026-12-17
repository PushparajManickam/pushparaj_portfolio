import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pushparaj_portfolio/app.dart';
import 'package:pushparaj_portfolio/content/portfolio_content.dart';
import 'package:pushparaj_portfolio/theme/theme_controller.dart';
import 'package:pushparaj_portfolio/motion/magnetic.dart';
import 'package:pushparaj_portfolio/motion/paint_transform.dart';
import 'package:pushparaj_portfolio/sections/about_section.dart';
import 'package:pushparaj_portfolio/sections/case_study_dialog.dart';
import 'package:pushparaj_portfolio/sections/contact_section.dart';
import 'package:pushparaj_portfolio/theme/portfolio_theme.dart';
import 'package:pushparaj_portfolio/widgets/focus_ring.dart';
import 'package:pushparaj_portfolio/widgets/hover_card.dart';
import 'package:pushparaj_portfolio/widgets/project_artwork.dart';
import 'package:pushparaj_portfolio/widgets/tags.dart';

/// Pumps the app at [width]. Reduced motion (the default here) stops the
/// endless hero animations so `pumpAndSettle` can settle.
Future<void> pumpPortfolio(
  WidgetTester tester,
  double width, {
  bool reduceMotion = true,
  double height = 900,
}) async {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  if (reduceMotion) {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }
  FocusVisible.reset();
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  await tester
      .pumpWidget(PortfolioApp(themeController: ThemeController(prefs)));
  if (reduceMotion) await tester.pumpAndSettle();
}

/// Scrolls [finder] to the middle of the viewport, clear of the floating nav.
Future<void> centre(WidgetTester tester, Finder finder) async {
  await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
  await tester.pumpAndSettle();
}

const workTitle = 'Payments at scale, and tools for developers.';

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
      await pumpPortfolio(tester, width);
      expect(tester.takeException(), isNull);
      // The name's 3D extrusion repeats it as decoration behind the real,
      // gradient-filled one, which must appear exactly once.
      expect(find.widgetWithText(GradientText, PortfolioContent.lastName),
          findsOneWidget);

      await centre(tester, find.text('View my work'));
      await tester.tap(find.text('View my work'));
      await tester.pumpAndSettle();
      final workTop = tester.getTopLeft(find.text(workTitle)).dy;
      expect(workTop, inInclusiveRange(0, 260));

      if (width < 1180) {
        await tester.tap(find.byTooltip('Open navigation'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Contact').last);
      } else {
        await tester.tap(find.widgetWithText(TextButton, 'Contact'));
      }
      await tester.pumpAndSettle();
      final contactTop =
          tester.getTopLeft(find.text(PortfolioContent.contactTitle)).dy;
      expect(contactTop, inInclusiveRange(0, 900));

      final toDark = find.byTooltip('Switch to dark theme');
      final toLight = find.byTooltip('Switch to light theme');
      final startedLight = toDark.evaluate().isNotEmpty;
      await tester.tap(startedLight ? toDark : toLight);
      await tester.pumpAndSettle();
      expect(startedLight ? toLight : toDark, findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('every resume role and project is rendered', (tester) async {
    await pumpPortfolio(tester, 1440);
    for (final role in PortfolioContent.roles) {
      expect(find.text(role.company), findsOneWidget);
    }
    for (final project in PortfolioContent.projects) {
      expect(find.text(project.title), findsOneWidget);
    }
    for (final award in PortfolioContent.awards) {
      expect(find.text(award.title), findsOneWidget);
    }
  });

  testWidgets('project filter shows only the chosen category', (tester) async {
    await pumpPortfolio(tester, 1440);
    await centre(tester, find.text('Commerce'));
    await tester.tap(find.text('Commerce'));
    await tester.pumpAndSettle();
    expect(find.text('Automobile Commerce'), findsOneWidget);
    expect(find.text('Simpli Invest'), findsNothing);

    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    expect(find.text('Simpli Invest'), findsOneWidget);
  });

  testWidgets('case study opens, shows the write-up and closes',
      (tester) async {
    await pumpPortfolio(tester, 1440);
    final withStudy =
        PortfolioContent.projects.where((p) => p.caseStudy != null).toList();
    expect(withStudy, isNotEmpty);
    expect(find.text('Read case study'), findsNWidgets(withStudy.length));

    final project = withStudy.first;
    await centre(tester, find.text('Read case study').first);
    await tester.tap(find.text('Read case study').first);
    await tester.pumpAndSettle();
    expect(find.text(project.caseStudy!.challenge), findsOneWidget);
    expect(find.text('WHAT I DID'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('Close case study').last);
    await tester.pumpAndSettle();
    expect(find.text(project.caseStudy!.challenge), findsNothing);

    // Escape also closes it.
    await tester.tap(find.text('Read case study').first);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text(project.caseStudy!.challenge), findsNothing);
  });

  testWidgets('case study grows out of its card and shrinks back',
      (tester) async {
    await pumpPortfolio(tester, 1440, reduceMotion: false);
    final button = find.text('Read case study').first;
    await centre(tester, button);
    await tester.pump(const Duration(seconds: 2));
    final card = tester.getRect(
        find.ancestor(of: button, matching: find.byType(HoverCard)).first);

    await tester.tap(button);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    // Mid-flight: a surface carrying the card's art, larger than the card
    // and smaller than the panel.
    final flying = find.descendant(
        of: find.byType(OverflowBox), matching: find.byType(ProjectArtwork));
    expect(flying, findsOneWidget);
    final mid = tester.getRect(flying);
    expect(mid.width, greaterThan(card.width + 1));
    expect(mid.width, lessThan(760));
    expect(mid.height, lessThanOrEqualTo(220), reason: 'art stays a header');

    await tester.pump(const Duration(milliseconds: 600));
    expect(tester.hasRunningAnimations, isFalse);
    // At rest the panel's own art sits at its top, full width.
    final panel = caseStudyPanelRect(
        tester.view.physicalSize / tester.view.devicePixelRatio);
    final art = find.descendant(
        of: find.byType(SingleChildScrollView).last,
        matching: find.byType(ProjectArtwork));
    expect(tester.getRect(art).topLeft, panel.topLeft);
    expect(tester.getRect(art).width, panel.width);

    // Reading progress follows the panel's scroll.
    FractionallySizedBox bar() =>
        tester.widget(find.byKey(const ValueKey('reading-progress')));
    expect(bar().widthFactor, 0);
    await tester.drag(
        find.byType(SingleChildScrollView).last, const Offset(0, -300));
    await tester.pump();
    expect(bar().widthFactor, greaterThan(0));

    await tester.tap(find.byTooltip('Close case study').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(flying, findsOneWidget, reason: 'shrinks back into the card');
    await tester.pump(const Duration(milliseconds: 600));
    expect(flying, findsNothing);
    expect(tester.hasRunningAnimations, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('project art renders every kind, flat and tilted',
      (tester) async {
    for (final tilt in [Offset.zero, const Offset(0.8, -0.6)]) {
      await tester.pumpWidget(MaterialApp(
        theme: portfolioTheme(Brightness.dark),
        home: Scaffold(
          body: HoverTilt(
            tilt: tilt,
            hovered: tilt != Offset.zero,
            child: ListView(children: [
              for (final art in ProjectArt.values)
                ProjectArtwork(art: art, height: art.index.isEven ? 150 : 220),
            ]),
          ),
        ),
      ));
      expect(find.byType(ProjectArtwork), findsWidgets);
      expect(tester.takeException(), isNull);
    }
  });

  test('magnetic pull follows the pointer and is capped', () {
    const size = Size(160, 48);
    expect(Magnetic.pull(const Offset(80, 24), size), Offset.zero);
    expect(Magnetic.pull(const Offset(100, 24), size), const Offset(4.4, 0));
    expect(Magnetic.pull(const Offset(160, 0), size, reach: 8),
        const Offset(8, -5.28));
    expect(Magnetic.pull(const Offset(-400, 900), size, reach: 8),
        const Offset(-8, 8));
  });

  Offset paintOffset(WidgetTester tester, Finder inside) {
    final t = tester.widget<PaintTransform>(find
        .descendant(of: inside, matching: find.byType(PaintTransform))
        .first);
    return Offset(t.transform.storage[12], t.transform.storage[13]);
  }

  testWidgets('contact: details, crystal and magnetic buttons', (tester) async {
    await pumpPortfolio(tester, 1440, reduceMotion: false);
    final email = find.text('Email me');
    await centre(tester, email);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('07 — CONTACT'), findsOneWidget);
    expect(find.text(PortfolioContent.location), findsWidgets);
    expect(find.byType(ContactCrystal), findsOneWidget);

    final magnet =
        find.ancestor(of: email, matching: find.byType(Magnetic)).first;
    final box = tester.getRect(magnet);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(box.centerRight - const Offset(4, 0));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    final pulled = paintOffset(tester, magnet);
    expect(pulled.dx, greaterThan(4), reason: 'drawn toward the pointer');
    // The tap target does not move.
    expect(tester.getRect(magnet), box);
    final lean = tester.widget<ContactCrystal>(find.byType(ContactCrystal));
    expect(lean.lean, isNot(Offset.zero), reason: 'crystal leans');

    await mouse.moveTo(const Offset(5, 5));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    // The page's ambient layer, which also follows the pointer, settles on
    // its own clock.
    for (var i = 0; i < 40 && tester.hasRunningAnimations; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(paintOffset(tester, magnet), Offset.zero);
    expect(tester.widget<ContactCrystal>(find.byType(ContactCrystal)).lean,
        Offset.zero);
    expect(tester.hasRunningAnimations, isFalse, reason: 'rests');
    expect(tester.takeException(), isNull);
  });

  testWidgets('contact on mobile and under reduced motion', (tester) async {
    await pumpPortfolio(tester, 375);
    await centre(tester, find.text('Email me'));
    expect(find.byType(ContactCrystal), findsNothing);
    expect(find.text('Copy email'), findsOneWidget);
    // Reduced motion: magnets are inert wrappers.
    final magnet = find
        .ancestor(of: find.text('Email me'), matching: find.byType(Magnetic))
        .first;
    expect(find.descendant(of: magnet, matching: find.byType(PaintTransform)),
        findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('rotating statement never shows two domains at once',
      (tester) async {
    await pumpPortfolio(tester, 1440, reduceMotion: false);
    double visible(String domain) {
      final f = find.text(domain);
      if (f.evaluate().isEmpty) return 0;
      var o = 1.0;
      for (final fade in tester.widgetList<FadeTransition>(
          find.ancestor(of: f.first, matching: find.byType(FadeTransition)))) {
        o *= fade.opacity.value;
      }
      return o;
    }

    // Sample through two full swaps.
    for (var ms = 0; ms < 6600; ms += 50) {
      await tester.pump(const Duration(milliseconds: 50));
      final shown =
          PortfolioContent.heroDomains.where((d) => visible(d) > 0.02).toList();
      expect(shown.length, lessThanOrEqualTo(1), reason: 'at $ms ms: $shown');
    }
    await tester.pumpWidget(const SizedBox());
  });

  for (final width in [375.0, 1440.0]) {
    testWidgets('accessibility guidelines at $width px', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpPortfolio(tester, width);
      // Every section, laid out and on screen in turn. Text contrast is not
      // checked here: with the real fonts, antialiased edge pixels outnumber
      // the solid ones at 14 px and the pixel-sampling check reports ~2:1 for
      // text that is 7.5:1. test/palette_test.dart enforces WCAG AA exactly,
      // on the colour tokens.
      final scroller = find.byType(SingleChildScrollView).first;
      for (var i = 0; i < 40; i++) {
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        if (width < 600) {
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        }
        final before = tester
            .state<ScrollableState>(find.descendant(
                of: scroller, matching: find.byType(Scrollable)))
            .position
            .pixels;
        await tester.drag(scroller, const Offset(0, -700));
        await tester.pumpAndSettle();
        final after = tester
            .state<ScrollableState>(find.descendant(
                of: scroller, matching: find.byType(Scrollable)))
            .position
            .pixels;
        if (after == before) break;
      }
      semantics.dispose();
    });
  }

  testWidgets('keyboard reaches every control and shows where it is',
      (tester) async {
    await pumpPortfolio(tester, 1440);
    String? focusedText() {
      final ctx = FocusManager.instance.primaryFocus?.context;
      if (ctx == null) return null;
      String? found;
      void visit(Element e) {
        if (found != null) return;
        final w = e.widget;
        if (w is Text && w.data != null) {
          found = w.data;
          return;
        }
        if (w is Semantics && w.properties.label != null) {
          found = w.properties.label;
          return;
        }
        e.visitChildElements(visit);
      }

      (ctx as Element).visitChildElements(visit);
      return found;
    }

    bool ringShown() {
      final ctx = FocusManager.instance.primaryFocus!.context!;
      final ring = ctx.findAncestorStateOfType<State<FocusRing>>();
      if (ring != null) {
        final paint = find
            .descendant(
                of: find.byWidget(ring.widget),
                matching: find.byType(CustomPaint))
            .evaluate()
            .first
            .widget as CustomPaint;
        return paint.foregroundPainter != null;
      }
      // Themed buttons: a 2 px accent outline.
      Widget? button;
      ctx.visitAncestorElements((e) {
        if (e.widget is ButtonStyleButton || e.widget is IconButton) {
          button = e.widget;
          return false;
        }
        return true;
      });
      if (button == null) return false;
      final material = find
          .descendant(
              of: find.byWidget(button!), matching: find.byType(Material))
          .evaluate()
          .first
          .widget as Material;
      final shape = material.shape;
      return shape is OutlinedBorder && shape.side.width == 2;
    }

    final seen = <String>{};
    final unringed = <String>[];
    for (var i = 0; i < 120; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final label = focusedText();
      if (label == null) continue;
      if (!seen.add(label)) {
        if (label == 'View my work' && seen.length > 20) break; // wrapped
        continue;
      }
      // The skip link is invisible until focused: appearing is its ring.
      if (label != 'Skip to content' && !ringShown()) unringed.add(label);
    }
    for (final must in [
      'About',
      'View my work',
      'Fintech',
      'Read case study',
      'Email me',
      'Résumé (PDF)',
      'LinkedIn',
      'Back to top',
    ]) {
      expect(seen, contains(must));
    }
    expect(seen.containsAll(PortfolioContent.skillGroups.keys), isTrue,
        reason: 'every skill group is reachable');
    expect(unringed, isEmpty, reason: 'focus visible on every control');

    // A pointer press hides the ring again (focus-visible).
    await tester.tapAt(const Offset(5, 450));
    await tester.pump();
    expect(FocusVisible.active, isFalse);
  });

  testWidgets('copy email puts the address on the clipboard', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null));

    await pumpPortfolio(tester, 1440);
    final copy = find.text(PortfolioContent.email);
    await centre(tester, copy);
    await tester.tap(copy);
    await tester.pump();
    expect(copied, PortfolioContent.email);
    expect(find.text('Email address copied'), findsOneWidget);
  });

  testWidgets('page stops rendering once the reader rests past the hero',
      (tester) async {
    // On the web every animated frame redraws the whole page, so nothing may
    // keep ticking while someone reads: the hero's loops pause off screen and
    // the ambient layer settles after the last scroll.
    await pumpPortfolio(tester, 1440, reduceMotion: false);
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.hasRunningAnimations, isTrue, reason: 'hero animates');

    await tester.drag(
        find.byType(SingleChildScrollView), const Offset(0, -2600));
    for (var i = 0; i < 50; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(tester.hasRunningAnimations, isFalse);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('about facts and every area of expertise are rendered',
      (tester) async {
    await pumpPortfolio(tester, 1440);
    for (final fact in PortfolioContent.aboutFacts) {
      expect(
          find.descendant(
              of: find.byType(AboutSection), matching: find.text(fact.value)),
          findsOneWidget);
    }
    for (final e in PortfolioContent.expertise) {
      expect(find.text(e.title), findsOneWidget);
      expect(find.text(e.proof.label), findsOneWidget);
    }
  });

  testWidgets('expertise solids spin only while their card is hovered',
      (tester) async {
    await pumpPortfolio(tester, 1440, reduceMotion: false);
    final title = find.text(PortfolioContent.expertise.first.title);
    await Scrollable.ensureVisible(tester.element(title), alignment: 0.5);
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(tester.hasRunningAnimations, isFalse, reason: 'at rest');

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: tester.getCenter(title));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.hasRunningAnimations, isTrue, reason: 'spinning');

    await mouse.moveTo(const Offset(20, 450)); // the page margin
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(tester.hasRunningAnimations, isFalse, reason: 'eased to a stop');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('choosing a skill group shows its skills', (tester) async {
    await pumpPortfolio(tester, 1440);
    final groups = PortfolioContent.skillGroups.entries.toList();
    final payments = groups.indexWhere((g) => g.key == 'Payments');
    final label = find.bySemanticsLabel(
        '${groups[payments].key}, ${groups[payments].value.length} skills');
    await centre(tester, label);
    await tester.tap(label);
    await tester.pumpAndSettle();
    expect(find.text('Payments · ${groups[payments].value.length} skills'),
        findsOneWidget);
    expect(find.bySemanticsLabel(groups[payments].value.join(', ')),
        findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse,
        reason: 'reduced motion: the sphere jumps, never coasts');
  });

  testWidgets('skill sphere turns on drag, coasts, then rests', (tester) async {
    await pumpPortfolio(tester, 1440, reduceMotion: false);
    final sphere = find.bySemanticsLabel(RegExp('^Skill sphere'));
    await Scrollable.ensureVisible(tester.element(sphere), alignment: 0.5);
    // Frames at 60 fps: the sphere caps each step, as browsers can stall.
    Future<void> run(Duration d) async {
      for (var i = 0; i < d.inMilliseconds ~/ 16; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
    }

    await run(const Duration(seconds: 4));
    expect(tester.hasRunningAnimations, isFalse, reason: 'intro spin ends');

    final mouse = await tester.startGesture(tester.getCenter(sphere),
        kind: PointerDeviceKind.mouse);
    for (var i = 0; i < 8; i++) {
      await mouse.moveBy(const Offset(30, 6));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await mouse.up();
    await tester.pump(const Duration(milliseconds: 16));
    expect(tester.hasRunningAnimations, isTrue, reason: 'coasting');
    await run(const Duration(seconds: 5));
    expect(tester.hasRunningAnimations, isFalse, reason: 'at rest');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  for (final width in [1440.0, 375.0]) {
    testWidgets('every career milestone is shown at $width px', (tester) async {
      await pumpPortfolio(tester, width);
      for (final m in PortfolioContent.milestones) {
        expect(find.text(m.detail), findsOneWidget);
      }
      expect(find.textContaining('JOURNEY'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the journey line draws in with the scroll, then rests',
      (tester) async {
    await pumpPortfolio(tester, 1440, reduceMotion: false);
    final first = PortfolioContent.milestones.first;
    final last = PortfolioContent.milestones.last;
    double opacityOf(String text) => tester
        .widget<Opacity>(find
            .ancestor(of: find.text(text), matching: find.byType(Opacity))
            .first)
        .opacity;

    expect(opacityOf(last.detail), 0, reason: 'not reached yet');
    await Scrollable.ensureVisible(tester.element(find.text(last.detail)),
        alignment: 0.6);
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(opacityOf(first.detail), 1);
    expect(opacityOf(last.detail), 1);
    expect(tester.hasRunningAnimations, isFalse);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('impact numbers count up when the strip comes into view',
      (tester) async {
    // On a short window the impact strip starts below the fold.
    await pumpPortfolio(tester, 1440, reduceMotion: false, height: 700);
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('35%'), findsNothing, reason: 'not counted yet');

    await tester.drag(
        find.byType(SingleChildScrollView), const Offset(0, -300));
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('35%'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('hero holds still under reduced motion', (tester) async {
    await pumpPortfolio(tester, 1440);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: const Offset(1100, 300));
    await mouse.moveTo(const Offset(300, 500));
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
    expect(find.text('35%'), findsOneWidget, reason: 'final values shown');
  });

  testWidgets('animated hero, hover tilt and scroll run without errors',
      (tester) async {
    await pumpPortfolio(tester, 1440, reduceMotion: false);
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: const Offset(900, 400));
    await mouse.moveTo(const Offset(1100, 300));
    await tester.pump(const Duration(milliseconds: 300));

    await tester.drag(
        find.byType(SingleChildScrollView), const Offset(0, -2500));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
    // Hover a card deep in the page to exercise the 3D tilt.
    await mouse.moveTo(const Offset(400, 450));
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);

    // Unmount so the hero tickers are disposed before the test ends.
    await tester.pumpWidget(const SizedBox());
  });
}
