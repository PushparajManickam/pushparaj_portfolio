import 'package:flutter/material.dart';

import '../motion/scroll_progress.dart';
import '../theme/tokens.dart';

/// One stop on a vertical timeline. The rail beside [child] fills with
/// lavender as the reader scrolls past it, and its node lights up when the
/// line reaches it; scrolling back up unfills it. Stack segments in a
/// column and the rail reads as one continuous line.
///
/// Paint-only and scroll-driven: no ticker, no rebuilds while scrolling.
/// Under reduced motion it is simply drawn in full.
class RailSegment extends StatelessWidget {
  const RailSegment({
    super.key,
    required this.child,
    this.first = false,
    this.last = false,
    this.current = false,
    this.nodeTop = 30,
    this.width = 40,
    this.gap = 16,
  });

  final Widget child;
  final bool first, last;

  /// Marks the present stop with a filled, glowing node.
  final bool current;

  /// Distance from the segment's top to the node's centre.
  final double nodeTop;
  final double width, gap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final viewport = MediaQuery.sizeOf(context).height;
    return ScrollLinked(
      builder: (context, scroll, top) => IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: width,
              child: // Repaints on every scroll frame; its own layer keeps that from
                  // re-recording the entry beside it.
                  RepaintBoundary(
                      child: CustomPaint(
                painter: RailPainter(
                  reached: (height) {
                    if (scroll == null) return height; // reduced motion
                    final t = top();
                    return t == null
                        ? 0
                        : ScrollProgress.depth(t, height, viewport);
                  },
                  first: first,
                  last: last,
                  current: current,
                  nodeY: nodeTop,
                  track: p.border,
                  accent: p.accent,
                  accent2: p.accent2,
                  background: p.background,
                  repaint: scroll,
                ),
              )),
            ),
            SizedBox(width: gap),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}

/// Paints a rail segment: a faint track, the filled part down to
/// [reached], and the node.
class RailPainter extends CustomPainter {
  RailPainter({
    required this.reached,
    required this.first,
    required this.last,
    required this.current,
    required this.nodeY,
    required this.track,
    required this.accent,
    required this.accent2,
    required this.background,
    super.repaint,
  });

  /// Given the segment's height, how far down the reading line has come.
  final double Function(double height) reached;
  final bool first, last, current;
  final double nodeY;
  final Color track, accent, accent2, background;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2;
    final top = first ? nodeY : 0.0;
    final bottom = last ? nodeY + 64 : size.height;
    final d = reached(size.height);

    // Track, fading out after the last stop.
    final trackPaint = Paint()
      ..strokeWidth = 2
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [track, track.withValues(alpha: last ? 0 : 1)],
      ).createShader(Rect.fromLTRB(x, top, x + 1, bottom));
    canvas.drawLine(Offset(x, top), Offset(x, bottom), trackPaint);

    // The drawn line, with a soft head where the reader is.
    final end = d.clamp(top, bottom);
    if (end > top) {
      canvas.drawLine(
        Offset(x, top),
        Offset(x, end),
        Paint()
          ..strokeWidth = 2
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [accent, accent2],
          ).createShader(Rect.fromLTRB(x, top, x + 1, bottom)),
      );
      if (end < bottom - 1) {
        canvas.drawCircle(
          Offset(x, end),
          7,
          Paint()
            ..color = accent.withValues(alpha: 0.35)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
        );
      }
    }

    // The node grows and fills as the line arrives.
    final lit = ((d - nodeY + 6) / 28).clamp(0.0, 1.0);
    final c = Offset(x, nodeY);
    if (lit > 0 && current) {
      canvas.drawCircle(
        c,
        14,
        Paint()
          ..color = accent.withValues(alpha: 0.4 * lit)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );
    }
    final r = 6 + 2 * lit;
    canvas.drawCircle(c, r, Paint()..color = background);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Color.lerp(track, accent, lit)!,
    );
    if (lit > 0) {
      canvas.drawCircle(
        c,
        (r - 3) * lit,
        Paint()
          ..shader = RadialGradient(colors: [accent, accent2])
              .createShader(Rect.fromCircle(center: c, radius: r)),
      );
    }
  }

  @override
  bool shouldRepaint(RailPainter old) =>
      old.first != first ||
      old.last != last ||
      old.current != current ||
      old.nodeY != nodeY ||
      old.track != track ||
      old.accent != accent ||
      old.background != background;
  // [reached] is a fresh closure on every build, so it is not compared:
  // scrolling repaints through the repaint listenable instead.
}
