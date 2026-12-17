import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// State of the page's ambient background: a depth-sorted particle
/// constellation in viewport space, scroll position (for the parallax aurora)
/// and the trailing cursor glow.
///
/// It only moves in response to the visitor: [tick] reports whether another
/// frame is needed, so the driving ticker can stop once everything settles.
class AmbientField extends ChangeNotifier {
  AmbientField({this.capacity = 84, int seed = 11})
      : x = Float32List(capacity),
        y = Float32List(capacity),
        z = Float32List(capacity),
        ox = Float32List(capacity),
        oy = Float32List(capacity),
        sx = Float32List(capacity),
        sy = Float32List(capacity),
        driftX = Float32List(capacity),
        driftY = Float32List(capacity),
        bright = Float32List(capacity),
        lineBuffers = List.generate(
            AmbientPainter._buckets, (_) => Float32List(_maxLines * 4)),
        pointBuffers = List.generate(
            AmbientPainter._buckets, (_) => Float32List(capacity * 2)) {
    final rnd = math.Random(seed);
    for (var i = 0; i < capacity; i++) {
      // Normalised until the first layout gives a viewport.
      x[i] = rnd.nextDouble();
      y[i] = rnd.nextDouble();
      z[i] = 0.2 + rnd.nextDouble() * 0.8;
      final a = -math.pi / 2 + (rnd.nextDouble() - 0.5) * 1.6; // mostly upward
      final speed = 6 + rnd.nextDouble() * 10;
      driftX[i] = math.cos(a) * speed;
      driftY[i] = math.sin(a) * speed;
    }
  }

  final int capacity;

  /// Home positions in viewport pixels (these drift and parallax), and
  /// depth: 0.2 far … 1 near.
  final Float32List x, y, z;

  /// Displacement from home where the cursor parts the field; it eases
  /// toward a target, so a resting cursor gives a resting field.
  final Float32List ox, oy;

  /// Where each particle is drawn: home plus displacement.
  final Float32List sx, sy;

  /// Idle drift, pixels per second at full energy and depth.
  final Float32List driftX, driftY;

  /// Scratch space reused by the painter every frame (no per-frame
  /// allocation): per-particle brightness, and line / point coordinates per
  /// brightness bucket.
  final Float32List bright;
  final List<Float32List> lineBuffers, pointBuffers;
  static const _maxLines = 400;

  /// How many particles are in use; scales with the window.
  int count = 0;

  Size viewport = Size.zero;
  bool _normalised = true;

  double scroll = 0;
  double maxScroll = 0;
  double _pendingScroll = 0;

  /// The pointer in viewport coordinates, or null when it is off the page.
  Offset? pointer;
  Offset glow = Offset.zero;
  double glowOpacity = 0;

  /// 0..1: eases up while the visitor interacts and back down at rest.
  double energy = 0;
  double _idle = 10;

  /// Seconds after the last scroll or pointer move that motion keeps going.
  static const awakeFor = 1.2;

  static const _pushRadius = 150.0;

  void resize(Size size, int activeCount) {
    count = activeCount.clamp(0, capacity);
    if (size == viewport || size.isEmpty) return;
    for (var i = 0; i < capacity; i++) {
      if (_normalised) {
        x[i] *= size.width;
        y[i] *= size.height;
      } else if (!viewport.isEmpty) {
        x[i] *= size.width / viewport.width;
        y[i] *= size.height / viewport.height;
      }
    }
    _normalised = false;
    viewport = size;
    for (var i = 0; i < capacity; i++) {
      sx[i] = x[i] + ox[i];
      sy[i] = y[i] + oy[i];
    }
  }

  /// Records a scroll of [delta] pixels to [offset].
  void scrollTo(double offset, double max) {
    _pendingScroll += offset - scroll;
    scroll = offset;
    maxScroll = max;
    _idle = 0;
  }

  /// Takes the scroll position without moving particles (first layout,
  /// reduced motion).
  void syncScroll(double offset, double max) {
    scroll = offset;
    maxScroll = max;
  }

  /// Repaints without advancing the simulation.
  void repaint() => notifyListeners();

  void setPointer(Offset? value) {
    pointer = value;
    if (value != null && glowOpacity == 0) glow = value;
    _idle = 0;
  }

