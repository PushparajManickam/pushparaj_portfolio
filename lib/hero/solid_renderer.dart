import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'polyhedron.dart';

/// A directional light for [paintSolid], with its Blinn half-vector toward a
/// viewer looking down −z. Build one per frame and share it across solids.
class SolidLight {
  factory SolidLight(double x, double y, double z) {
    final l = math.sqrt(x * x + y * y + z * z);
    final lx = x / l, ly = y / l, lz = z / l;
    final hz0 = lz + 1;
    final h = math.sqrt(lx * lx + ly * ly + hz0 * hz0);
    return SolidLight._(lx, ly, lz, lx / h, ly / h, hz0 / h);
  }
  const SolidLight._(this.lx, this.ly, this.lz, this.hx, this.hy, this.hz);

  /// Light from the upper left, toward the viewer.
  static final standard = SolidLight(-0.45, -0.65, 0.65);

  final double lx, ly, lz, hx, hy, hz;
}

/// Colours of a flat-shaded solid: faces blend from [base] (unlit) to [lit]
/// (facing the light), with white highlights and hairline [edge]s.
class SolidStyle {
  const SolidStyle({
    required this.base,
    required this.lit,
    required this.edge,
    this.alpha = 1,
    this.specular = 0.55,
  });
  final Color base, lit, edge;
  final double alpha, specular;
}

// Scratch buffers sized for the largest solid (24 faces, 14 vertices).
final _positions = Float32List(24 * 3 * 2);
final _colors = Int32List(24 * 3);
final _edges = Float32List(24 * 3 * 4);
final _projected = Float32List(16 * 3);

/// Paints [shape] centred at [c] with [radius], rotated about z, then x, then
/// y by ([ax], [ay], [az]), in gentle perspective.
///
/// One `drawVertices` call per solid: only faces turned toward the viewer
/// are drawn (back-face culling — the solids are convex, so those faces never
/// overlap and need no sorting), flat-shaded with Lambert diffuse plus a
/// Blinn-Phong highlight.
void paintSolid(
  Canvas canvas,
  Polyhedron shape, {
  required Offset c,
  required double radius,
  required double ax,
  required double ay,
  required double az,
  required SolidLight light,
  required SolidStyle style,
}) {
  final cxr = math.cos(ax), sxr = math.sin(ax);
  final cyr = math.cos(ay), syr = math.sin(ay);
  final czr = math.cos(az), szr = math.sin(az);
  (double, double, double) rotate(double x, double y, double z) {
    final x1 = x * czr - y * szr, y1 = x * szr + y * czr;
    final y2 = y1 * cxr - z * sxr, z2 = y1 * sxr + z * cxr;
    return (x1 * cyr + z2 * syr, y2, -x1 * syr + z2 * cyr);
  }

  final r = radius;
  final v = shape.vertices;
  final vertexCount = v.length ~/ 3;
  final focal = r * 6;
  for (var i = 0; i < vertexCount; i++) {
    final (x, y, z) = rotate(v[i * 3], v[i * 3 + 1], v[i * 3 + 2]);
    final p = focal / (focal - z * r);
    _projected[i * 3] = c.dx + x * r * p;
    _projected[i * 3 + 1] = c.dy + y * r * p;
    _projected[i * 3 + 2] = z;
  }

  final n = shape.normals;
  var tri = 0, edge = 0;
  for (var f = 0; f < shape.faceCount; f++) {
    final (nx, ny, nz) = rotate(n[f * 3], n[f * 3 + 1], n[f * 3 + 2]);
    if (nz <= 0) continue; // faces away from the viewer
    final diffuse =
        math.max(0.0, nx * light.lx + ny * light.ly + nz * light.lz);
    final spec = math.pow(
        math.max(0.0, nx * light.hx + ny * light.hy + nz * light.hz), 28);
    var colour = Color.lerp(style.base, style.lit, 0.22 + 0.78 * diffuse)!;
    colour = Color.lerp(colour, Colors.white, spec * style.specular)!;
    final argb = colour.withValues(alpha: style.alpha).toARGB32();
    for (var k = 0; k < 3; k++) {
      final vi = shape.faces[f * 3 + k];
      _positions[tri * 2] = _projected[vi * 3];
      _positions[tri * 2 + 1] = _projected[vi * 3 + 1];
      _colors[tri] = argb;
      tri++;
      if (shape.edgeMask[f] & (1 << k) == 0) continue;
      final vj = shape.faces[f * 3 + (k + 1) % 3];
      _edges[edge++] = _projected[vi * 3];
      _edges[edge++] = _projected[vi * 3 + 1];
      _edges[edge++] = _projected[vj * 3];
      _edges[edge++] = _projected[vj * 3 + 1];
    }
  }
  if (tri == 0) return;
  canvas.drawVertices(
    ui.Vertices.raw(
      VertexMode.triangles,
      Float32List.sublistView(_positions, 0, tri * 2),
      colors: Int32List.sublistView(_colors, 0, tri),
    ),
    BlendMode.dst, // use the vertex colours as they are
    Paint(),
  );
  canvas.drawRawPoints(
    ui.PointMode.lines,
    Float32List.sublistView(_edges, 0, edge),
    Paint()
      ..strokeWidth = 0.8
      ..color = style.edge,
  );
}
