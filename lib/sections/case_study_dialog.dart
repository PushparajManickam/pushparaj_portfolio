import 'package:flutter/material.dart';

import '../content/portfolio_content.dart';
import '../theme/tokens.dart';
import '../widgets/tags.dart';

/// Opens the long-form case study for [project]. Closes with Esc, the close
/// button or a tap on the barrier.
Future<void> showCaseStudy(BuildContext context, Project project) {
  final reduced = Motion.reduced(context);
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close case study',
    barrierColor: Colors.black.withValues(alpha: 0.55),
    transitionDuration: reduced ? Duration.zero : Motion.medium,
    pageBuilder: (context, _, __) => _CaseStudyDialog(project: project),
    transitionBuilder: (context, animation, _, child) {
      final curved =
          CurvedAnimation(parent: animation, curve: Motion.emphasized);
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween(begin: 0.96, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class _CaseStudyDialog extends StatelessWidget {
  const _CaseStudyDialog({required this.project});
  final Project project;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final study = project.caseStudy!;
    final compact = context.windowSize.isCompact;

    Widget heading(String text) => Padding(
          padding: const EdgeInsets.only(top: Space.xl, bottom: Space.sm),
          child: Semantics(
            header: true,
            child: Text(
              text.toUpperCase(),
              style: context.text.labelMedium?.copyWith(color: p.accent),
            ),
          ),
        );

    return Center(
      child: Padding(
        padding: EdgeInsets.all(compact ? 12 : 32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Material(
            color: p.surface,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Radii.lg + 4),
              side: BorderSide(color: p.border),
            ),
            child: Semantics(
              scopesRoute: true,
              namesRoute: true,
              explicitChildNodes: true,
              label: '${project.title} case study',
              child: SelectionArea(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(compact ? 24 : 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'CASE STUDY · ${project.context.toUpperCase()}',
                                  style: context.text.labelSmall
                                      ?.copyWith(color: p.accent),
                                ),
                                const SizedBox(height: Space.sm),
                                Semantics(
                                  header: true,
                                  child: Text(
                                    project.title,
                                    style: context.text.headlineLarge?.copyWith(
                                        fontSize: context.fluid(28, 40)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Close case study',
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: Space.md),
                      Text(project.summary, style: context.text.bodyLarge),
                      if (project.outcomes.isNotEmpty) ...[
                        const SizedBox(height: Space.lg),
                        Wrap(spacing: 10, runSpacing: 10, children: [
                          for (final m in project.outcomes) MetricBadge(m),
                        ]),
                      ],
                      heading('The challenge'),
                      Text(
                        study.challenge,
                        style: context.text.bodyLarge?.copyWith(color: p.text),
                      ),
                      heading('What I did'),
                      for (final step in study.approach) _Bullet(step),
                      if (study.decisions.isNotEmpty) ...[
                        heading('Key decisions'),
                        for (final d in study.decisions) _Bullet(d),
                      ],
                      heading('Outcome'),
                      Text(study.outcome, style: context.text.bodyLarge),
                      if (study.recognition != null) ...[
                        const SizedBox(height: Space.md),
                        Container(
                          padding: const EdgeInsets.all(Space.md),
                          decoration: BoxDecoration(
                            color: p.accent.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(Radii.md),
                            border: Border.all(
                                color: p.accent.withValues(alpha: 0.25)),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.emoji_events_outlined,
                                  color: p.accent, size: 20),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  study.recognition!,
                                  style: context.text.bodyMedium
                                      ?.copyWith(color: p.text),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      heading('Stack'),
                      TagWrap(project.stack),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Icon(Icons.arrow_outward_rounded,
                  size: 16, color: context.palette.accent),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(text, style: context.text.bodyMedium)),
          ],
        ),
      );
}