  /// Advances the simulation by [elapsed] seconds; returns false once nothing
  /// will change until the next interaction.
  bool tick(double elapsed) {
    // Timers and easing use real time, so the field always settles on
    // schedule even when frames drop. Physics steps are capped so a
    // backgrounded tab or a long frame never makes particles jump.
    final real = math.max(0.0, elapsed);
    final dt = math.min(real, 0.05);
    _idle += real;
    final awake = _idle < awakeFor;
    energy += ((awake ? 1 : 0) - energy) * (1 - math.exp(-real * 4));

    final w = viewport.width, h = viewport.height;
    final ease = 1 - math.exp(-real * 7);
    final p = pointer;
    var moving = false;
    for (var i = 0; i < count; i++) {
      final depth = z[i];
      var px = x[i], py = y[i];
      // Scroll parallax: nearer particles slide further, giving depth.
      py -= _pendingScroll * (0.1 + 0.4 * depth);
      px += driftX[i] * dt * energy * depth;
      py += driftY[i] * dt * energy * depth;

      // Wrap around the edges with a margin so particles never pop.
      const m = 24.0;
      if (px < -m) px += w + 2 * m;
      if (px > w + m) px -= w + 2 * m;
      if (py < -m) py += h + 2 * m;
      if (py > h + m) py -= h + 2 * m;
      x[i] = px;
      y[i] = py;

      // The cursor parts the field: particles inside the radius are pushed
      // out toward its edge (nearer ones further), and spring home after.
      var tx = 0.0, ty = 0.0;
      if (p != null) {
        final dx = px - p.dx, dy = py - p.dy;
        final d2 = dx * dx + dy * dy;
        if (d2 < _pushRadius * _pushRadius && d2 > 0.01) {
          final d = math.sqrt(d2);
          final push = (_pushRadius - d) * (0.35 + 0.45 * depth);
          tx = dx / d * push;
          ty = dy / d * push;
        }
      }
      final ex = tx - ox[i], ey = ty - oy[i];
      if (ex.abs() + ey.abs() > 0.2) {
        ox[i] += ex * ease;
        oy[i] += ey * ease;
        moving = true;
      } else {
        ox[i] = tx;
        oy[i] = ty;
      }
      sx[i] = px + ox[i];
      sy[i] = py + oy[i];
    }
    _pendingScroll = 0;

    final target = p == null ? 0.0 : 1.0;
    glowOpacity += (target - glowOpacity) * (1 - math.exp(-real * 6));
    if ((target - glowOpacity).abs() < 0.003) glowOpacity = target;
    if (p != null) {
      glow = Offset.lerp(glow, p, 1 - math.exp(-real * 9))!;
      if ((glow - p).distance < 0.3) glow = p;
    }
    notifyListeners();
    return awake ||
        energy > 0.003 ||
        moving ||
        glowOpacity != target ||
        (p != null && glow != p);
  }
}

/// Paints [AmbientField]: aurora blobs, cursor glow, constellation lines and
/// particles, back to front. Lines and particles are bucketed by brightness
/// so the whole field is a handful of draw calls.
class AmbientPainter extends CustomPainter {
  AmbientPainter({
    required this.field,
    required this.palette,
    required this.dark,
    required this.parallax,
    this.contentWidth = 1200,
    super.repaint,
  });

  final AmbientField field;
  final PortfolioPalette palette;
  final bool dark;

  /// False under reduced motion: the aurora then scrolls with the page.
  final bool parallax;

  /// Width of the page's text column, where the field is dimmed.
  final double contentWidth;

  static const _buckets = 4;
  static const _linkDistance = 118.0;

