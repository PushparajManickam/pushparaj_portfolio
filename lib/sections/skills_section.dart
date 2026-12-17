import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../content/portfolio_content.dart';
import '../motion/paint_transform.dart';
import '../motion/reveal.dart';
import '../skills/skill_sphere.dart';
import '../skills/sphere_model.dart';
import '../theme/tokens.dart';
import '../widgets/hover_card.dart';
import '../widgets/section_shell.dart';
import '../widgets/tags.dart';
import '../widgets/focus_ring.dart';

/// Core languages as large tiles, then the grouped capabilities on a
/// draggable 3D sphere beside an accessible group list. Deliberately no
/// percentage bars: they carry no information for a reviewer.
class SkillsSection extends StatelessWidget {
  const SkillsSection({super.key});

  static Widget _iconFor(String name, Color color) => switch (name) {
        'Flutter' => Icon(Icons.flutter_dash, color: color, size: 26),
        'Kotlin' || 'Java' => FaIcon(
            name == 'Java' ? FontAwesomeIcons.java : FontAwesomeIcons.android,
            color: color,
            size: 24),
        'Swift' => FaIcon(FontAwesomeIcons.swift, color: color, size: 24),
        'Firebase' =>
          Icon(Icons.local_fire_department_rounded, color: color, size: 26),
        _ => Icon(Icons.code_rounded, color: color, size: 26),
      };

  static const groupIcons = {
    'State & architecture': Icons.account_tree_outlined,
    'Platforms & UI': Icons.devices_rounded,
    'APIs & cloud': Icons.cloud_outlined,
    'Payments': Icons.payments_outlined,
    'Data & storage': Icons.storage_rounded,
    'Quality & delivery': Icons.verified_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final window = context.windowSize;
    final coreColumns = switch (window) {
      WindowSize.expanded => 6,
      WindowSize.medium => 3,
      WindowSize.compact => 2,
    };

    return SectionShell(
      index: 5,
      eyebrow: 'Skills',
      title: 'A native-aware Flutter stack.',
      intro: 'Flutter and Dart day to day, with the Android and iOS '
          'fundamentals underneath — plus the architecture, payments and '
          'delivery skills that production apps need.',
      child: Column(children: [
        ResponsiveGrid(
          columns: coreColumns,
          gap: 14,
          children: [
            for (final (i, skill) in PortfolioContent.coreSkills.indexed)
              Reveal(
                delay: Duration(milliseconds: 60 * (i % coreColumns)),
                child: HoverCard(
                  maxTilt: 0.12,
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _iconFor(skill.name, p.accent),
                      const SizedBox(height: 14),
                      Text(skill.name, style: context.text.titleLarge),
                      const SizedBox(height: 2),
                      Text(skill.note,
                          style:
                              context.text.bodySmall?.copyWith(fontSize: 13)),
                    ],
                  ),
                ),
              ),
          ],
        ),
        SizedBox(height: context.fluid(28, 48)),
        const _SkillExplorer(),
      ]),
    );
  }
}

/// The sphere and the group list, kept in step: choosing a group turns its
/// cluster to the front, and a cluster dragged to the front becomes the
/// chosen group.
class _SkillExplorer extends StatefulWidget {
  const _SkillExplorer();

  @override
  State<_SkillExplorer> createState() => _SkillExplorerState();
}

class _SkillExplorerState extends State<_SkillExplorer> {
  final _model = SphereModel(PortfolioContent.skillGroups);
  int _selected = 0;

  void _select(int g) => setState(() => _selected = g);

  @override
  Widget build(BuildContext context) {
    final window = context.windowSize;
    final sphere = Reveal(
      duration: const Duration(milliseconds: 900),
      builder: (context, t, _) => Opacity(
        opacity: t.clamp(0.0, 1.0),
        alwaysIncludeSemantics: true,
        child: PaintTransform.translate(
          offset: Offset(0, (1 - Motion.emphasized.transform(t)) * 28),
          child: AspectRatio(
            aspectRatio: 1,
            child: SkillSphere(
              model: _model,
              selected: _selected,
              onSelect: _select,
              // Only a reveal the reader watches plays the intro spin.
              intro: t > 0 && t < 1,
            ),
          ),
        ),
      ),
      child: const SizedBox.shrink(),
    );
    final panel = Reveal(
      delay: const Duration(milliseconds: 120),
      child: _GroupPanel(selected: _selected, onSelect: _select),
    );

    if (window.isExpanded) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(flex: 11, child: sphere),
          const SizedBox(width: Space.xl),
          Expanded(flex: 9, child: panel),
        ],
      );
    }
    return Column(children: [
      ConstrainedBox(
        constraints: BoxConstraints(maxWidth: window.isCompact ? 380 : 520),
        child: sphere,
      ),
      const SizedBox(height: Space.lg),
      panel,
    ]);
  }
}

