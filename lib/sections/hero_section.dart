import 'dart:math' as math;
import 'dart:ui' show FontFeature, PointMode;

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../content/portfolio_content.dart';
import '../hero/hero_orbit.dart';
import '../motion/count_up.dart';
import '../motion/paint_transform.dart';
import '../motion/reveal.dart';
import '../theme/tokens.dart';
import '../widgets/buttons.dart';
import '../widgets/section_shell.dart';
import '../widgets/tags.dart';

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

class _HeroSectionState extends State<HeroSection> {
  final _pointer = ValueNotifier<Offset?>(null);

  @override
  void dispose() {
    _pointer.dispose();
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

    final orbit = ListenableBuilder(
      listenable: widget.scroll,
      builder: (context, child) {
        final offset = widget.scroll.hasClients ? widget.scroll.offset : 0.0;
        final parallax = Motion.reduced(context) ? 0.0 : offset * 0.22;
        return PaintTransform.translate(
          offset: Offset(0, parallax),
          child: HeroOrbit(
            size: orbitSize,
            pointer: _pointer,
            // Pause rendering once the hero has scrolled out of view.
            active: offset < screen.height,
          ),
        );
      },
    );

    final copy = _HeroCopy(onViewWork: widget.onViewWork);

    return MouseRegion(
      onHover: _track,
      onExit: (_) => _pointer.value = null,
      child: Stack(children: [
        Positioned.fill(child: _HeroBackdrop(scroll: widget.scroll)),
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
  const _HeroCopy({required this.onViewWork});
  final VoidCallback onViewWork;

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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(PortfolioContent.firstName, style: nameStyle),
                GradientText(PortfolioContent.lastName, style: nameStyle),
              ],
            ),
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
                switchInCurve: Motion.emphasized,
                switchOutCurve: Curves.easeIn,
                layoutBuilder: (current, previous) => Stack(
                  alignment: Alignment.centerLeft,
                  children: [...previous, if (current != null) current],
                ),
                transitionBuilder: (child, animation) {
                  final incoming = child.key == ValueKey(_index);
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween(
                        begin: Offset(0, incoming ? 0.8 : -0.8),
                        end: Offset.zero,
                      ).animate(animation),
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
        color: p.success.withValues(alpha: 0.1),
        borderRadius: Radii.pill,
        border: Border.all(color: p.success.withValues(alpha: 0.35)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        SizedBox.square(
          dimension: 14,
          child: AnimatedBuilder(
            animation: _pulse,
            builder: (context, _) => CustomPaint(
              painter: _PulsePainter(_pulse.value, p.success),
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
    final p = context.palette;
    final columns = context.windowSize.isCompact ? 2 : 4;
    return Reveal(
      delay: const Duration(milliseconds: 420),
      child: Container(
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
      ),
    );
  }
}

/// Soft aurora blobs and a faded dot grid; blobs drift with scroll for depth.
class _HeroBackdrop extends StatelessWidget {
  const _HeroBackdrop({required this.scroll});
  final ScrollController scroll;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final dark = Theme.of(context).brightness == Brightness.dark;
    Widget blob(Color color, double size) => IgnorePointer(
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [
                color.withValues(alpha: dark ? 0.22 : 0.14),
                color.withValues(alpha: 0),
              ]),
            ),
          ),
        );

    // The bottom fade is a background-coloured gradient drawn on top, not a
    // ShaderMask: a mask would cost a full-hero saveLayer on every frame.
    return ExcludeSemantics(
      child: ClipRect(
        child: Stack(children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(painter: _DotGridPainter(p.border)),
            ),
          ),
          ListenableBuilder(
            listenable: scroll,
            builder: (context, _) {
              final y = scroll.hasClients && !Motion.reduced(context)
                  ? scroll.offset
                  : 0.0;
              return Stack(children: [
                Positioned(
                    left: -220,
                    top: -180 + y * 0.35,
                    child: blob(p.accent, 720)),
                Positioned(
                    right: -260,
                    top: 120 + y * 0.15,
                    child: blob(p.accent3, 680)),
                Positioned(
                    left: 260,
                    bottom: -320 - y * 0.1,
                    child: blob(p.accent2, 620)),
              ]);
            },
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 260,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [p.background.withValues(alpha: 0), p.background],
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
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
