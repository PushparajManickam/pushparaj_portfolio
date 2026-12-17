import 'dart:math' as math;
import 'dart:ui' show FontFeature, PointMode;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../content/portfolio_content.dart';
import '../hero/floating_shapes.dart';
import '../hero/hero_orbit.dart';
import '../motion/count_up.dart';
import '../motion/paint_transform.dart';
import '../motion/reveal.dart';
import '../theme/tokens.dart';
import '../widgets/buttons.dart';
import '../widgets/section_shell.dart';
import '../widgets/tags.dart';
import '../motion/scroll_progress.dart';

/// Landing view: identity, value statement, CTAs, 3D orbit and impact strip.
class HeroSection extends StatefulWidget {
  const HeroSection({
    super.key,
    required this.scroll,
    required this.onViewWork,
    required this.topInset,
  });

  final ScrollController scroll;
  final VoidCallback onViewWork;

  /// Height of the floating nav bar drawn over the hero.
  final double topInset;

  @override
  State<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<HeroSection>
    with SingleTickerProviderStateMixin {
  final _pointer = ValueNotifier<Offset?>(null);

  /// Clock and smoothed pointer lean shared by the floating shapes, the
  /// parallax layers and the extruded name; ticks only while the hero is on
  /// screen and motion is allowed.
  final _motion = HeroMotion();
  late final Ticker _ticker = createTicker(_onTick);
  Duration _lastTick = Duration.zero;

  /// Scrolls that matter to the hero: those while it is on screen, plus
  /// the one that takes it off. The raw controller would repaint the
  /// parallax layers on every scroll frame anywhere on the page.
  final _heroScroll = RepaintSignal();
  late final Listenable _scrollOrMotion =
      Listenable.merge([_heroScroll, _motion]);

  /// Whether any of the hero is on screen. The rotating statement and the
  /// availability pulse loop forever, and on the web any running ticker makes
  /// Flutter redraw the whole page every frame — so they pause off screen.
  final _visible = ValueNotifier(true);

  @override
  void initState() {
    super.initState();
    widget.scroll.addListener(_onScroll);
    _visible.addListener(_syncTicker);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncTicker();
  }

  void _syncTicker() {
    final run = _visible.value && !Motion.reduced(context);
    if (run && !_ticker.isActive) {
      _lastTick = Duration.zero;
      _ticker.start();
    } else if (!run && _ticker.isActive) {
      _ticker.stop();
    }
  }

  void _onTick(Duration elapsed) {
    final dt = ((elapsed - _lastTick).inMicroseconds / 1e6).clamp(0.0, 0.05);
    _lastTick = elapsed;
    _motion.tick(dt, _pointer.value ?? Offset.zero);
  }

  @override
  void didUpdateWidget(HeroSection old) {
    super.didUpdateWidget(old);
    if (old.scroll != widget.scroll) {
      old.scroll.removeListener(_onScroll);
      widget.scroll.addListener(_onScroll);
    }
  }

  void _onScroll() {
    final height = context.size?.height;
    if (height == null || !widget.scroll.hasClients) return;
    final was = _visible.value;
    _visible.value = widget.scroll.offset < height;
    if (was || _visible.value) _heroScroll.ping();
  }

  @override
  void dispose() {
    widget.scroll.removeListener(_onScroll);
    _ticker.dispose();
    _motion.dispose();
    _pointer.dispose();
    _visible.dispose();
    _heroScroll.dispose();
    super.dispose();
  }

  void _track(PointerEvent e) {
    final size = context.size;
    if (size == null || size.isEmpty) return;
    _pointer.value = Offset(
      (e.localPosition.dx / size.width * 2 - 1).clamp(-1.0, 1.0),
      (e.localPosition.dy / size.height * 2 - 1).clamp(-1.0, 1.0),
    );
  }

  @override
  Widget build(BuildContext context) {
    final window = context.windowSize;
    final screen = MediaQuery.sizeOf(context);
    final orbitSize = window.isExpanded
        ? math.min(540.0, screen.width * 0.42)
        : math.min(380.0, screen.width - 40);

    final reduced = Motion.reduced(context);
    double scrollOffset() =>
        widget.scroll.hasClients ? widget.scroll.offset : 0.0;

    // Depth layers: the orbit sits behind the copy, so it drifts with the
    // scroll and leans toward the pointer; the copy leans slightly away.
    final orbit = ListenableBuilder(
      listenable: _scrollOrMotion,
      builder: (context, child) {
        final offset = scrollOffset();
        final parallax = reduced
            ? Offset.zero
            : Offset(0, offset * 0.22) + _motion.lean * 10;
        return PaintTransform.translate(
          offset: parallax,
          child: HeroOrbit(
            size: orbitSize,
            pointer: _pointer,
            // Pause rendering once the hero has scrolled out of view.
            active: offset < screen.height,
          ),
        );
      },
    );

    final copy = ValueListenableBuilder<bool>(
      valueListenable: _visible,
      builder: (context, visible, child) =>
          TickerMode(enabled: visible, child: child!),
      child: AnimatedBuilder(
        animation: _motion,
        builder: (context, child) => PaintTransform.translate(
          offset: reduced ? Offset.zero : _motion.lean * -5,
          child: child,
        ),
        child: _HeroCopy(onViewWork: widget.onViewWork, motion: _motion),
      ),
    );

    return MouseRegion(
      onHover: _track,
      onExit: (_) => _pointer.value = null,
      child: Stack(children: [
        const Positioned.fill(child: _HeroBackdrop()),
        Positioned.fill(
          child: ExcludeSemantics(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: FloatingShapesPainter(
                    motion: _motion,
                    shapes: FloatingShape.layoutFor(window),
                    palette: context.palette,
                    dark: Theme.of(context).brightness == Brightness.dark,
                    scroll: scrollOffset,
                    animate: !reduced,
                    repaint: _scrollOrMotion,
                  ),
                ),
              ),
            ),
          ),
        ),
        ContentWidth(
          child: Padding(
            padding: EdgeInsets.only(
              top: widget.topInset + (window.isExpanded ? 40 : 16),
              bottom: context.fluid(40, 72),
            ),
            child: Column(children: [
              ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: window.isExpanded
                      ? math.max(560, screen.height - widget.topInset - 220)
                      : 0,
                ),
                child: window.isExpanded
                    ? Row(children: [
                        Expanded(flex: 11, child: copy),
                        const SizedBox(width: Space.xl),
                        Expanded(flex: 10, child: Center(child: orbit)),
                      ])
                    : Column(children: [
                        Center(child: orbit),
                        const SizedBox(height: Space.lg),
                        copy,
                      ]),
              ),
              SizedBox(height: context.fluid(40, 56)),
              const _ImpactStrip(),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy({required this.onViewWork, required this.motion});
  final VoidCallback onViewWork;
  final HeroMotion motion;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final nameStyle = context.text.displayLarge?.copyWith(
      fontSize: context.fluid(48, 84),
      letterSpacing: context.fluid(-1.4, -2.8),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (PortfolioContent.availability != null)
          const Reveal(child: _AvailabilityPill()),
        const SizedBox(height: Space.lg),
        Reveal(
          delay: const Duration(milliseconds: 80),
          child: Text(
            context.windowSize.isCompact
                ? '${PortfolioContent.role.toUpperCase()}\n'
                    '${PortfolioContent.location.toUpperCase()}'
                : '${PortfolioContent.role.toUpperCase()}  ·  '
                    '${PortfolioContent.location.toUpperCase()}',
            style: context.text.labelMedium
                ?.copyWith(color: p.accent, height: 1.7),
          ),
        ),
        const SizedBox(height: Space.md),
        Reveal(
          delay: const Duration(milliseconds: 140),
          child: Semantics(
            header: true,
            label: PortfolioContent.name,
            excludeSemantics: true,
            child: _ExtrudedName(style: nameStyle, motion: motion),
          ),
        ),
        const SizedBox(height: Space.lg),
        Reveal(
          delay: const Duration(milliseconds: 220),
          child: _RotatingStatement(
            style: context.text.headlineSmall
                ?.copyWith(fontSize: context.fluid(20, 27)),
          ),
        ),
        const SizedBox(height: Space.md),
        Reveal(
          delay: const Duration(milliseconds: 280),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 580),
            child:
                Text(PortfolioContent.heroBody, style: context.text.bodyLarge),
          ),
        ),
        const SizedBox(height: Space.xl),
        Reveal(
          delay: const Duration(milliseconds: 340),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              GradientButton(
                label: 'View my work',
                icon: Icons.arrow_downward_rounded,
                onPressed: onViewWork,
              ),
              ExternalLink(
                url: PortfolioContent.resume,
                builder: (context, open) => OutlinedButton.icon(
                  onPressed: open,
                  icon: const Icon(Icons.description_outlined, size: 18),
                  label: const Text('Download résumé'),
                ),
              ),
              const _SocialIcons(),
            ],
          ),
        ),
      ],
    );
  }
}

