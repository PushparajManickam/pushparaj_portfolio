import 'package:flutter/material.dart';

import '../content/portfolio_content.dart';
import '../theme/tokens.dart';
import 'brand_mark.dart';

/// The PM monogram as a widget.
///
/// With [intro], the stroke draws itself on once after the first frame —
/// continuing the draw-on the HTML loader starts — and replays briefly on
/// hover. Reduced motion always shows the finished mark. Decorative unless
/// [semanticLabel] is given.
class BrandMark extends StatefulWidget {
  const BrandMark({
    super.key,
    this.size = 36,
    this.tone,
    this.tile = true,
    this.intro = false,
    this.semanticLabel,
  });

  final double size;

  /// Defaults to the variant for the current theme.
  final BrandTone? tone;
  final bool tile;
  final bool intro;
  final String? semanticLabel;

  @override
  State<BrandMark> createState() => _BrandMarkState();
}

class _BrandMarkState extends State<BrandMark>
    with SingleTickerProviderStateMixin {
  static const _introLength = Duration(milliseconds: 1300);
  static const _replayLength = Duration(milliseconds: 800);

  /// The intro waits for the loader to fade (first ~23 %), then draws.
  static const _introCurve = Interval(0.23, 1, curve: Motion.emphasized);

  late final AnimationController _draw = AnimationController(
    vsync: this,
    duration: _introLength,
    value: widget.intro ? 0 : 1,
  )..addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _inIntro = false;
        _draw.duration = _replayLength;
      }
    });
  bool _inIntro = true;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reduced(context)) {
      _draw.value = 1;
    } else if (widget.intro && !_started) {
      _started = true;
      _draw.forward();
    }
  }

  void _replay() {
    if (!widget.intro || _draw.isAnimating || Motion.reduced(context)) return;
    _draw.forward(from: 0);
  }

  @override
  void dispose() {
    _draw.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tone = widget.tone ?? BrandTone.of(context);
    final mark = AnimatedBuilder(
      animation: _draw,
      builder: (context, _) {
        final t = _inIntro
            ? _introCurve.transform(_draw.value)
            : Motion.emphasized.transform(_draw.value);
        return CustomPaint(
          size: Size.square(widget.size),
          painter: BrandMarkPainter(
            tone: tone,
            tile: widget.tile,
            progress: t,
            geometry:
                widget.size < 28 ? BrandGeometry.pmBold : BrandGeometry.pm,
          ),
        );
      },
    );
    final semantic = widget.semanticLabel == null
        ? ExcludeSemantics(child: mark)
        : Semantics(image: true, label: widget.semanticLabel, child: mark);
    return widget.intro
        ? MouseRegion(onEnter: (_) => _replay(), child: semantic)
        : semantic;
  }
}

/// Mark plus wordmark: the primary logo.
class BrandLockup extends StatelessWidget {
  const BrandLockup({
    super.key,
    this.markSize = 56,
    this.tone,
    this.tagline = PortfolioContent.brandTagline,
  });

  final double markSize;
  final BrandTone? tone;

  /// Small mono line under the name; null hides it.
  final String? tagline;

  @override
  Widget build(BuildContext context) {
    final t = tone ?? BrandTone.of(context);
    // Explicit palette, not the theme's: the lockup is also rendered outside
    // the app (icon export), where there is no portfolio theme.
    final p =
        t == BrandTone.onDark ? PortfolioPalette.dark : PortfolioPalette.light;
    return Semantics(
      label: PortfolioContent.name,
      container: true,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          BrandMark(size: markSize, tone: t),
          SizedBox(width: markSize * 0.32),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                PortfolioContent.name,
                style: TextStyle(
                  fontFamily: Fonts.display,
                  fontWeight: FontWeight.w700,
                  fontSize: markSize * 0.42,
                  height: 1.1,
                  letterSpacing: -markSize * 0.008,
                  color: p.text,
                ),
              ),
              if (tagline != null) ...[
                SizedBox(height: markSize * 0.08),
                Text(
                  tagline!.toUpperCase(),
                  style: TextStyle(
                    fontFamily: Fonts.mono,
                    fontWeight: FontWeight.w500,
                    fontSize: markSize * 0.17,
                    letterSpacing: markSize * 0.02,
                    color: p.accent,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
