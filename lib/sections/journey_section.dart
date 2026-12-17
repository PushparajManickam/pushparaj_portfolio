import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../content/portfolio_content.dart';
import '../motion/paint_transform.dart';
import '../motion/reveal.dart';
import '../motion/scroll_progress.dart';
import '../theme/tokens.dart';
import '../widgets/hover_card.dart';
import '../widgets/scroll_rail.dart';
import '../widgets/section_shell.dart';
import '../widgets/tags.dart';

/// Career journey, replacing the old Recognition grid: degree, roles and
/// awards as milestones on one line.
///
/// On wide screens the line is a wave across the page that draws itself as
/// the section scrolls into view, each card appearing as the line reaches
/// it. Elsewhere (and with large text) it is the same vertical rail as the
/// Experience section. Both are scroll-driven: nothing ticks at rest.
class JourneySection extends StatelessWidget {
  const JourneySection({super.key});

  static List<Milestone> get milestones => [
        ...PortfolioContent.milestones,
        for (final c in PortfolioContent.certifications)
          Milestone(c.year, c.title, c.issuer, MilestoneKind.credential),
      ];

  @override
  Widget build(BuildContext context) {
    final items = milestones;
    final largeText = MediaQuery.textScalerOf(context).scale(16) > 18;
    final wide =
        context.windowSize.isExpanded && !largeText && items.length <= 7;
    return SectionShell(
      index: 6,
      eyebrow: 'Journey',
      title: PortfolioContent.journeyTitle,
      intro: PortfolioContent.journeyIntro,
      child: wide ? _WaveJourney(items: items) : _RailJourney(items: items),
    );
  }

  static IconData iconFor(MilestoneKind kind) => switch (kind) {
        MilestoneKind.education => Icons.school_outlined,
        MilestoneKind.role => Icons.work_outline_rounded,
        MilestoneKind.award => Icons.emoji_events_outlined,
        MilestoneKind.credential => Icons.workspace_premium_outlined,
      };
}

// ── Wide: a wave drawn across the page ─────────────────────────────────────

class _WaveJourney extends StatelessWidget {
  const _WaveJourney({required this.items});
  final List<Milestone> items;

  static const _area = 210.0; // room for a card above or below the line
  static const _band = 72.0; // the line's own band
  static const _height = _area * 2 + _band;

  /// Where each node sits: evenly spaced, nudged toward its card so the
  /// line waves gently between them.
  static List<Offset> nodes(int n, double width) => [
        for (var i = 0; i < n; i++)
          Offset(width * (i + 0.5) / n,
              _area + _band / 2 + (i.isEven ? -16.0 : 16.0)),
      ];

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final viewport = MediaQuery.sizeOf(context).height;
    return ScrollLinked(
      builder: (context, scroll, top) {
        // 0 → 1 as the journey rises from the bottom of the window to its
        // upper third.
        double progress() {
          if (scroll == null) return 1;
          final t = top();
          return t == null ? 0 : ScrollProgress.between(t, viewport);
        }

        return LayoutBuilder(builder: (context, constraints) {
          final width = constraints.maxWidth;
          final points = nodes(items.length, width);
          final cardWidth = math.min(300.0, width / items.length * 1.7);
          return SizedBox(
            height: _height,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(
                child: // Scroll-driven: its own layer, so drawing the line does not
                    // re-record the cards.
                    RepaintBoundary(
                        child: CustomPaint(
                  painter: _WavePainter(
                    points: points,
                    progress: progress,
                    cardsAbove: [
                      for (var i = 0; i < items.length; i++) i.isEven
                    ],
                    track: p.border,
                    accent: p.accent,
                    accent2: p.accent2,
                    background: p.background,
                    current: [for (final m in items) m.current],
                    repaint: scroll,
                  ),
                )),
              ),
              for (final (i, m) in items.indexed)
                Positioned(
                  left: (points[i].dx - cardWidth / 2)
                      .clamp(0.0, width - cardWidth),
                  width: cardWidth,
                  top: i.isEven ? null : _area + _band,
                  bottom: i.isEven ? _area + _band : null,
                  child: _Arrival(
                    scroll: scroll,
                    progress: progress,
                    at: points[i].dx / width,
                    above: i.isEven,
                    child: _MilestoneCard(milestone: m),
                  ),
                ),
            ]),
          );
        });
      },
    );
  }
}

/// Fades and slides a card in as the line passes [at] (0..1 across).
class _Arrival extends StatelessWidget {
  const _Arrival({
    required this.scroll,
    required this.progress,
    required this.at,
    required this.above,
    required this.child,
  });

