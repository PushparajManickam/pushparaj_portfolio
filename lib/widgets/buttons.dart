import 'package:flutter/material.dart';
import 'package:url_launcher/link.dart';

import '../theme/tokens.dart';
import 'focus_ring.dart';

/// Opens [url] in a new tab. Rendered as a real `<a>` on the web, so it
/// supports middle-click, "copy link" and is visible to crawlers.
class ExternalLink extends StatelessWidget {
  const ExternalLink({
    super.key,
    required this.url,
    required this.builder,
  });

  final String url;
  final Widget Function(BuildContext context, VoidCallback? open) builder;

  @override
  Widget build(BuildContext context) => Link(
        uri: Uri.base.resolve(url),
        target: LinkTarget.blank,
        builder: (context, followLink) => builder(context, followLink),
      );
}

/// Primary call to action with the brand gradient and a hover lift.
class GradientButton extends StatefulWidget {
  const GradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;

  @override
  State<GradientButton> createState() => _GradientButtonState();
}

class _GradientButtonState extends State<GradientButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final lifted = _hover && !Motion.reduced(context);
    return FocusRing(child: _button(context, p, lifted));
  }

  Widget _button(BuildContext context, PortfolioPalette p, bool lifted) {
    return AnimatedContainer(
      duration: Motion.fast,
      curve: Curves.easeOut,
      transform: Matrix4.translationValues(0, lifted ? -2 : 0, 0),
      decoration: BoxDecoration(
        gradient: p.accentGradient,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: p.accent.withValues(alpha: _hover ? 0.45 : 0.25),
            blurRadius: _hover ? 28 : 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: widget.onPressed,
          onHover: (v) => setState(() => _hover = v),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 19),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text(
                widget.label,
                style: context.text.labelLarge?.copyWith(color: p.onAccent),
              ),
              if (widget.icon != null) ...[
                const SizedBox(width: 10),
                Icon(widget.icon, size: 18, color: p.onAccent),
              ],
            ]),
          ),
        ),
      ),
    );
  }
}
