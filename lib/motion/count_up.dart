import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// Animates the leading number in [value] (e.g. "1M+", "+35%", "4.3★") from
/// zero, keeping any prefix and suffix. Non-numeric values render as-is.
///
/// By default it counts once, when built. Pass [progress] (0 → 1) to drive
/// the count yourself — for example from a [Reveal.builder], so the numbers
/// run when the reader actually reaches them.
class CountUp extends StatelessWidget {
  const CountUp(this.value, {super.key, this.style, this.progress});

  final String value;
  final TextStyle? style;
  final double? progress;

  static final _number = RegExp(r'(\d+(?:\.\d+)?)');

  @override
  Widget build(BuildContext context) {
    final match = _number.firstMatch(value);
    if (match == null || Motion.reduced(context)) {
      return Text(value, style: style);
    }
    final target = double.parse(match.group(1)!);
    final decimals = match.group(1)!.contains('.') ? 1 : 0;
    final prefix = value.substring(0, match.start);
    final suffix = value.substring(match.end);
    String format(double v) => '$prefix${v.toStringAsFixed(decimals)}$suffix';
    if (progress case final t?) {
      return Semantics(
        label: value,
        excludeSemantics: true,
        child: Text(
          format(target * Curves.easeOutCubic.transform(t.clamp(0.0, 1.0))),
          style: style,
        ),
      );
    }
    return Semantics(
      label: value,
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: target),
        duration: const Duration(milliseconds: 1400),
        curve: Curves.easeOutCubic,
        builder: (context, v, _) => Text(format(v), style: style),
      ),
    );
  }
}
