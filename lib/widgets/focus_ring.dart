import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/tokens.dart';

/// Whether focus should be drawn, following the CSS `:focus-visible` rule:
/// yes after a key press, no after a pointer press. Keyboard users always
/// see where they are; a mouse click does not leave a ring behind.
abstract final class FocusVisible {
  static bool _active = false;
  static bool _listening = false;

  /// True when the last interaction was the keyboard.
  static bool get active {
    ensureListening();
    return _active;
  }

  /// Starts tracking key and pointer presses. Idempotent.
  static void ensureListening() {
    if (_listening) return;
    _listening = true;
    HardwareKeyboard.instance.addHandler((event) {
      if (event is KeyDownEvent) _active = true;
      return false;
    });
    GestureBinding.instance.pointerRouter.addGlobalRoute((event) {
      if (event is PointerDownEvent) _active = false;
    });
  }

  /// Forgets the listeners. Tests call it before each app: flutter_test's
  /// HardwareKeyboard.clearState() drops added handlers between tests.
  @visibleForTesting
  static void reset() {
    _listening = false;
    _active = false;
  }

  /// A button `side` that becomes a 2 px [ring] under keyboard focus and is
  /// [rest] otherwise. Use it whenever a button style sets its own side,
  /// which would otherwise hide the theme's focus outline.
  static WidgetStateProperty<BorderSide?> sideProperty(
          Color ring, BorderSide? rest) =>
      WidgetStateProperty.resolveWith(
          (states) => side(states, ring, otherwise: rest));

  /// A side for focused theme buttons: [ring] when focus is visible.
  static BorderSide? side(Set<WidgetState> states, Color ring,
          {BorderSide? otherwise}) =>
      states.contains(WidgetState.focused) && active
          ? BorderSide(color: ring, width: 2)
          : otherwise;
}

/// Draws a 2 px accent ring, with a gap, just outside [child] while
/// something inside it has keyboard focus. Paint-only: layout never moves.
class FocusRing extends StatefulWidget {
  const FocusRing({super.key, required this.child, this.radius = 12});

  final Widget child;

  /// Corner radius of [child]; the ring follows it outward.
  final double radius;

  @override
  State<FocusRing> createState() => _FocusRingState();
}

class _FocusRingState extends State<FocusRing> {
  bool _show = false;

  @override
  void initState() {
    super.initState();
    // Listen from the start, so the very first Tab press already counts.
    FocusVisible.ensureListening();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (hasFocus) {
        final show = hasFocus && FocusVisible.active;
        if (show != _show) setState(() => _show = show);
      },
      child: CustomPaint(
        foregroundPainter: _show
            ? _RingPainter(
                color: p.accent, gap: p.background, radius: widget.radius)
            : null,
        child: widget.child,
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.color, required this.gap, required this.radius});
  final Color color, gap;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    RRect at(double grow) => RRect.fromRectAndRadius(
        box.inflate(grow), Radius.circular(radius + grow));
    canvas
      ..drawRRect(
          at(2),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = gap)
      ..drawRRect(
          at(4),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = color);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.color != color || old.gap != gap || old.radius != radius;
}
