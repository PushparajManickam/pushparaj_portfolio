import 'package:flutter/material.dart';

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
            Reveal(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Text(
                      '${index.toString().padLeft(2, '0')} — ${eyebrow.toUpperCase()}',
                      style:
                          context.text.labelMedium?.copyWith(color: p.accent),
                    ),
                    const SizedBox(width: Space.md),
                    Container(
                      width: 48,
                      height: 1,
                      decoration: BoxDecoration(gradient: p.accentGradient),
                    ),
                  ]),
                  const SizedBox(height: Space.md),
                  Semantics(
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
                  if (intro != null) ...[
                    const SizedBox(height: Space.md),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 680),
                      child: Text(intro!, style: context.text.bodyLarge),
                    ),
                  ],
                ],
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
