import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../brand/brand_logo.dart';
import '../content/portfolio_content.dart';
import '../hero/floating_shapes.dart';
import '../hero/polyhedron.dart';
import '../hero/solid_renderer.dart';
import '../motion/magnetic.dart';
import '../motion/reveal.dart';
import '../theme/tokens.dart';
import '../widgets/buttons.dart';
import '../widgets/section_shell.dart';

/// Recruiter-focused call to action with email, copy-email, résumé and
/// profiles.
///
/// The panel answers the pointer: its glow follows the mouse, a lit crystal
/// leans toward it on wide screens and the main buttons are magnetic. All
/// of it is driven by hover events, so nothing ticks while the reader
/// rests, and none of it runs under reduced motion.
class ContactSection extends StatefulWidget {
  const ContactSection({super.key});

  /// Where the glow rests when no pointer is over the panel.
  static const restGlow = Alignment(-0.9, -1);

  @override
  State<ContactSection> createState() => _ContactSectionState();
}

class _ContactSectionState extends State<ContactSection> {
  /// The pointer over the panel in alignment space (-1..1), or null.
  final _pointer = ValueNotifier<Alignment?>(null);
  final _panelKey = GlobalKey();

  @override
  void dispose() {
    _pointer.dispose();
    super.dispose();
  }

  Future<void> _copyEmail(BuildContext context) async {
    await Clipboard.setData(const ClipboardData(text: PortfolioContent.email));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Email address copied')));
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final compact = context.windowSize.isCompact;
    final wide = context.windowSize == WindowSize.expanded;
    final reduced = Motion.reduced(context);

    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('07 — CONTACT',
            style: context.text.labelMedium?.copyWith(color: p.accent)),
        const SizedBox(height: Space.md),
        Semantics(
          header: true,
          child: Text(
            PortfolioContent.contactTitle,
            style: context.text.displayMedium
                ?.copyWith(fontSize: context.fluid(34, 60)),
          ),
        ),
        const SizedBox(height: Space.md),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child:
              Text(PortfolioContent.contactBody, style: context.text.bodyLarge),
        ),
        const SizedBox(height: Space.lg),
        const _Details(),
        const SizedBox(height: Space.xl),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Magnetic(
              reach: 10,
              child: ExternalLink(
                url: 'mailto:${PortfolioContent.email}',
                builder: (context, open) => GradientButton(
                  label: 'Email me',
                  icon: Icons.north_east_rounded,
                  onPressed: open,
                ),
              ),
            ),
            Magnetic(
              child: OutlinedButton.icon(
                onPressed: () => _copyEmail(context),
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: Text(compact ? 'Copy email' : PortfolioContent.email),
              ),
            ),
            Magnetic(
              child: ExternalLink(
                url: PortfolioContent.resume,
                builder: (context, open) => OutlinedButton.icon(
                  onPressed: open,
                  icon: const Icon(Icons.description_outlined, size: 18),
                  label: const Text('Résumé (PDF)'),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: Space.lg),
        Wrap(spacing: 4, children: [
          for (final (label, url, icon) in [
            (
              'LinkedIn',
              PortfolioContent.linkedin,
              FontAwesomeIcons.linkedinIn
            ),
            ('GitHub', PortfolioContent.github, FontAwesomeIcons.github),
          ])
            Magnetic(
              strength: 0.3,
              reach: 6,
              child: ExternalLink(
                url: url,
                builder: (context, open) => TextButton.icon(
                  onPressed: open,
                  icon: FaIcon(icon, size: 16),
                  label: Text(label),
                ),
              ),
            ),
        ]),
      ],
    );

    // Eases toward the pointer, and back to rest when it leaves.
    Widget follow(
            Widget Function(BuildContext, Alignment, Alignment) builder) =>
        ValueListenableBuilder<Alignment?>(
          valueListenable: _pointer,
          builder: (context, pointer, _) => TweenAnimationBuilder<Alignment>(
            tween: AlignmentTween(end: pointer ?? ContactSection.restGlow),
            duration: pointer == null ? Motion.slow : Motion.medium,
            curve: Curves.easeOutCubic,
            builder: (context, glow, _) =>
                builder(context, glow, pointer ?? Alignment.center),
          ),
        );

