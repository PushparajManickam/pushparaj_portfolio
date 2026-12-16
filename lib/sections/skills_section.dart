import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../content/portfolio_content.dart';
import '../motion/reveal.dart';
import '../theme/tokens.dart';
import '../widgets/hover_card.dart';
import '../widgets/section_shell.dart';
import '../widgets/tags.dart';

/// Core languages as large tiles, then grouped capabilities. Deliberately no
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

  static const _groupIcons = {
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
    final groupColumns = window.isExpanded ? 3 : (window.isCompact ? 1 : 2);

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
        const SizedBox(height: 20),
        ResponsiveGrid(
          columns: groupColumns,
          equalHeight: true,
          children: [
            for (final (i, entry)
                in PortfolioContent.skillGroups.entries.indexed)
              Reveal(
                delay: Duration(milliseconds: 60 * (i % groupColumns)),
                child: HoverCard(
                  maxTilt: 0.04,
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Icon(_groupIcons[entry.key] ?? Icons.code_rounded,
                            color: p.accent, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child:
                              Text(entry.key, style: context.text.titleMedium),
                        ),
                      ]),
                      const SizedBox(height: Space.md),
                      TagWrap(entry.value),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ]),
    );
  }
}
