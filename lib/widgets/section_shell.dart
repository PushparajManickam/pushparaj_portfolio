import 'package:flutter/material.dart';

import '../motion/paint_transform.dart';
import '../motion/reveal.dart';
import '../theme/tokens.dart';

/// Max content width, shared by the nav bar and all sections.
const double kContentMaxWidth = 1200;

/// Centres [child] and applies the page gutters.
class ContentWidth extends StatelessWidget {
  const ContentWidth({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: kContentMaxWidth),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: context.windowSize.isCompact ? 20 : 40,
            ),
            child: child,
          ),
        ),
      );
}

/// Standard section: mono eyebrow ("02 — Experience"), display title, optional
/// intro, then [child]. The heading block reveals on scroll.
class SectionShell extends StatelessWidget {
  const SectionShell({
    super.key,
    required this.index,
    required this.eyebrow,
    required this.title,
    required this.child,
    this.intro,
  });

  final int index;
  final String eyebrow;
  final String title;
  final String? intro;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ContentWidth(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: context.fluid(64, 112)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionHeading(
              eyebrow: Text(
                '${index.toString().padLeft(2, '0')} — ${eyebrow.toUpperCase()}',
                style: context.text.labelMedium?.copyWith(color: p.accent),
              ),
              title: Semantics(
                header: true,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 820),
                  child: Text(
                    title,
                    style: context.text.headlineLarge
                        ?.copyWith(fontSize: context.fluid(32, 46)),
                  ),
                ),
              ),
              intro: intro == null
                  ? null
                  : ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 680),
                      child: Text(intro!, style: context.text.bodyLarge),
                    ),
            ),
            SizedBox(height: context.fluid(32, 48)),
            child,
          ],
        ),
      ),
    );
  }
}

/// Section heading choreography: the eyebrow fades in, its accent line draws
/// itself, the title rises out of a mask and the intro follows.
class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.eyebrow,
    required this.title,
    this.intro,
  });

  final Widget eyebrow;
  final Widget title;
  final Widget? intro;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Reveal(
      duration: const Duration(milliseconds: 1100),
      builder: (context, t, _) {
        final eyebrowT = revealSegment(t, 0, 0.45);
        final lineT = revealSegment(t, 0.1, 0.7);
        final titleT = revealSegment(t, 0.12, 0.8);
        final introT = revealSegment(t, 0.35, 1);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Opacity(
                  opacity: eyebrowT,
                  alwaysIncludeSemantics: true,
                  child: eyebrow),
              const SizedBox(width: Space.md),
              CustomPaint(
                size: const Size(48, 1),
                painter: _DrawnLinePainter(lineT, p.accentGradient),
              ),
            ]),
            const SizedBox(height: Space.md),
            MaskReveal(t: titleT, child: title),
            if (intro != null) ...[
              const SizedBox(height: Space.md),
              Opacity(
                opacity: introT,
                alwaysIncludeSemantics: true,
                child: PaintTransform.translate(
                  offset: Offset(0, (1 - introT) * 14),
                  child: intro,
                ),
              ),
            ],
          ],
        );
      },
      child: const SizedBox.shrink(),
    );
  }
}

/// A gradient hairline drawn from its left end to [t] of its length.
class _DrawnLinePainter extends CustomPainter {
  _DrawnLinePainter(this.t, this.gradient);
  final double t;
  final Gradient gradient;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0) return;
    final full = Offset.zero & size;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width * t, size.height),
      Paint()..shader = gradient.createShader(full),
    );
  }

  @override
  bool shouldRepaint(_DrawnLinePainter old) =>
      old.t != t || old.gradient != gradient;
}

/// Lays out [children] in an even grid of [columns], wrapping rows.
class ResponsiveGrid extends StatelessWidget {
  const ResponsiveGrid({
    super.key,
    required this.columns,
    required this.children,
    this.gap = 20,
    this.equalHeight = false,
  });

  final int columns;
  final double gap;
  final List<Widget> children;

  /// Stretch every card in a row to the tallest one. Children must support
  /// intrinsic sizing (no LayoutBuilder inside).
  final bool equalHeight;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          if (equalHeight && columns > 1) {
            return Column(children: [
              for (var start = 0; start < children.length; start += columns)
                Padding(
                  padding: EdgeInsets.only(top: start == 0 ? 0 : gap),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i = start; i < start + columns; i++) ...[
                          if (i > start) SizedBox(width: gap),
                          Expanded(
                            child: i < children.length
                                ? children[i]
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
            ]);
          }
          final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (final child in children)
                SizedBox(width: width.floorToDouble(), child: child),
            ],
          );
        },
      );
}