  @override
  void paint(Canvas canvas, Size size) {
    final f = field;
    _paintAurora(canvas, size);

    if (f.glowOpacity > 0) {
      final r = 300.0;
      canvas.drawCircle(
        f.glow,
        r,
        Paint()
          ..shader = ui.Gradient.radial(f.glow, r, [
            palette.accent
                .withValues(alpha: (dark ? 0.11 : 0.1) * f.glowOpacity),
            palette.accent.withValues(alpha: 0),
          ]),
      );
    }

    // Brightness of each particle: depth, dimmed over the content column so
    // the field never competes with text (full strength only in the side
    // margins), plus a lift near the cursor glow.
    final columnHalf = math.min(size.width, contentWidth) / 2 - 40;
    for (var i = 0; i < f.count; i++) {
      final fromCentre = (f.sx[i] - size.width / 2).abs();
      final margin = ((fromCentre - columnHalf) / 140).clamp(0.0, 1.0);
      var b = (0.15 + 0.6 * f.z[i]) * (0.45 + 0.55 * margin);
      if (f.glowOpacity > 0) {
        final dx = f.sx[i] - f.glow.dx, dy = f.sy[i] - f.glow.dy;
        final d2 = dx * dx + dy * dy;
        if (d2 < 220 * 220) {
          b += (1 - math.sqrt(d2) / 220) * 0.5 * f.glowOpacity;
        }
      }
      f.bright[i] = b.clamp(0.0, 1.0);
    }
    int bucketOf(double v) => (v * _buckets).floor().clamp(0, _buckets - 1);

    // ── Constellation lines between nearby near-field particles, sorted
    // into brightness buckets in a single pass over the pairs.
    final lineCounts = List.filled(_buckets, 0);
    const link2 = _linkDistance * _linkDistance;
    for (var i = 0; i < f.count; i++) {
      if (f.z[i] < 0.45) continue;
      for (var j = i + 1; j < f.count; j++) {
        if (f.z[j] < 0.45) continue;
        final dx = f.sx[i] - f.sx[j], dy = f.sy[i] - f.sy[j];
        final d2 = dx * dx + dy * dy;
        if (d2 > link2) continue;
        final s = (1 - math.sqrt(d2) / _linkDistance) *
            math.min(f.bright[i], f.bright[j]);
        final bucket = bucketOf(s);
        final buf = f.lineBuffers[bucket];
        final n = lineCounts[bucket];
        if (n + 4 > buf.length) continue;
        buf[n] = f.sx[i];
        buf[n + 1] = f.sy[i];
        buf[n + 2] = f.sx[j];
        buf[n + 3] = f.sy[j];
        lineCounts[bucket] = n + 4;
      }
    }
    final lineColor = dark ? palette.accent2 : palette.accent;
    final linePaint = Paint()..strokeWidth = 0.8;
    for (var bucket = 0; bucket < _buckets; bucket++) {
      if (lineCounts[bucket] == 0) continue;
      final a = (bucket + 0.5) / _buckets * (dark ? 0.28 : 0.22);
      linePaint.color = lineColor.withValues(alpha: a);
      canvas.drawRawPoints(
          ui.PointMode.lines,
          Float32List.sublistView(f.lineBuffers[bucket], 0, lineCounts[bucket]),
          linePaint);
    }

    // ── Particles, far to near.
    final pointCounts = List.filled(_buckets, 0);
    for (var i = 0; i < f.count; i++) {
      final bucket = bucketOf(f.bright[i]);
      final n = pointCounts[bucket];
      f.pointBuffers[bucket][n] = f.sx[i];
      f.pointBuffers[bucket][n + 1] = f.sy[i];
      pointCounts[bucket] = n + 2;
    }
    final dot = Paint()..strokeCap = StrokeCap.round;
    for (var bucket = 0; bucket < _buckets; bucket++) {
      if (pointCounts[bucket] == 0) continue;
      final t = (bucket + 0.5) / _buckets;
      dot
        ..strokeWidth = ui.lerpDouble(1.2, 3.0, t)!
        ..color = Color.lerp(palette.accent3, palette.accent, t)!
            .withValues(alpha: ui.lerpDouble(0.15, dark ? 0.75 : 0.55, t)!);
      canvas.drawRawPoints(
          ui.PointMode.points,
          Float32List.sublistView(
              f.pointBuffers[bucket], 0, pointCounts[bucket]),
          dot);
    }
  }

  /// Soft lavender light sources anchored to the page, sliding at their own
  /// rate for depth: two around the hero, two further down the page.
  void _paintAurora(Canvas canvas, Size size) {
    final f = field;
    final w = size.width, h = size.height;
    final strong = dark ? 0.22 : 0.14, soft = dark ? 0.15 : 0.1;
    // (centre x, page y, radius, colour, alpha, parallax rate)
    final blobs = [
      (140.0, 180.0, 360.0, palette.accent, strong, 0.35),
      (w - 80, 460.0, 340.0, palette.accent3, strong, 0.15),
      (570.0, h, 310.0, palette.accent2, strong, -0.1),
      (
        w * 0.86,
        f.maxScroll * 0.45 + h * 0.5,
        330.0,
        palette.accent3,
        soft,
        0.2
      ),
      (
        w * 0.12,
        f.maxScroll * 0.82 + h * 0.5,
        360.0,
        palette.accent,
        soft,
        0.2
      ),
    ];
    for (final (i, (cx, pageY, r, color, alpha, rate)) in blobs.indexed) {
      // The deep blobs need the page length, known after the first layout.
      if (i >= 3 && f.maxScroll <= 0) continue;
      final cy = pageY - f.scroll * (1 - (parallax ? rate : 0));
      if (cy + r < 0 || cy - r > h) continue;
      final c = Offset(cx, cy);
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..shader = ui.Gradient.radial(c, r, [
            color.withValues(alpha: alpha),
            color.withValues(alpha: 0),
          ]),
      );
    }
  }

  @override
  bool shouldRepaint(AmbientPainter old) =>
      old.field != field ||
      old.palette != palette ||
      old.dark != dark ||
      old.parallax != parallax ||
      old.contentWidth != contentWidth;
}
