import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../content/portfolio_content.dart';
import '../hero/floating_shapes.dart';
import '../hero/polyhedron.dart';
import '../hero/solid_renderer.dart';
import '../motion/reveal.dart';
import '../theme/tokens.dart';
import '../widgets/hover_card.dart';
import '../widgets/section_shell.dart';
import '../widgets/tags.dart';

/// Engineering expertise: four tilting cards, each with a lit solid that
/// spins while the card is hovered, a result from the résumé as proof, and
/// the tools behind it.
class ExpertiseSection extends StatelessWidget {
  const ExpertiseSection({super.key});

  /// One solid per area, chosen to echo it — a building block, a coin, a
  /// launch-pointed tetrahedron and a sturdy many-sided icosahedron — each
  /// with a resting pose that shows several facets in distinct shades
  /// (found by a small search over rotations).
  static final _glyphs = [
    (Polyhedron.cube, (0.7, -0.6)),
    (Polyhedron.coin, (0.7, -0.6)),
    (Polyhedron.tetrahedron, (0.95, -2.35)),
    (Polyhedron.icosahedron, (-1.25, -0.75)),
  ];

  @override
  Widget build(BuildContext context) {
    const items = PortfolioContent.expertise;
    return SectionShell(
      index: 2,
      eyebrow: 'Expertise',
      title: PortfolioContent.expertiseTitle,
      intro: PortfolioContent.expertiseIntro,
      child: ResponsiveGrid(
        columns: context.windowSize.isCompact ? 1 : 2,
        gap: 20,
        equalHeight: true,
        children: [
          for (final (i, item) in items.indexed)
            Reveal(
              delay: Duration(milliseconds: 90 * i),
              child: _ExpertiseCard(
                index: i,
                item: item,
                glyph: _glyphs[i % _glyphs.length],
              ),
            ),
        ],
      ),
    );
  }
}

class _ExpertiseCard extends StatefulWidget {
  const _ExpertiseCard({
    required this.index,
    required this.item,
    required this.glyph,
  });
  final int index;
  final Expertise item;
  final (Polyhedron, (double, double)) glyph;

  @override
  State<_ExpertiseCard> createState() => _ExpertiseCardState();
}

class _ExpertiseCardState extends State<_ExpertiseCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final item = widget.item;
    return MouseRegion(
      opaque: false,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: HoverCard(
        padding: EdgeInsets.all(context.fluid(22, 30)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SolidGlyph(
                  shape: widget.glyph.$1,
                  rest: widget.glyph.$2,
                  spinning: _hovered,
                ),
                const Spacer(),
                Text(
                  (widget.index + 1).toString().padLeft(2, '0'),
                  style: context.text.labelMedium?.copyWith(color: p.muted),
                ),
              ],
            ),
            const SizedBox(height: Space.lg),
            Semantics(
              header: true,
              child: Text(item.title, style: context.text.titleLarge),
            ),
            const SizedBox(height: Space.sm),
            Text(item.body, style: context.text.bodyMedium),
            const SizedBox(height: Space.lg),
            Semantics(
              label: '${item.proof.value} ${item.proof.label}',
              excludeSemantics: true,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  GradientText(
                    item.proof.value,
                    style: context.text.headlineMedium?.copyWith(
                      fontSize: context.fluid(26, 32),
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(width: Space.md),
                  Expanded(
                    child: Text(item.proof.label,
                        style: context.text.bodySmall?.copyWith(color: p.text)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: Space.md),
            TagWrap(item.tools),
          ],
        ),
      ),
    );
  }
}

/// A lit lavender solid on a small tile. It rests at a fixed pose and turns
/// only while [spinning], easing to a stop afterwards, so it costs nothing
/// while the reader just scrolls past. Holds still under reduced motion.
class SolidGlyph extends StatefulWidget {
  const SolidGlyph({
    super.key,
    required this.shape,
    required this.spinning,
    this.rest = (0.6, 0.7),
    this.size = 72,
  });

  final Polyhedron shape;
  final bool spinning;

  /// Resting rotation about x and y, in radians.
  final (double, double) rest;
  final double size;

  @override
  State<SolidGlyph> createState() => _SolidGlyphState();
}

class _SolidGlyphState extends State<SolidGlyph>
    with SingleTickerProviderStateMixin {
  // Created on the first hover: most glyphs are never hovered.
  Ticker? _ticker;
  final _angle = ValueNotifier<double>(0);
  double _speed = 0;
  Duration _last = Duration.zero;

  static const _topSpeed = 1.8; // radians per second

  @override
  void didUpdateWidget(SolidGlyph old) {
    super.didUpdateWidget(old);
    if (!widget.spinning || Motion.reduced(context)) return;
    final ticker = _ticker ??= createTicker(_tick);
    if (!ticker.isActive) {
      _last = Duration.zero;
      ticker.start();
    }
  }

  void _tick(Duration elapsed) {
    final dt = ((elapsed - _last).inMicroseconds / 1e6).clamp(0.0, 0.05);
    _last = elapsed;
    final target = widget.spinning ? _topSpeed : 0.0;
    _speed += (target - _speed) * (1 - math.exp(-dt * 5));
    _angle.value += _speed * dt;
    if (!widget.spinning && _speed < 0.02) _ticker?.stop();
  }

  @override
  void dispose() {
    _ticker?.dispose();
    _angle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ExcludeSemantics(
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(-0.3, -0.4),
            radius: 1.1,
            colors: [
              p.accent.withValues(alpha: dark ? 0.2 : 0.16),
              p.surfaceRaised.withValues(alpha: 0.6),
            ],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: p.accent.withValues(alpha: 0.3)),
        ),
        child: RepaintBoundary(
          child: CustomPaint(
            painter: _GlyphPainter(
              shape: widget.shape,
              angle: _angle,
              rest: widget.rest,
              style: FloatingShapesPainter.solidStyle(dark),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlyphPainter extends CustomPainter {
  _GlyphPainter({
    required this.shape,
    required this.angle,
    required this.rest,
    required this.style,
  }) : super(repaint: angle);

  final Polyhedron shape;
  final ValueNotifier<double> angle;
  final (double, double) rest;
  final SolidStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    final a = angle.value;
    paintSolid(
      canvas,
      shape,
      c: size.center(Offset.zero),
      radius: size.shortestSide * 0.34,
      // Turning mainly about the vertical, with a little nod.
      ax: rest.$1 + a * 0.35,
      ay: rest.$2 + a,
      az: 0.12,
      light: SolidLight.standard,
      style: style,
    );
  }

  @override
  bool shouldRepaint(_GlyphPainter old) =>
      old.shape != shape ||
      old.angle != angle ||
      old.rest != rest ||
      old.style.base != style.base ||
      old.style.lit != style.lit;
}