/// The name with a shallow 3D extrusion: a few stacked copies behind it,
/// stepping away from the light. The light follows the pointer (the same
/// light as the floating crystals), so the letters seem to turn with it.
///
/// The copies are static text moved by [PaintTransform], so the extrusion
/// costs no layout or semantics work per frame.
class _ExtrudedName extends StatelessWidget {
  const _ExtrudedName({required this.style, required this.motion});
  final TextStyle? style;
  final HeroMotion motion;

  static const _layers = 5;
  static const _step = 1.15;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final reduced = Motion.reduced(context);
    final depth = dark ? Lavender.deep : Lavender.brand;

    Widget name(TextStyle? first, {bool gradient = false}) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(PortfolioContent.firstName, style: first),
            gradient
                ? GradientText(PortfolioContent.lastName, style: first)
                : Text(PortfolioContent.lastName, style: first),
          ],
        );

    final layers = [
      for (var i = _layers; i >= 1; i--)
        name(style?.copyWith(
          color: depth.withValues(
              alpha: (dark ? 0.85 : 0.95) * (1 - (i - 1) / (_layers + 1))),
        )),
    ];

    return AnimatedBuilder(
      animation: motion,
      builder: (context, child) {
        // Extrude away from the light: down-right at rest, swinging opposite
        // the pointer.
        final lean = reduced ? Offset.zero : motion.lean;
        var d = Offset(0.55 - lean.dx * 0.6, 0.8 - lean.dy * 0.6);
        d = d / math.max(d.distance, 0.001) * _step;
        return Stack(
          children: [
            for (var k = 0; k < layers.length; k++)
              Positioned.fill(
                child: PaintTransform.translate(
                  offset: d * (_layers - k).toDouble(),
                  child: layers[k],
                ),
              ),
            child!,
          ],
        );
      },
      child: name(style, gradient: true),
    );
  }
}