  final Listenable? scroll;
  final double Function() progress;
  final double at;
  final bool above;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final s = scroll;
    if (s == null) return child;
    return ListenableBuilder(
      listenable: s,
      builder: (context, child) {
        final t = revealSegment(progress(), at - 0.06, at + 0.08);
        return Opacity(
          opacity: t,
          alwaysIncludeSemantics: true,
          child: PaintTransform.translate(
            offset: Offset(0, (1 - t) * (above ? 18 : -18)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

class _WavePainter extends CustomPainter {
  _WavePainter({
    required this.points,
    required this.progress,
    required this.cardsAbove,
    required this.current,
    required this.track,
    required this.accent,
    required this.accent2,
    required this.background,
    super.repaint,
  });

  final List<Offset> points;
  final double Function() progress;
  final List<bool> cardsAbove, current;
  final Color track, accent, accent2, background;

  /// A smooth curve through every node (Catmull-Rom as cubic Béziers),
  /// running in from the left edge and out to the right.
  Path _wave(Size size) {
    final mid = _WaveJourney._area + _WaveJourney._band / 2;
    final pts = [Offset(0, mid), ...points, Offset(size.width, mid)];
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 0; i < pts.length - 1; i++) {
      final p0 = pts[math.max(0, i - 1)], p1 = pts[i];
      final p2 = pts[i + 1], p3 = pts[math.min(pts.length - 1, i + 2)];
      final c1 = p1 + (p2 - p0) / 6, c2 = p2 - (p3 - p1) / 6;
      path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress();
    final wave = _wave(size);
    canvas.drawPath(
      wave,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = track.withValues(alpha: 0.8),
    );

    // Draw the line up to the reader's progress, measured along x so the
    // nodes light exactly when the cards arrive.
    final reach = size.width * t;
    final metric = wave.computeMetrics().first;
    var lo = 0.0, hi = metric.length;
    for (var k = 0; k < 24; k++) {
      final m = (lo + hi) / 2;
      if (metric.getTangentForOffset(m)!.position.dx < reach) {
        lo = m;
      } else {
        hi = m;
      }
    }
    if (lo > 0) {
      final drawn = metric.extractPath(0, lo);
      final shader = ui.Gradient.linear(
          Offset.zero, Offset(size.width, 0), [accent, accent2]);
      canvas.drawPath(
        drawn,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..shader = shader
          ..color = accent.withValues(alpha: 0.25)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
      canvas.drawPath(
        drawn,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round
          ..shader = shader,
      );
      if (t < 1) {
        final head = metric.getTangentForOffset(lo)!.position;
        canvas.drawCircle(
          head,
          8,
          Paint()
            ..color = accent.withValues(alpha: 0.45)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
        );
      }
    }

    // Stems to the cards and the nodes, lit as the line reaches them.
    for (final (i, c) in points.indexed) {
      final lit = ((reach - c.dx + 10) / 40).clamp(0.0, 1.0);
      final stemEnd = Offset(
          c.dx,
          cardsAbove[i]
              ? _WaveJourney._area - 2
              : _WaveJourney._area + _WaveJourney._band + 2);
      canvas.drawLine(
        c,
        stemEnd,
        Paint()
          ..strokeWidth = 1.5
          ..color = Color.lerp(track, accent, lit)!.withValues(alpha: 0.7),
      );
      if (lit > 0 && current[i]) {
        canvas.drawCircle(
          c,
          16,
          Paint()
            ..color = accent.withValues(alpha: 0.4 * lit)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
        );
      }
      final r = 7 + 2 * lit;
      canvas.drawCircle(c, r, Paint()..color = background);
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = Color.lerp(track, accent, lit)!,
      );
      if (lit > 0) {
        canvas.drawCircle(
          c,
          (r - 3.5) * lit,
          Paint()
            ..shader = RadialGradient(colors: [accent, accent2])
                .createShader(Rect.fromCircle(center: c, radius: r)),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_WavePainter old) =>
      old.points.length != points.length ||
      (points.isNotEmpty && old.points.last != points.last) ||
      old.track != track ||
      old.accent != accent ||
      old.background != background;
}

// ── Narrow: the Experience rail ────────────────────────────────────────────

class _RailJourney extends StatelessWidget {
  const _RailJourney({required this.items});
  final List<Milestone> items;

  @override
  Widget build(BuildContext context) {
    final compact = context.windowSize.isCompact;
    return Column(children: [
      for (final (i, m) in items.indexed)
        RailSegment(
          first: i == 0,
          last: i == items.length - 1,
          current: m.current,
          nodeTop: 32,
          width: compact ? 22 : 40,
          gap: compact ? 10 : 16,
          child: Padding(
            padding: EdgeInsets.only(bottom: i == items.length - 1 ? 0 : 16),
            child: Reveal(child: _MilestoneCard(milestone: m)),
          ),
        ),
    ]);
  }
}

// ── Shared card ────────────────────────────────────────────────────────────

class _MilestoneCard extends StatelessWidget {
  const _MilestoneCard({required this.milestone});
  final Milestone milestone;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final m = milestone;
    final award = m.kind == MilestoneKind.award;
    return Semantics(
      container: true,
      child: HoverCard(
        maxTilt: 0.06,
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: award ? p.accentGradient : null,
                  color: award ? null : p.accent.withValues(alpha: 0.12),
                  border: award
                      ? null
                      : Border.all(color: p.accent.withValues(alpha: 0.35)),
                ),
                child: Icon(JourneySection.iconFor(m.kind),
                    size: 16, color: award ? p.onAccent : p.accent),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(m.date.toUpperCase(),
                    style: context.text.labelSmall?.copyWith(color: p.accent)),
              ),
              if (m.current) const Tag('Now', emphasis: true),
            ]),
            const SizedBox(height: 10),
            Text(m.title,
                style: context.text.titleMedium?.copyWith(height: 1.25)),
            const SizedBox(height: 4),
            Text(m.detail, style: context.text.bodySmall),
          ],
        ),
      ),
    );
  }
}
