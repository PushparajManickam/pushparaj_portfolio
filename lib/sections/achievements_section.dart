import 'package:flutter/material.dart';

import '../content/portfolio_content.dart';
import '../motion/reveal.dart';
import '../theme/tokens.dart';
import '../widgets/buttons.dart';
import '../widgets/hover_card.dart';
import '../widgets/section_shell.dart';

/// Awards, education and (when provided) certifications.
class AchievementsSection extends StatelessWidget {
  const AchievementsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final window = context.windowSize;
    final edu = PortfolioContent.education;
    final cards = <Widget>[
      for (final award in PortfolioContent.awards)
        _AchievementCard(
          icon: Icons.emoji_events_outlined,
          kicker: '${award.issuer} · ${award.date}',
          title: award.title,
          body: award.description,
        ),
      _AchievementCard(
        icon: Icons.school_outlined,
        kicker: '${edu.school} · ${edu.years}',
        title: edu.degree,
      ),
      for (final cert in PortfolioContent.certifications)
        _AchievementCard(
          icon: Icons.workspace_premium_outlined,
          kicker: '${cert.issuer} · ${cert.year}',
          title: cert.title,
          url: cert.url,
        ),
    ];

    final columns = window.isExpanded ? 3 : (window.isCompact ? 1 : 2);
    return SectionShell(
      index: 6,
      eyebrow: 'Recognition',
      title: 'Awards, education and credentials.',
      child: ResponsiveGrid(
        columns: columns,
        equalHeight: true,
        children: [
          for (final (i, card) in cards.indexed)
            Reveal(
              delay: Duration(milliseconds: 70 * (i % columns)),
              child: card,
            ),
        ],
      ),
    );
  }
}

class _AchievementCard extends StatelessWidget {
  const _AchievementCard({
    required this.icon,
    required this.kicker,
    required this.title,
    this.body,
    this.url,
  });

  final IconData icon;
  final String kicker;
  final String title;
  final String? body;
  final String? url;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return HoverCard(
      maxTilt: 0.05,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: p.accent.withValues(alpha: 0.12),
              border: Border.all(color: p.accent.withValues(alpha: 0.35)),
            ),
            child: Icon(icon, color: p.accent, size: 22),
          ),
          const SizedBox(height: Space.md),
          Text(kicker.toUpperCase(),
              style: context.text.labelSmall?.copyWith(color: p.accent)),
          const SizedBox(height: 8),
          Text(title, style: context.text.headlineSmall),
          if (body != null) ...[
            const SizedBox(height: 10),
            Text(body!, style: context.text.bodyMedium),
          ],
          if (url != null)
            ExternalLink(
              url: url!,
              builder: (context, open) => TextButton(
                onPressed: open,
                child: const Text('Verify credential  ↗'),
              ),
            ),
        ],
      ),
    );
  }
}