class _SocialIcons extends StatelessWidget {
  const _SocialIcons();

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (label, url, icon) in [
            ('GitHub', PortfolioContent.github, FontAwesomeIcons.github),
            (
              'LinkedIn',
              PortfolioContent.linkedin,
              FontAwesomeIcons.linkedinIn
            ),
            (
              'Email',
              'mailto:${PortfolioContent.email}',
              FontAwesomeIcons.envelope
            ),
          ])
            ExternalLink(
              url: url,
              builder: (context, open) => IconButton(
                tooltip: label,
                onPressed: open,
                icon: FaIcon(icon, size: 19),
              ),
            ),
        ],
      );
}

/// "I build … for `domain`", cycling through domains with a vertical slide.
class _RotatingStatement extends StatefulWidget {
  const _RotatingStatement({this.style});
  final TextStyle? style;

  @override
  State<_RotatingStatement> createState() => _RotatingStatementState();
}

class _RotatingStatementState extends State<_RotatingStatement>
    with SingleTickerProviderStateMixin {
  // A ticker-driven hold (not a Timer), so it pauses with TickerMode.
  late final AnimationController _hold = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() => _index = (_index + 1) % _domains.length);
        _hold.forward(from: 0);
      }
    });
  int _index = 0;
  static const _domains = PortfolioContent.heroDomains;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reduced(context)) {
      _hold.stop();
    } else if (!_hold.isAnimating) {
      _hold.forward();
    }
  }

  @override
  void dispose() {
    _hold.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final full =
        '${PortfolioContent.heroLead} ${_domains.take(_domains.length - 1).join(', ')} and ${_domains.last}.';
    if (Motion.reduced(context)) return Text(full, style: widget.style);

    return Semantics(
      label: full,
      excludeSemantics: true,
      child: Text.rich(
        TextSpan(style: widget.style, children: [
          TextSpan(text: '${PortfolioContent.heroLead} '),
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: ClipRect(
              child: AnimatedSwitcher(
                duration: Motion.slow,
                layoutBuilder: (current, previous) => Stack(
                  alignment: Alignment.centerLeft,
                  children: [...previous, if (current != null) current],
                ),
                // Sequential, never a crossfade: the old word leaves in the
                // first half (its animation runs 1 → 0, so it is visible
                // only above 0.5) and the new one arrives in the second, so
                // the two never overlap as a ghost.
                transitionBuilder: (child, animation) {
                  final incoming = child.key == ValueKey(_index);
                  final t = CurvedAnimation(
                    parent: animation,
                    curve: const Interval(0.5, 1, curve: Curves.easeOutCubic),
                  );
                  return FadeTransition(
                    opacity: t,
                    child: SlideTransition(
                      position: Tween(
                        begin: Offset(0, incoming ? 0.6 : -0.6),
                        end: Offset.zero,
                      ).animate(t),
                      child: child,
                    ),
                  );
                },
                child: Text(
                  _domains[_index],
                  key: ValueKey(_index),
                  style: widget.style?.copyWith(
                    color: p.accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _AvailabilityPill extends StatefulWidget {
  const _AvailabilityPill();

  @override
  State<_AvailabilityPill> createState() => _AvailabilityPillState();
}

class _AvailabilityPillState extends State<_AvailabilityPill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reduced(context)) {
      _pulse.stop();
    } else if (!_pulse.isAnimating) {
      _pulse.repeat();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 16, 8),
      decoration: BoxDecoration(
        color: p.accent.withValues(alpha: 0.1),
        borderRadius: Radii.pill,
        border: Border.all(color: p.accent.withValues(alpha: 0.4)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        SizedBox.square(
          dimension: 14,
          child: AnimatedBuilder(
            animation: _pulse,
            builder: (context, _) => CustomPaint(
              painter: _PulsePainter(_pulse.value, p.accent),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          PortfolioContent.availability!,
          style:
              context.text.labelLarge?.copyWith(fontSize: 13.5, color: p.text),
        ),
      ]),
    );
  }
}

class _PulsePainter extends CustomPainter {
  _PulsePainter(this.t, this.color);
  final double t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    canvas.drawCircle(
        c, 3 + 4 * t, Paint()..color = color.withValues(alpha: 0.45 * (1 - t)));
    canvas.drawCircle(c, 3.5, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_PulsePainter old) => old.t != t || old.color != color;
}

class _ImpactStrip extends StatelessWidget {
  const _ImpactStrip();

  @override
  Widget build(BuildContext context) {
    // One reveal drives both the entrance and the count, so the numbers run
    // when the strip comes into view rather than at page load.
    return Reveal(
      delay: const Duration(milliseconds: 420),
      duration: const Duration(milliseconds: 1800),
      builder: (context, t, _) {
        final enter = revealSegment(t, 0, 0.45);
        return Opacity(
          opacity: enter,
          alwaysIncludeSemantics: true,
          child: PaintTransform.translate(
            offset: Offset(0, (1 - enter) * 28),
            child: _strip(context, revealSegment(t, 0.12, 1)),
          ),
        );
      },
      child: const SizedBox.shrink(),
    );
  }

  Widget _strip(BuildContext context, double count) {
    final p = context.palette;
    final columns = context.windowSize.isCompact ? 2 : 4;
    return Container(
      padding: EdgeInsets.all(context.fluid(18, 28)),
      decoration: BoxDecoration(
        color: p.surface.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(Radii.lg),
        border: Border.all(color: p.border),
      ),
      child: ResponsiveGrid(
        columns: columns,
        gap: 16,
        children: [
          for (final m in PortfolioContent.impact)
            Semantics(
              label: '${m.value} ${m.label}',
              excludeSemantics: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShaderMask(
                    blendMode: BlendMode.srcIn,
                    shaderCallback: p.accentGradient.createShader,
                    child: CountUp(
                      m.value,
                      progress: count,
                      style: context.text.displaySmall?.copyWith(
                        fontSize: context.fluid(30, 44),
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(m.label, style: context.text.bodySmall),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// A dot grid fading out toward the bottom. The aurora that used to live
/// here is now part of the page-wide ambient layer, so it can flow past the
/// hero without a clipped edge.
class _HeroBackdrop extends StatelessWidget {
  const _HeroBackdrop();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: RepaintBoundary(
          child: CustomPaint(painter: _DotGridPainter(context.palette.border)),
        ),
      );
}

class _DotGridPainter extends CustomPainter {
  _DotGridPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const gap = 28.0;
    final paint = Paint()
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    // One draw per row, fading toward the bottom so the grid never competes
    // with content (no saveLayer or mask needed).
    for (var y = gap / 2; y < size.height; y += gap) {
      final alpha = 0.6 * (1 - y / size.height);
      if (alpha <= 0.02) break;
      paint.color = color.withValues(alpha: alpha);
      canvas.drawPoints(
          PointMode.points,
          [
            for (var x = gap / 2; x < size.width; x += gap) Offset(x, y),
          ],
          paint);
    }
  }

  @override
  bool shouldRepaint(_DotGridPainter old) => old.color != color;
}
