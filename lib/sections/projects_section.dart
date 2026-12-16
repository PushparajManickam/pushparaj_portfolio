import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../content/portfolio_content.dart';
import '../motion/reveal.dart';
import '../theme/tokens.dart';
import '../widgets/buttons.dart';
import '../widgets/hover_card.dart';
import '../widgets/section_shell.dart';
import '../widgets/tags.dart';
import 'case_study_dialog.dart';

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
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: Radii.pill,
          child: AnimatedContainer(
            duration: Motion.fast,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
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
              _ProjectArtwork(art: project.art),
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
                      onPressed: () => showCaseStudy(context, project),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: p.accent,
                        side:
                            BorderSide(color: p.accent.withValues(alpha: 0.5)),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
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

  Widget _linkIcon(String label) => FaIcon(
        switch (label) {
          'Google Play' => FontAwesomeIcons.googlePlay,
          'Source' => FontAwesomeIcons.github,
          _ => FontAwesomeIcons.cube,
        },
        size: 15,
      );
}

/// Generated header art per project: gradient field, dot pattern and a glyph
/// inside a stylised device or tile.
class _ProjectArtwork extends StatelessWidget {
  const _ProjectArtwork({required this.art});
  final ProjectArt art;

  static const _icons = {
    ProjectArt.invest: Icons.candlestick_chart_rounded,
    ProjectArt.autopay: Icons.autorenew_rounded,
    ProjectArt.wallet: Icons.account_balance_wallet_rounded,
    ProjectArt.car: Icons.directions_car_filled_rounded,
    ProjectArt.phone: Icons.phone_android_rounded,
    ProjectArt.widgets: Icons.widgets_rounded,
    ProjectArt.web: Icons.language_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final hue = [p.accent, p.accent3, p.accent2][art.index % 3];
    return ExcludeSemantics(
      child: SizedBox(
        height: 150,
        width: double.infinity,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                hue.withValues(alpha: 0.28),
                p.surfaceRaised,
              ],
            ),
          ),
          child: CustomPaint(
            painter: _ArtPainter(seed: art.index, color: hue, line: p.border),
            child: Center(
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: p.surface.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: hue.withValues(alpha: 0.5)),
                  boxShadow: [
                    BoxShadow(
                        color: hue.withValues(alpha: 0.35), blurRadius: 30),
                  ],
                ),
                child: Icon(_icons[art], size: 30, color: hue),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ArtPainter extends CustomPainter {
  _ArtPainter({required this.seed, required this.color, required this.line});
  final int seed;
  final Color color;
  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(seed * 7919);
    // Concentric rings behind the glyph.
    final c = size.center(Offset.zero);
    for (var i = 1; i <= 4; i++) {
      canvas.drawCircle(
        c,
        30.0 + i * 26,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = color.withValues(alpha: 0.22 - i * 0.04),
      );
    }
    // A few "nodes" on the rings, deterministic per project.
    for (var i = 0; i < 6; i++) {
      final ring = 30.0 + (1 + rnd.nextInt(4)) * 26;
      final a = rnd.nextDouble() * math.pi * 2;
      canvas.drawCircle(
        c + Offset(math.cos(a) * ring, math.sin(a) * ring),
        2.5,
        Paint()..color = color.withValues(alpha: 0.7),
      );
    }
  }

  @override
  bool shouldRepaint(_ArtPainter old) =>
      old.seed != seed || old.color != color || old.line != line;
}
