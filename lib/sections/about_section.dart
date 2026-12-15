import 'package:flutter/material.dart';

import '../content/portfolio_content.dart';
import '../motion/reveal.dart';
import '../theme/tokens.dart';
import '../widgets/hover_card.dart';
import '../widgets/section_shell.dart';

class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  static const _icons = [
    Icons.account_tree_outlined,
    Icons.currency_rupee_rounded,
    Icons.rocket_launch_outlined,
    Icons.verified_user_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    final window = context.windowSize;
    final story = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, paragraph) in PortfolioContent.about.indexed) ...[
          if (i > 0) const SizedBox(height: Space.md),
          Text(
            paragraph,
            style: i == 0
                ? context.text.bodyLarge?.copyWith(
                    color: context.palette.text,
                    fontSize: context.fluid(18, 20))
                : context.text.bodyLarge,
          ),
        ],
      ],
    );

    final pillars = ResponsiveGrid(
      columns: window.isCompact ? 1 : 2,
      gap: 16,
      children: [
        for (final (i, pillar) in PortfolioContent.pillars.indexed)
          Reveal(
            delay: Duration(milliseconds: 80 * i),
            child: HoverCard(
              padding: const EdgeInsets.all(22),
              child:
                  _PillarCard(pillar: pillar, icon: _icons[i % _icons.length]),
            ),
          ),
      ],
    );

    return SectionShell(
      index: 1,
      eyebrow: 'About',
      title: PortfolioContent.aboutTitle,
      child: window.isExpanded
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 4, child: Reveal(child: story)),
                const SizedBox(width: Space.xxl),
                Expanded(flex: 6, child: pillars),
              ],
            )
          : Column(children: [
              Reveal(child: story),
              const SizedBox(height: Space.xl),
              pillars,
            ]),
    );
  }
}

class _PillarCard extends StatelessWidget {
  const _PillarCard({required this.pillar, required this.icon});
  final Pillar pillar;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            gradient: p.accentGradient,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: p.onAccent, size: 22),
        ),
        const SizedBox(height: Space.md),
        Text(pillar.title, style: context.text.titleLarge),
        const SizedBox(height: Space.sm),
        Text(pillar.body, style: context.text.bodyMedium),
      ],
    );
  }
}
