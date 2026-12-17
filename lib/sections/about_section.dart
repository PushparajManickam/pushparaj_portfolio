import 'package:flutter/material.dart';

import '../brand/brand_logo.dart';
import '../content/portfolio_content.dart';
import '../motion/paint_transform.dart';
import '../motion/reveal.dart';
import '../theme/tokens.dart';
import '../widgets/hover_card.dart';
import '../widgets/section_shell.dart';

/// The story in the reader's words, beside a profile card of plain facts.
/// What I'm good at moved to [ExpertiseSection], so this stays personal.
class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    final window = context.windowSize;
    const story = Reveal(child: _Story());
    const card = Reveal(
      delay: Duration(milliseconds: 120),
      duration: Duration(milliseconds: 1300),
      builder: _ProfileCard.reveal,
      child: _ProfileCard(),
    );

    return SectionShell(
      index: 1,
      eyebrow: 'About',
      title: PortfolioContent.aboutTitle,
      child: window.isExpanded
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 6, child: story),
                const SizedBox(width: Space.xxl),
                const Expanded(flex: 5, child: card),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                story,
                const SizedBox(height: Space.xl),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: card,
                ),
              ],
            ),
    );
  }
}

class _Story extends StatelessWidget {
  const _Story();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, paragraph) in PortfolioContent.about.indexed) ...[
          if (i > 0) const SizedBox(height: Space.lg),
          if (i == 0)
            // The opening line carries the section: larger, with a lavender
            // rule beside it.
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 3,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [p.accent, p.accent.withValues(alpha: 0.05)],
                      ),
                      borderRadius: Radii.pill,
                    ),
                  ),
                  const SizedBox(width: Space.lg),
                  Expanded(
                    child: Text(
                      paragraph,
                      style: context.text.bodyLarge?.copyWith(
                        color: p.text,
                        fontSize: context.fluid(19, 23),
                        height: 1.55,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.only(left: 3 + Space.lg),
              child: Text(paragraph, style: context.text.bodyLarge),
            ),
        ],
      ],
    );
  }
}

/// A tilting card: the PM mark and name, then the facts, which slide in one
/// after another as the card is revealed.
class _ProfileCard extends StatelessWidget {
  const _ProfileCard({this.t = 1});

  /// Reveal progress, staggering the rows.
  final double t;

  static Widget reveal(BuildContext context, double t, Widget child) {
    final enter = revealSegment(t, 0, 0.5);
    return Opacity(
      opacity: enter,
      alwaysIncludeSemantics: true,
      child: PaintTransform.translate(
        offset: Offset(0, (1 - enter) * 28),
        child: _ProfileCard(t: t),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    const facts = PortfolioContent.aboutFacts;
    return HoverCard(
      padding: EdgeInsets.all(context.fluid(22, 30)),
      maxTilt: 0.05,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const BrandMark(size: 52),
            const SizedBox(width: Space.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(PortfolioContent.name,
                      style: context.text.titleLarge?.copyWith(height: 1.2)),
                  const SizedBox(height: 2),
                  Text(PortfolioContent.brandTagline,
                      style: context.text.bodySmall),
                ],
              ),
            ),
          ]),
          const SizedBox(height: Space.lg),
          Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [
                p.accent.withValues(alpha: 0.6),
                p.border.withValues(alpha: 0),
              ]),
            ),
          ),
          const SizedBox(height: Space.sm),
          for (final (i, fact) in facts.indexed)
            Builder(builder: (context) {
              final s = revealSegment(t, 0.2 + i * 0.1, 0.6 + i * 0.08);
              return Opacity(
                opacity: s,
                alwaysIncludeSemantics: true,
                child: PaintTransform.translate(
                  offset: Offset((1 - s) * 18, 0),
                  child: _FactRow(fact: fact, last: i == facts.length - 1),
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _FactRow extends StatelessWidget {
  const _FactRow({required this.fact, required this.last});
  final Fact fact;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final narrow = context.windowSize.isCompact;
    final label = Text(fact.label.toUpperCase(),
        style: context.text.labelSmall?.copyWith(color: p.accent));
    final value = Text(fact.value,
        style: context.text.bodyMedium?.copyWith(color: p.text));
    return Semantics(
      label: '${fact.label}: ${fact.value}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: last
              ? null
              : Border(
                  bottom: BorderSide(color: p.border.withValues(alpha: 0.6))),
        ),
        child: narrow
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [label, const SizedBox(height: 4), value],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  SizedBox(width: 112, child: label),
                  Expanded(child: value),
                ],
              ),
      ),
    );
  }
}
