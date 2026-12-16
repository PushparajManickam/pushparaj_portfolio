import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../brand/brand_logo.dart';
import '../content/portfolio_content.dart';
import '../motion/reveal.dart';
import '../theme/tokens.dart';
import '../widgets/buttons.dart';
import '../widgets/section_shell.dart';

/// Recruiter-focused call to action with email, copy-email, résumé and
/// profiles.
class ContactSection extends StatelessWidget {
  const ContactSection({super.key});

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
            child: Container(
              padding: EdgeInsets.all(compact ? 24 : 56),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(Radii.lg + 5),
                gradient: RadialGradient(
                  center: const Alignment(-0.9, -1),
                  radius: 1.4,
                  colors: [
                    Color.alphaBlend(
                        p.accent.withValues(alpha: 0.16), p.surface),
                    p.surface,
                  ],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('06 — CONTACT',
                      style:
                          context.text.labelMedium?.copyWith(color: p.accent)),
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
                    child: Text(PortfolioContent.contactBody,
                        style: context.text.bodyLarge),
                  ),
                  const SizedBox(height: Space.xl),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ExternalLink(
                        url: 'mailto:${PortfolioContent.email}',
                        builder: (context, open) => GradientButton(
                          label: 'Email me',
                          icon: Icons.north_east_rounded,
                          onPressed: open,
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _copyEmail(context),
                        icon: const Icon(Icons.copy_rounded, size: 18),
                        label: Text(
                            compact ? 'Copy email' : PortfolioContent.email),
                      ),
                      ExternalLink(
                        url: PortfolioContent.resume,
                        builder: (context, open) => OutlinedButton.icon(
                          onPressed: open,
                          icon:
                              const Icon(Icons.description_outlined, size: 18),
                          label: const Text('Résumé (PDF)'),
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
                      (
                        'GitHub',
                        PortfolioContent.github,
                        FontAwesomeIcons.github
                      ),
                    ])
                      ExternalLink(
                        url: url,
                        builder: (context, open) => TextButton.icon(
                          onPressed: open,
                          icon: FaIcon(icon, size: 16),
                          label: Text(label),
                        ),
                      ),
                  ]),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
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