/// Group buttons and the chosen group's skills, as real, selectable text.
class _GroupPanel extends StatelessWidget {
  const _GroupPanel({required this.selected, required this.onSelect});
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final groups = PortfolioContent.skillGroups.entries.toList();
    final current = groups[selected];
    final compact = context.windowSize.isCompact;

    final buttons = compact
        ? Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (i, g) in groups.indexed)
                _GroupButton(
                  label: g.key,
                  count: g.value.length,
                  icon: SkillsSection.groupIcons[g.key] ?? Icons.code_rounded,
                  selected: i == selected,
                  pill: true,
                  onTap: () => onSelect(i),
                ),
            ],
          )
        : Column(
            children: [
              for (final (i, g) in groups.indexed)
                _GroupButton(
                  label: g.key,
                  count: g.value.length,
                  icon: SkillsSection.groupIcons[g.key] ?? Icons.code_rounded,
                  selected: i == selected,
                  onTap: () => onSelect(i),
                ),
            ],
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buttons,
        const SizedBox(height: Space.lg),
        AnimatedSwitcher(
          duration: Motion.reduced(context) ? Duration.zero : Motion.medium,
          switchInCurve: Curves.easeOut,
          switchOutCurve: Curves.easeIn,
          layoutBuilder: (current, previous) => Stack(
            alignment: Alignment.topLeft,
            children: [...previous, if (current != null) current],
          ),
          child: Container(
            key: ValueKey(selected),
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(Radii.lg),
              border: Border.all(color: p.accent.withValues(alpha: 0.35)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  liveRegion: true,
                  child: Text(
                    '${current.key} · ${current.value.length} skills',
                    style: context.text.labelMedium?.copyWith(color: p.accent),
                  ),
                ),
                const SizedBox(height: Space.md),
                TagWrap(current.value),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _GroupButton extends StatelessWidget {
  const _GroupButton({
    required this.label,
    required this.count,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.pill = false,
  });

  final String label;
  final int count;
  final IconData icon;
  final bool selected;
  final bool pill;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final radius = pill ? Radii.pill : BorderRadius.circular(Radii.md);
    final fg = selected ? p.text : p.muted;
    return FocusRing(
      radius: pill ? 30 : Radii.md,
      child: _body(context, p, radius, fg),
    );
  }

  Widget _body(
      BuildContext context, PortfolioPalette p, BorderRadius radius, Color fg) {
    return Semantics(
      button: true,
      selected: selected,
      label: '$label, $count skills',
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: AnimatedContainer(
            duration: Motion.medium,
            curve: Curves.easeOut,
            padding: pill
                ? const EdgeInsets.symmetric(horizontal: 14, vertical: 9)
                : const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            margin: pill ? null : const EdgeInsets.only(bottom: 6),
            decoration: BoxDecoration(
              color: selected ? p.accent.withValues(alpha: 0.12) : null,
              borderRadius: radius,
              border: Border.all(
                color: selected
                    ? p.accent.withValues(alpha: 0.5)
                    : (pill ? p.border : Colors.transparent),
              ),
            ),
            child: Row(
              mainAxisSize: pill ? MainAxisSize.min : MainAxisSize.max,
              children: [
                Icon(icon, size: 18, color: selected ? p.accent : p.muted),
                const SizedBox(width: 12),
                if (pill)
                  Text(label,
                      style: context.text.labelLarge?.copyWith(color: fg))
                else
                  Expanded(
                    child: Text(label,
                        style: context.text.titleMedium?.copyWith(color: fg)),
                  ),
                if (!pill)
                  Text(
                    count.toString().padLeft(2, '0'),
                    style: context.text.labelMedium
                        ?.copyWith(color: selected ? p.accent : p.muted),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
