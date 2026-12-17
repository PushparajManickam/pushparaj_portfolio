import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../content/portfolio_content.dart';
import '../motion/reveal.dart';
import '../theme/tokens.dart';
import '../widgets/buttons.dart';
import '../widgets/hover_card.dart';
import '../widgets/project_artwork.dart';
import '../widgets/section_shell.dart';
import '../widgets/tags.dart';
import 'case_study_dialog.dart';
import '../widgets/focus_ring.dart';

/// Filterable grid of case-study cards.
class ProjectsSection extends StatefulWidget {
  const ProjectsSection({super.key});

  @override
  State<ProjectsSection> createState() => _ProjectsSectionState();
}

class _ProjectsSectionState extends State<ProjectsSection> {
  ProjectCategory? _filter;

  @override
  Widget build(BuildContext context) {
    final window = context.windowSize;
    final projects = [
      for (final p in PortfolioContent.projects)
        if (_filter == null || p.category == _filter) p,
    ];
    final columns = window.isExpanded ? 3 : (window.isCompact ? 1 : 2);

    return SectionShell(
      index: 4,
      eyebrow: 'Selected work',
      title: 'Payments at scale, and tools for developers.',
      intro: 'Case studies from fintech and commerce, plus the apps and '
          'packages I publish. Client work is described at a public level.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Reveal(
            child: Wrap(spacing: 8, runSpacing: 8, children: [
              _FilterChip(
                label: 'All',
                selected: _filter == null,
                onTap: () => setState(() => _filter = null),
              ),
              for (final c in ProjectCategory.values)
                _FilterChip(
                  label: c.label,
                  selected: _filter == c,
                  onTap: () => setState(() => _filter = c),
                ),
            ]),
          ),
          const SizedBox(height: Space.lg),
          AnimatedSize(
            duration: Motion.medium,
            curve: Motion.emphasized,
            alignment: Alignment.topCenter,
            child: AnimatedSwitcher(
              duration: Motion.medium,
              child: ResponsiveGrid(
                key: ValueKey(_filter),
                columns: columns,
                equalHeight: true,
                children: [
                  for (final (i, project) in projects.indexed)
                    Reveal(
                      delay: Duration(milliseconds: 70 * (i % columns)),
                      child: _ProjectCard(project: project),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return FocusRing(
      radius: 30,
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: Radii.pill,
            child: AnimatedContainer(
              duration: Motion.fast,
              // 15 px vertical padding gives at least a 48 px touch target.
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
              decoration: BoxDecoration(
                gradient: selected ? p.accentGradient : null,
                color: selected ? null : p.surface,
                borderRadius: Radii.pill,
                border:
                    Border.all(color: selected ? Colors.transparent : p.border),
              ),
              child: Text(
                label,
                style: context.text.labelLarge?.copyWith(
                  fontSize: 14,
                  color: selected ? p.onAccent : p.text,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({required this.project});
  final Project project;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final hasActions = project.caseStudy != null || project.links.isNotEmpty;
    return HoverCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        // In an equal-height row a card can be taller than its content. The
        // spare space goes above the actions so buttons line up across the
        // row; with unbounded height there is none and nothing moves.
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProjectArtwork(art: project.art),
              Padding(
                padding: EdgeInsets.fromLTRB(24, 24, 24, hasActions ? 0 : 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(project.context.toUpperCase(),
                        style:
                            context.text.labelSmall?.copyWith(color: p.accent)),
                    const SizedBox(height: 10),
                    Semantics(
                      header: true,
                      child: Text(project.title,
                          style: context.text.headlineSmall),
                    ),
                    const SizedBox(height: 10),
                    Text(project.summary, style: context.text.bodyMedium),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Icon(Icons.person_outline_rounded,
                              size: 16, color: p.muted),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(project.role,
                              style: context.text.bodySmall
                                  ?.copyWith(color: p.text)),
                        ),
                      ],
                    ),
                    if (project.outcomes.isNotEmpty) ...[
                      const SizedBox(height: Space.md),
                      Wrap(spacing: 8, runSpacing: 8, children: [
                        for (final m in project.outcomes)
                          MetricBadge(m, compact: true),
                      ]),
                    ],
                    const SizedBox(height: Space.md),
                    TagWrap(project.stack),
                  ],
                ),
              ),
            ],
          ),
          if (hasActions)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, Space.md, 24, 18),
              child: Wrap(
                spacing: 12,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (project.caseStudy != null)
                    OutlinedButton.icon(
                      onPressed: () => showCaseStudy(context, project,
                          from: _rectOf(context)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: p.accent,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                      ).copyWith(
                        side: FocusVisible.sideProperty(p.accent,
                            BorderSide(color: p.accent.withValues(alpha: 0.5))),
                      ),
                      icon: const Icon(Icons.menu_book_outlined, size: 18),
                      label: const Text('Read case study'),
                    ),
                  for (final link in project.links)
                    ExternalLink(
                      url: link.url,
                      builder: (context, open) => TextButton.icon(
                        onPressed: open,
                        style: TextButton.styleFrom(
                            foregroundColor: p.accent,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 4, vertical: 12)),
                        icon: _linkIcon(link.label),
                        label: Text('${link.label}  ↗'),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// The card's rect on screen, for the case study to grow out of.
  static Rect? _rectOf(BuildContext context) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  Widget _linkIcon(String label) => FaIcon(
        switch (label) {
          'Google Play' => FontAwesomeIcons.googlePlay,
          'Source' => FontAwesomeIcons.github,
          _ => FontAwesomeIcons.cube,
        },
        size: 15,
      );
}
