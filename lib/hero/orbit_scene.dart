import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// Shared, time-driven state of the hero's 3D scene. Both painters repaint
/// from it, so the back and front layers always agree.
class OrbitScene extends ChangeNotifier {
  OrbitScene({required int pointCount, this.pointer})
      : points = _fibonacciSphere(pointCount),
        bandBuffers = List.generate(
            OrbitPainter._bands, (_) => Float32List(pointCount * 2)),
        ringBuffer = Float32List(OrbitPainter._ringSteps * 2);

  /// Unit-sphere positions as x, y, z triples.
  final Float32List points;

  /// Scratch space reused by the painters every frame (no per-frame
  /// allocation). Safe to share: the layers paint one after another and
  /// `drawRawPoints` copies its input.
  final List<Float32List> bandBuffers;
  final Float32List ringBuffer;

  /// Normalised pointer (-1..1) the scene leans toward; null = centre.
  final ValueListenable<Offset?>? pointer;

  double time = 0.8;
  Offset lean = Offset.zero;

  void tick(double seconds) {
    time = seconds;
    final target = pointer?.value ?? Offset.zero;
    lean = Offset.lerp(lean, target, 0.05)!;
    notifyListeners();
  }

  static Float32List _fibonacciSphere(int n) {
    final out = Float32List(n * 3);
    final golden = math.pi * (3 - math.sqrt(5));
    for (var i = 0; i < n; i++) {
      final y = 1 - (i / (n - 1)) * 2;
      final r = math.sqrt(1 - y * y);
      final theta = golden * i;
      out[i * 3] = math.cos(theta) * r;
      out[i * 3 + 1] = y;
      out[i * 3 + 2] = math.sin(theta) * r;
    }
    return out;
  }
}

/// Paints either the far half (`front: false`) or near half of the scene.
/// The portrait sits between the two layers, which gives real occlusion.
class OrbitPainter extends CustomPainter {
  OrbitPainter({
    required this.scene,
    required this.front,
    required this.palette,
    required this.labels,
  }) : super(repaint: scene);

  final OrbitScene scene;
  final bool front;
  final PortfolioPalette palette;
  final List<TextPainter> labels;

  /// Portrait diameter as a fraction of the scene size (see HeroOrbit).
  static const portraitFactor = 0.46;
  static double sq(double v) => v * v;

  static const _bands = 5;
  static const _ringSteps = 140;
  static const _ringTilt = 1.18; // radians, ring plane vs. screen
  static const _ringRoll = -0.32;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final radius = size.shortestSide * 0.34;
    final focal = radius * 3.4;
    final yaw = scene.time * 0.16 + scene.lean.dx * 0.55;
    final pitch = -0.32 + scene.lean.dy * 0.35;
    final cy = math.cos(yaw), sy = math.sin(yaw);
    final cp = math.cos(pitch), sp = math.sin(pitch);

    if (!front) _paintGlow(canvas, c, radius);

    // ── Sphere points, bucketed by depth so each band is one draw call.
    // Near-side points that land on the portrait would speckle the face.
    final faceR2 = front ? sq(size.shortestSide * portraitFactor / 2 + 4) : -1;
    final n = scene.points.length ~/ 3;
    final buffers = scene.bandBuffers;
    final counts = List.filled(_bands, 0);
    for (var i = 0; i < n; i++) {
      final px = scene.points[i * 3];
      final py = scene.points[i * 3 + 1];
      final pz = scene.points[i * 3 + 2];
      final x1 = px * cy + pz * sy;
      final z1 = -px * sy + pz * cy;
      final y2 = py * cp - z1 * sp;
      final z2 = py * sp + z1 * cp;
      if ((z2 < 0) != front) continue;
      final nearness = (1 - z2) / 2; // 0 = far, 1 = near
      final band = (nearness * _bands).floor().clamp(0, _bands - 1);
      final s = focal / (focal + z2 * radius);
      final sx = x1 * radius * s, sy2 = y2 * radius * s;
      if (sx * sx + sy2 * sy2 < faceR2) continue;
      final k = counts[band]++ * 2;
      buffers[band][k] = c.dx + sx;
      buffers[band][k + 1] = c.dy + sy2;
    }
    final paint = Paint()..strokeCap = StrokeCap.round;
    for (var b = 0; b < _bands; b++) {
      if (counts[b] == 0) continue;
      final t = (b + 0.5) / _bands;
      paint
        ..strokeWidth = ui.lerpDouble(1.1, 3.4, t)!
        ..color = Color.lerp(palette.accent3, palette.accent2, t)!
            .withValues(alpha: ui.lerpDouble(0.14, 0.9, t)!);
      canvas.drawRawPoints(ui.PointMode.points,
          Float32List.sublistView(buffers[b], 0, counts[b] * 2), paint);
    }

