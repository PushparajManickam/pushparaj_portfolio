import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../content/portfolio_content.dart';
import '../theme/tokens.dart';
import 'orbit_scene.dart';

/// The hero's 3D centrepiece: portrait inside a rotating particle sphere with
/// an orbit of technology labels.
///
/// Animates only while [active] (on screen) and motion is allowed.
class HeroOrbit extends StatefulWidget {
  const HeroOrbit({
    super.key,
    required this.size,
    required this.active,
    this.pointer,
  });

  final double size;
  final bool active;
  final ValueListenable<Offset?>? pointer;

  @override
  State<HeroOrbit> createState() => _HeroOrbitState();
}

class _HeroOrbitState extends State<HeroOrbit>
    with SingleTickerProviderStateMixin {
  late final OrbitScene _scene = OrbitScene(
    pointCount: widget.size > 380 ? 460 : 280,
    pointer: widget.pointer,
  );
  late final Ticker _ticker = createTicker(_onTick);

  /// Time accumulated before the last pause, so resuming doesn't jump.
  double _base = 0.8;
  double _sinceStart = 0;
  List<TextPainter> _labels = const [];
  PortfolioPalette? _labelPalette;
  double? _labelFontSize;

  double get _fontSize => widget.size > 380 ? 13 : 11;

  /// Lays the orbit labels out again when the palette or size class changes
  /// (theme toggle, or a window resized across the compact threshold).
  void _syncLabels() {
    final palette = context.palette;
    if (palette == _labelPalette && _fontSize == _labelFontSize) return;
    _labelPalette = palette;
    _labelFontSize = _fontSize;
    _disposeLabels();
    final style = context.text.labelMedium
        ?.copyWith(color: palette.text, fontSize: _fontSize);
    _labels = [
      for (final label in PortfolioContent.orbitLabels)
        TextPainter(
          text: TextSpan(text: label, style: style),
          textDirection: TextDirection.ltr,
        )..layout(),
    ];
  }

  void _onTick(Duration elapsed) {
    _sinceStart = elapsed.inMicroseconds / 1e6;
    _scene.tick(_base + _sinceStart);
  }

  void _syncTicker() {
    final run = widget.active && !Motion.reduced(context);
    if (run && !_ticker.isActive) {
      _ticker.start();
    } else if (!run && _ticker.isActive) {
      _base += _sinceStart;
      _sinceStart = 0;
      _ticker.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncLabels();
    _syncTicker();
  }

  @override
  void didUpdateWidget(HeroOrbit oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncLabels();
    _syncTicker();
  }

  void _disposeLabels() {
    for (final l in _labels) {
      l.dispose();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _scene.dispose();
    _disposeLabels();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final portrait = widget.size * OrbitPainter.portraitFactor;
    OrbitPainter painter(bool front) =>
        OrbitPainter(scene: _scene, front: front, palette: p, labels: _labels);

    return SizedBox.square(
      dimension: widget.size,
      child: Stack(alignment: Alignment.center, children: [
        Positioned.fill(
          child: RepaintBoundary(child: CustomPaint(painter: painter(false))),
        ),
        _Portrait(diameter: portrait),
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(child: CustomPaint(painter: painter(true))),
          ),
        ),
      ]),
    );
  }
}

class _Portrait extends StatelessWidget {
  const _Portrait({required this.diameter});
  final double diameter;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      width: diameter,
      height: diameter,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient:
            SweepGradient(colors: [p.accent, p.accent2, p.accent3, p.accent]),
        boxShadow: [
          BoxShadow(
            color: p.accent.withValues(alpha: 0.35),
            blurRadius: 60,
            spreadRadius: 4,
          ),
        ],
      ),
      child: ClipOval(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [p.surfaceRaised, p.accent.withValues(alpha: 0.35)],
            ),
          ),
          child: Image.asset(
            'assets/images/portrait.webp',
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            filterQuality: FilterQuality.medium,
            semanticLabel: 'Portrait of ${PortfolioContent.name}',
          ),
        ),
      ),
    );
  }
}
