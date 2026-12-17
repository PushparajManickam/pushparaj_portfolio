import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../content/portfolio_content.dart';
import '../theme/tokens.dart';
import '../widgets/project_artwork.dart';
import '../widgets/tags.dart';

/// Where the case-study panel sits on a screen of [size]: centred, at most
/// 760 wide, filling the height with a margin. Fixed, so the opening
/// transition knows exactly where it is going.
Rect caseStudyPanelRect(Size size) {
  final margin = size.width < 600 ? 12.0 : 32.0;
  final width = math.min(760.0, size.width - margin * 2);
  return Rect.fromLTWH(
      (size.width - width) / 2, margin, width, size.height - margin * 2);
}

/// Opens the long-form case study for [project]. Closes with Esc, the close
/// button or a tap on the barrier.
///
/// Given the card's on-screen rect [from], the panel grows out of the card
/// — its artwork travelling with it to the panel's header — and shrinks
/// back into it on close. Without it, or under reduced motion, it fades.
Future<void> showCaseStudy(BuildContext context, Project project,
    {Rect? from}) {
  final reduced = Motion.reduced(context);
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close case study',
    barrierColor: Colors.black.withValues(alpha: 0.55),
    transitionDuration: reduced
        ? Duration.zero
        : (from == null ? Motion.medium : const Duration(milliseconds: 560)),
    pageBuilder: (context, _, __) => _CaseStudyDialog(project: project),
    transitionBuilder: (context, animation, _, child) {
      if (from != null) {
        return _GrowFromCard(
          animation: animation,
          from: from,
          art: project.art,
          child: child,
        );
      }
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

/// A container transform: a surface carrying the project's artwork moves
/// and grows from the card's rect to the panel's, then the panel's content
/// fades in inside it. Reversed on close.
class _GrowFromCard extends StatelessWidget {
  const _GrowFromCard({
    required this.animation,
    required this.from,
    required this.art,
    required this.child,
  });

  final Animation<double> animation;
  final Rect from;
  final ProjectArt art;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final to = caseStudyPanelRect(MediaQuery.sizeOf(context));
    final move = CurvedAnimation(
      parent: animation,
      curve: Curves.easeInOutCubicEmphasized,
      reverseCurve: Curves.easeInOutCubic,
    );
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final t = move.value;
        final rect = Rect.lerp(from, to, t)!;
        final radius = BorderRadius.circular(Radii.lg + 4 * t);
        final content = const Interval(0.45, 1, curve: Curves.easeOut)
            .transform(animation.value);
        // The surface's body fades in as it leaves the card, so the first
        // frame is the card's own art rather than a blank slab over its text.
        final body = const Interval(0, 0.3).transform(animation.value);
        return Stack(children: [
          Positioned.fromRect(
            rect: rect,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: p.surface.withValues(alpha: body),
                borderRadius: radius,
                border: Border.all(
                    color: p.border.withValues(alpha: p.border.a * body)),
                boxShadow: [
                  BoxShadow(
                    color: p.accent.withValues(alpha: 0.18 * t),
                    blurRadius: 60,
                    offset: const Offset(0, 24),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: radius,
                child: OverflowBox(
                  alignment: Alignment.topCenter,
                  minHeight: 0,
                  maxHeight: double.infinity,
                  child: ProjectArtwork(
                    art: art,
                    height: ui.lerpDouble(150, _CaseStudyDialog.artHeight, t)!,
                  ),
                ),
              ),
            ),
          ),
          if (content > 0)
            Positioned.fill(
              child: ClipPath(
                clipper: _RRectClipper(rect, radius),
                child: Opacity(opacity: content, child: child),
              ),
            ),
        ]);
      },
      child: child,
    );
  }
}

class _RRectClipper extends CustomClipper<Path> {
  _RRectClipper(this.rect, this.radius);
  final Rect rect;
  final BorderRadius radius;

  @override
  Path getClip(Size size) => Path()..addRRect(radius.toRRect(rect));

  @override
  bool shouldReclip(_RRectClipper old) =>
      old.rect != rect || old.radius != radius;
}

class _CaseStudyDialog extends StatefulWidget {
  const _CaseStudyDialog({required this.project});
  final Project project;

  static const artHeight = 220.0;

  @override
  State<_CaseStudyDialog> createState() => _CaseStudyDialogState();
}

class _CaseStudyDialogState extends State<_CaseStudyDialog> {
  final _scroll = ScrollController();

  /// Kept out of Tab order, like the page's (see PortfolioPage).
  final _selectionFocus = FocusNode(skipTraversal: true);

  @override
  void dispose() {
    _scroll.dispose();
    _selectionFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final project = widget.project;
    final study = project.caseStudy!;
    final compact = context.windowSize.isCompact;
    final rect = caseStudyPanelRect(MediaQuery.sizeOf(context));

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

    return Stack(children: [
      Positioned.fromRect(
        rect: rect,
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
            child: Stack(children: [
              SelectionArea(
                focusNode: _selectionFocus,
                child: SingleChildScrollView(
                  controller: _scroll,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ProjectArtwork(
                          art: project.art, height: _CaseStudyDialog.artHeight),
                      Padding(
                        padding: EdgeInsets.fromLTRB(compact ? 24 : 40,
                            compact ? 22 : 32, compact ? 24 : 40, 40),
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
                                style: context.text.headlineLarge
                                    ?.copyWith(fontSize: context.fluid(28, 40)),
                              ),
                            ),
                            const SizedBox(height: Space.md),
                            Text(project.summary,
                                style: context.text.bodyLarge),
                            if (project.outcomes.isNotEmpty) ...[
                              const SizedBox(height: Space.lg),
                              Wrap(spacing: 10, runSpacing: 10, children: [
                                for (final m in project.outcomes)
                                  MetricBadge(m),
                              ]),
                            ],
                            heading('The challenge'),
                            Text(
                              study.challenge,
                              style: context.text.bodyLarge
                                  ?.copyWith(color: p.text),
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
                    ],
                  ),
                ),
              ),
              // Reading progress along the top edge.
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 3,
                child: ListenableBuilder(
                  listenable: _scroll,
                  builder: (context, _) {
                    final pos = _scroll.hasClients ? _scroll.position : null;
                    final f = pos == null ||
                            !pos.hasContentDimensions ||
                            pos.maxScrollExtent <= 0
                        ? 0.0
                        : (pos.pixels / pos.maxScrollExtent).clamp(0.0, 1.0);
                    return Align(
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        key: const ValueKey('reading-progress'),
                        widthFactor: f,
                        child: DecoratedBox(
                          decoration: BoxDecoration(gradient: p.accentGradient),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: Material(
                  color: p.surface.withValues(alpha: 0.85),
                  shape: CircleBorder(side: BorderSide(color: p.border)),
                  child: IconButton(
                    tooltip: 'Close case study',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ),
              ),
            ]),
          ),
        ),
      ),
    ]);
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