    // ── Orbit ring and its labels.
    final ringR = size.shortestSide * (size.shortestSide > 420 ? 0.45 : 0.39);
    Offset3 ring(double theta) {
      var x = math.cos(theta) * ringR;
      var y = 0.0;
      var z = math.sin(theta) * ringR;
      // Tilt the ring plane toward the viewer, roll it, then follow the lean.
      final y1 = y * math.cos(_ringTilt) - z * math.sin(_ringTilt);
      z = y * math.sin(_ringTilt) + z * math.cos(_ringTilt);
      y = y1;
      final x2 = x * math.cos(_ringRoll) - y * math.sin(_ringRoll);
      y = x * math.sin(_ringRoll) + y * math.cos(_ringRoll);
      x = x2;
      final y3 = y * cp - z * sp + scene.lean.dy * 6;
      z = y * sp + z * cp;
      return Offset3(x + scene.lean.dx * 10, y3, z);
    }

    final trail = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.4;
    const steps = _ringSteps;
    final ringPts = scene.ringBuffer;
    var count = 0;
    for (var i = 0; i < steps; i++) {
      final p = ring(i / steps * math.pi * 2);
      if ((p.z < 0) != front) continue;
      final s = focal / (focal + p.z);
      ringPts[count * 2] = c.dx + p.x * s;
      ringPts[count * 2 + 1] = c.dy + p.y * s;
      count++;
    }
    trail.color = palette.accent.withValues(alpha: front ? 0.55 : 0.22);
    canvas.drawRawPoints(ui.PointMode.points,
        Float32List.sublistView(ringPts, 0, count * 2), trail);

    final spin = scene.time * 0.22;
    for (var i = 0; i < labels.length; i++) {
      final p = ring(i / labels.length * math.pi * 2 + spin);
      if ((p.z < 0) != front) continue;
      final s = focal / (focal + p.z);
      final nearness = (1 - p.z / ringR) / 2;
      _paintLabel(canvas, labels[i], Offset(c.dx + p.x * s, c.dy + p.y * s), s,
          ui.lerpDouble(0.35, 1, nearness)!);
    }
  }

  void _paintGlow(Canvas canvas, Offset c, double radius) {
    canvas.drawCircle(
      c,
      radius * 1.5,
      Paint()
        ..shader = RadialGradient(colors: [
          palette.accent.withValues(alpha: 0.22),
          palette.accent3.withValues(alpha: 0.06),
          palette.accent.withValues(alpha: 0),
        ], stops: const [
          0,
          0.55,
          1
        ]).createShader(Rect.fromCircle(center: c, radius: radius * 1.5)),
    );
  }

  void _paintLabel(
      Canvas canvas, TextPainter tp, Offset at, double scale, double opacity) {
    final w = tp.width + 22, h = tp.height + 12;
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.scale(scale);
    final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: w, height: h),
        const Radius.circular(999));
    if (opacity < 0.98) {
      canvas.saveLayer(rect.outerRect.inflate(2),
          Paint()..color = Color.fromRGBO(0, 0, 0, opacity));
    }
    canvas.drawRRect(
        rect, Paint()..color = palette.surface.withValues(alpha: 0.92));
    canvas.drawRRect(
        rect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = palette.accent.withValues(alpha: 0.45));
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
    if (opacity < 0.98) canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(OrbitPainter old) =>
      old.front != front ||
      old.palette != palette ||
      old.labels != labels ||
      old.scene != scene;
}

/// Minimal 3D point for the ring maths.
class Offset3 {
  const Offset3(this.x, this.y, this.z);
  final double x, y, z;
}
