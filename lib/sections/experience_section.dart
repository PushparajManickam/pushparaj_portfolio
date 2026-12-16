import 'package:flutter/material.dart';

import '../content/portfolio_content.dart';
import '../motion/reveal.dart';
import '../theme/tokens.dart';
import '../widgets/hover_card.dart';
import '../widgets/section_shell.dart';
import '../widgets/tags.dart';

/// Career timeline: a gradient rail with one node per role.
class ExperienceSection extends StatelessWidget {
  const ExperienceSection({super.key});

  @override
  Widget build(BuildContext context) {
    final roles = PortfolioContent.roles;
    return SectionShell(
      index: 3,
      eyebrow: 'Experience',
      title: 'Five years of shipping fintech and commerce apps.',
      intro: 'From automobile e-commerce to UPI payments and investing for '
          'one of India’s largest financial groups.',
      child: Column(children: [
        for (final (i, role) in roles.indexed)
          _TimelineEntry(role: role, isLast: i == roles.length - 1),
      ]),
    );
  }
}

class _TimelineEntry extends StatelessWidget {
  const _TimelineEntry({required this.role, required this.isLast});
  final Role role;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final compact = context.windowSize.isCompact;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: compact ? 22 : 40,
            child: Column(children: [
              const SizedBox(height: 30),
              _Node(current: role.current),
              Expanded(
                child: Container(
                  width: 2,
                  margin: const EdgeInsets.only(top: 6),
                  decoration: BoxDecoration(
                    gradient: isLast
                        ? LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [p.border, p.border.withValues(alpha: 0)],
                          )
                        : LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              p.accent.withValues(alpha: 0.6),
                              p.border,
                            ],
                          ),
                  ),
                ),
              ),
            ]),
          ),
          SizedBox(width: compact ? 10 : 16),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 24),
              child: Reveal(
                child: HoverCard(
                  maxTilt: 0.025,
                  padding: EdgeInsets.all(compact ? 20 : 28),
                  child: _RoleBody(role: role),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Node extends StatelessWidget {
  const _Node({required this.current});
  final bool current;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: current ? p.accentGradient : null,
        color: current ? null : p.background,
        border: current ? null : Border.all(color: p.accent, width: 2),
        boxShadow: current
            ? [
                BoxShadow(
                    color: p.accent.withValues(alpha: 0.6), blurRadius: 14)
              ]
            : null,
      ),
    );
  }
}

class _RoleBody extends StatelessWidget {
  const _RoleBody({required this.role});
  final Role role;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final header = [
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(role.title, style: context.text.headlineSmall),
              if (role.current) const Tag('Current', emphasis: true),
            ],
          ),
          const SizedBox(height: 4),
          Text(role.company,
              style: context.text.titleMedium?.copyWith(color: p.accent)),
        ],
      ),
      Text(role.period, style: context.text.labelMedium),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (context.windowSize.isCompact)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [header[1], const SizedBox(height: 8), header[0]],
          )
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: header[0]),
              const SizedBox(width: Space.md),
              Padding(padding: const EdgeInsets.only(top: 8), child: header[1]),
            ],
          ),
        const SizedBox(height: 6),
        Text(role.domain, style: context.text.bodySmall),
        const SizedBox(height: Space.md),
        for (final h in role.highlights)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: Icon(Icons.arrow_outward_rounded,
                      size: 16, color: p.accent),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(h, style: context.text.bodyMedium)),
              ],
            ),
          ),
        if (role.metrics.isNotEmpty) ...[
          const SizedBox(height: Space.sm),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final m in role.metrics) MetricBadge(m, compact: true),
            ],
          ),
        ],
        const SizedBox(height: Space.md),
        TagWrap(role.stack),
      ],
    );
  }
}
