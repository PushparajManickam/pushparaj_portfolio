import 'package:flutter/material.dart';

import '../content/portfolio_content.dart';
import '../theme/tokens.dart';

/// Small, non-interactive technology label.
class Tag extends StatelessWidget {
  const Tag(this.label, {super.key, this.emphasis = false});
  final String label;
  final bool emphasis;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: emphasis ? p.accent.withValues(alpha: 0.12) : p.surfaceRaised,
        borderRadius: Radii.pill,
        border: Border.all(
          color: emphasis ? p.accent.withValues(alpha: 0.35) : p.border,
        ),
      ),
      child: Text(
        label,
        style: context.text.labelMedium?.copyWith(
          color: emphasis ? p.accent : p.muted,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

class TagWrap extends StatelessWidget {
  const TagWrap(this.labels, {super.key});
  final List<String> labels;

  // One semantics node for the whole list: a screen reader announces
  // "Flutter, Dart, UPI" once instead of stopping on every tag, and Flutter
  // Web has far fewer DOM nodes to move while the page scrolls.
  @override
  Widget build(BuildContext context) => Semantics(
        label: labels.join(', '),
        container: true,
        excludeSemantics: true,
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [for (final l in labels) Tag(l)],
        ),
      );
}

/// A metric rendered as a big gradient number over a caption.
class MetricBadge extends StatelessWidget {
  const MetricBadge(this.metric, {super.key, this.compact = false});
  final Metric metric;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      label: '${metric.value} ${metric.label}',
      excludeSemantics: true,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 14 : 16,
          vertical: compact ? 10 : 14,
        ),
        decoration: BoxDecoration(
          color: p.accent.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(Radii.md),
          border: Border.all(color: p.accent.withValues(alpha: 0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            GradientText(
              metric.value,
              style: context.text.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: compact ? 20 : 24,
              ),
            ),
            const SizedBox(height: 2),
            Text(metric.label,
                style: context.text.bodySmall?.copyWith(fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

/// Text painted with the brand gradient.
///
/// The gradient is the text's own paint shader, sized to the measured text.
/// A ShaderMask would look the same but costs an offscreen layer per
/// instance on every frame — and metric badges put dozens on the page.
class GradientText extends StatelessWidget {
  const GradientText(this.text, {super.key, this.style});
  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final base = DefaultTextStyle.of(context).style.merge(style);
    final measure = TextPainter(
      text: TextSpan(text: text, style: base),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final bounds = Offset.zero & measure.size;
    measure.dispose();
    return Text(
      text,
      style: base.copyWith(
        foreground: Paint()
          ..shader = context.palette.accentGradient.createShader(bounds),
      ),
    );
  }
}