    final panel = ClipRRect(
      key: _panelKey,
      borderRadius: BorderRadius.circular(Radii.lg + 5),
      child: Stack(children: [
        Positioned.fill(
          child: follow((context, glow, _) => DecoratedBox(
                decoration: BoxDecoration(
                  color: p.surface,
                  gradient: RadialGradient(
                    center: glow,
                    radius: 1.2,
                    colors: [
                      Color.alphaBlend(
                          p.accent.withValues(alpha: 0.18), p.surface),
                      Color.alphaBlend(
                          p.accent3.withValues(alpha: 0.05), p.surface),
                      p.surface,
                    ],
                    stops: const [0, 0.45, 1],
                  ),
                ),
              )),
        ),
        Padding(
          padding: EdgeInsets.all(compact ? 24 : 56),
          child: wide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(child: copy),
                    const SizedBox(width: Space.xl),
                    follow((context, glow, _) {
                      // The crystal leans the way the glow has travelled.
                      final lean = Offset(
                        glow.x - ContactSection.restGlow.x,
                        glow.y - ContactSection.restGlow.y,
                      );
                      return ContactCrystal(lean: lean);
                    }),
                  ],
                )
              : copy,
        ),
      ]),
    );

    return ContentWidth(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: context.fluid(64, 112)),
        child: Reveal(
          child: Container(
            width: double.infinity,
            // Gradient hairline border around the panel.
            padding: const EdgeInsets.all(1.2),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Radii.lg + 6),
              gradient: LinearGradient(
                colors: [p.accent, p.accent3, p.accent2],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: reduced
                ? panel
                : MouseRegion(
                    onHover: (e) {
                      final box = _panelKey.currentContext?.findRenderObject();
                      if (box is! RenderBox || !box.hasSize) return;
                      _pointer.value = _alignmentOf(e.localPosition, box.size);
                    },
                    onExit: (_) => _pointer.value = null,
                    child: panel,
                  ),
          ),
        ),
      ),
    );
  }

  /// [local] within [size] as an alignment, quantised so hover events
  /// that barely move do not restart the easing.
  static Alignment _alignmentOf(Offset local, Size size) {
    double q(double v) => (v * 40).roundToDouble() / 40;
    return Alignment(
      q((local.dx / size.width * 2 - 1).clamp(-1.0, 1.0)),
      q((local.dy / size.height * 2 - 1).clamp(-1.0, 1.0)),
    );
  }
}

/// Where and when: location and availability, as quiet chips.
class _Details extends StatelessWidget {
  const _Details();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    Widget chip(IconData icon, String text, {bool live = false}) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: p.surfaceRaised.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: p.border),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (live)
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: p.success,
                  boxShadow: [
                    BoxShadow(
                        color: p.success.withValues(alpha: 0.5), blurRadius: 8),
                  ],
                ),
              )
            else
              Icon(icon, size: 16, color: p.accent),
            const SizedBox(width: 8),
            Flexible(
              child: Text(text,
                  style: context.text.bodySmall?.copyWith(color: p.text)),
            ),
          ]),
        );
    return Wrap(spacing: 8, runSpacing: 8, children: [
      chip(Icons.place_outlined, PortfolioContent.location),
      if (PortfolioContent.availability case final a?)
        chip(Icons.circle, a, live: true),
    ]);
  }
}

/// The contact panel's lit crystal. Rests at a fixed pose and leans by
/// [lean] (alignment units the glow has moved from its rest).
class ContactCrystal extends StatelessWidget {
  const ContactCrystal({super.key, required this.lean, this.size = 270});

  final Offset lean;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                p.accent.withValues(alpha: dark ? 0.22 : 0.18),
                p.accent.withValues(alpha: 0),
              ],
            ),
          ),
          child: CustomPaint(
            painter: _CrystalPainter(
              lean: lean,
              style: FloatingShapesPainter.solidStyle(dark),
            ),
          ),
        ),
      ),
    );
  }
}

class _CrystalPainter extends CustomPainter {
  _CrystalPainter({required this.lean, required this.style});
  final Offset lean;
  final SolidStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    paintSolid(
      canvas,
      Polyhedron.crystal,
      c: size.center(Offset.zero) + lean * 6,
      radius: size.shortestSide * 0.34,
      ax: 0.35 + lean.dy * 0.22,
      ay: 0.6 + lean.dx * 0.32,
      az: 0.18,
      light: SolidLight.standard,
      style: style,
    );
  }

  @override
  bool shouldRepaint(_CrystalPainter old) =>
      old.lean != lean ||
      old.style.base != style.base ||
      old.style.lit != style.lit;
}

class SiteFooter extends StatelessWidget {
  const SiteFooter({super.key, required this.onBackToTop});
  final VoidCallback onBackToTop;

  @override
  Widget build(BuildContext context) {
    final style = context.text.bodySmall;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: context.palette.border)),
      ),
      child: ContentWidth(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 28),
          child: SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              runSpacing: 12,
              spacing: 24,
              children: [
                Row(mainAxisSize: MainAxisSize.min, children: [
                  const BrandMark(size: 28),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      '© ${DateTime.now().year} ${PortfolioContent.name} · '
                      'Designed and built with Flutter',
                      style: style,
                    ),
                  ),
                ]),
                TextButton.icon(
                  onPressed: onBackToTop,
                  icon: const Icon(Icons.arrow_upward_rounded, size: 16),
                  label: const Text('Back to top'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
