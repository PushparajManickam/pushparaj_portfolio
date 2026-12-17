// Regenerates every brand asset from the code that draws the logo:
//
//   fvm flutter test test/tool/export_brand_test.dart --dart-define=EXPORT_BRAND=true
//
// Skipped in normal test runs, so CI never rewrites files. Lives under test/
// so flutter_test_config.dart loads the real fonts for the wordmark.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pushparaj_portfolio/brand/brand_logo.dart';
import 'package:pushparaj_portfolio/brand/brand_mark.dart';
import 'package:pushparaj_portfolio/brand/brand_svg.dart';
import 'package:pushparaj_portfolio/content/portfolio_content.dart';
import 'package:pushparaj_portfolio/hero/hero_orbit.dart';
import 'package:pushparaj_portfolio/theme/portfolio_theme.dart';
import 'package:pushparaj_portfolio/theme/tokens.dart';

const _export = bool.fromEnvironment('EXPORT_BRAND');

void main() {
  testWidgets('export brand assets', skip: !_export, (tester) async {
    tester.view.physicalSize = const Size(1400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Directory('brand').createSync();

    Future<void> png(String path, Widget child, Size size,
        {double ratio = 1}) async {
      final key = GlobalKey();
      await tester.pumpWidget(Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: RepaintBoundary(
            key: key,
            child: SizedBox.fromSize(size: size, child: child),
          ),
        ),
      ));
      await tester.runAsync(() async {
        // Let images decode, then pump them into the frame.
        await Future<void>.delayed(const Duration(milliseconds: 600));
      });
      await tester.pump();
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: ratio);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        File(path).writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }

    Widget mark(double size,
            {BrandTone tone = BrandTone.onLight,
            double radius = 26,
            double inset = 0,
            BrandGeometry geometry = BrandGeometry.pm}) =>
        CustomPaint(
          size: Size.square(size),
          painter: BrandMarkPainter(
            tone: tone,
            tileRadius: radius,
            inset: inset,
            geometry: geometry,
          ),
        );

    // ── Web: favicon, PWA and touch icons.
    File('web/favicon.svg').writeAsStringSync(BrandSvg.favicon());
    await png('web/favicon.png', mark(64, geometry: BrandGeometry.pmBold),
        const Size.square(64));
    for (final s in [192.0, 512.0]) {
      await png('web/icons/Icon-${s.toInt()}.png', mark(s), Size.square(s));
      // Maskable: full bleed; the OS crops to its own shape, so the mark
      // stays inside the central safe zone.
      await png('web/icons/Icon-maskable-${s.toInt()}.png',
          mark(s, radius: 0, inset: 20), Size.square(s));
    }
    // iOS rounds the corners itself and shows transparency as black.
    await png('web/icons/apple-touch-icon.png', mark(180, radius: 0, inset: 12),
        const Size.square(180));

    // ── Brand kit: vector marks, animated intro, lockups.
    for (final (name, tone) in [
      ('dark', BrandTone.onDark),
      ('light', BrandTone.onLight),
    ]) {
      File('brand/pm-mark-on-$name.svg')
          .writeAsStringSync(BrandSvg.mark(tone: tone));
      File('brand/pm-monogram-on-$name.svg')
          .writeAsStringSync(BrandSvg.mark(tone: tone, tile: false));
      File('brand/pm-intro-on-$name.svg')
          .writeAsStringSync(BrandSvg.mark(tone: tone, animated: true));
      await png('brand/pm-lockup-on-$name.png',
          BrandLockup(markSize: 72, tone: tone), const Size(620, 96),
          ratio: 2);
    }

    // ── Social preview card (Open Graph / Twitter), 1200 × 630.
    await png('web/og-image.png', const _SocialCard(), const Size(1200, 630));
  });
}

class _SocialCard extends StatelessWidget {
  const _SocialCard();

  @override
  Widget build(BuildContext context) {
    final theme = portfolioTheme(Brightness.dark);
    final p = PortfolioPalette.dark;
    return Theme(
      data: theme,
      child: Builder(builder: (context) {
        final text = Theme.of(context).textTheme;
        final name = text.displayLarge?.copyWith(fontSize: 92);
        return DecoratedBox(
          decoration: BoxDecoration(
            color: p.background,
            gradient: RadialGradient(
              center: const Alignment(-0.9, -1),
              radius: 1.3,
              colors: [
                Lavender.deep.withValues(alpha: 0.45),
                p.background,
              ],
            ),
          ),
          child: Stack(children: [
            const Positioned(
              right: 56,
              top: 75,
              child: HeroOrbit(size: 480, active: false),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(80, 64, 0, 64),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const BrandMark(size: 64, tone: BrandTone.onDark),
                  const Spacer(),
                  Text(
                    '${PortfolioContent.role}  ·  ${PortfolioContent.location}'
                        .toUpperCase(),
                    style: text.labelMedium
                        ?.copyWith(color: p.accent, fontSize: 20),
                  ),
                  const SizedBox(height: 14),
                  Text(PortfolioContent.firstName, style: name),
                  ShaderMask(
                    blendMode: BlendMode.srcIn,
                    shaderCallback: p.accentGradient.createShader,
                    child: Text(PortfolioContent.lastName, style: name),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: 620,
                    child: Text(
                      'Payment-grade mobile apps with Flutter — UPI, digital '
                      'banking and investing.',
                      style: text.headlineSmall
                          ?.copyWith(fontSize: 30, color: p.text),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    '5+ years  ·  1M+ active users  ·  2 fintech awards',
                    style: text.bodyLarge?.copyWith(fontSize: 22),
                  ),
                ],
              ),
            ),
          ]),
        );
      }),
    );
  }
}
