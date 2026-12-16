import 'dart:math' as math;
import 'dart:typed_data';

/// A convex polyhedron centred on the origin, with outward face normals
/// precomputed. Convexity is what makes rendering cheap: the faces turned
/// toward the viewer never overlap, so back-face culling replaces depth
/// sorting.
class Polyhedron {
  Polyhedron._(this.vertices, this.faces) : normals = _normals(vertices, faces);

  /// Builds from vertex triples and triangle indices, with each axis scaled
  /// (non-uniform scaling stays convex; normals are computed afterwards).
  factory Polyhedron(List<List<double>> v, List<List<int>> faces,
      {double sx = 1, double sy = 1, double sz = 1}) {
    // Normalise so the furthest vertex sits on the unit sphere.
    final r = v
        .map((p) => math.sqrt(p[0] * p[0] + p[1] * p[1] + p[2] * p[2]))
        .reduce(math.max);
    final out = Float32List(v.length * 3);
    for (final (i, p) in v.indexed) {
      out[i * 3] = p[0] / r * sx;
      out[i * 3 + 1] = p[1] / r * sy;
      out[i * 3 + 2] = p[2] / r * sz;
    }
    return Polyhedron._(out, [for (final f in faces) ...f]);
  }

  /// x, y, z per vertex.
  final Float32List vertices;

  /// Three vertex indices per triangle.
  final List<int> faces;

  /// Outward unit normal (x, y, z) per triangle.
  final Float32List normals;

  int get faceCount => faces.length ~/ 3;

  static Float32List _normals(Float32List v, List<int> f) {
    final out = Float32List(f.length);
    for (var t = 0; t < f.length; t += 3) {
      double c(int k, int axis) => v[f[t + k] * 3 + axis];
      final ux = c(1, 0) - c(0, 0),
          uy = c(1, 1) - c(0, 1),
          uz = c(1, 2) - c(0, 2);
      final wx = c(2, 0) - c(0, 0),
          wy = c(2, 1) - c(0, 1),
          wz = c(2, 2) - c(0, 2);
      var nx = uy * wz - uz * wy,
          ny = uz * wx - ux * wz,
          nz = ux * wy - uy * wx;
      // Point outward: away from the origin, judged by the face centroid.
      final cx = c(0, 0) + c(1, 0) + c(2, 0);
      final cy = c(0, 1) + c(1, 1) + c(2, 1);
      final cz = c(0, 2) + c(1, 2) + c(2, 2);
      if (nx * cx + ny * cy + nz * cz < 0) {
        nx = -nx;
        ny = -ny;
        nz = -nz;
      }
      final len = math.sqrt(nx * nx + ny * ny + nz * nz);
      out[t] = nx / len;
      out[t + 1] = ny / len;
      out[t + 2] = nz / len;
    }
    return out;
  }

  static const _phi = 1.618033988749895;

  static final icosahedron = Polyhedron([
    [-1, _phi, 0], [1, _phi, 0], [-1, -_phi, 0], [1, -_phi, 0], //
    [0, -1, _phi], [0, 1, _phi], [0, -1, -_phi], [0, 1, -_phi],
    [_phi, 0, -1], [_phi, 0, 1], [-_phi, 0, -1], [-_phi, 0, 1],
  ], [
    [0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11], //
    [1, 5, 9], [5, 11, 4], [11, 10, 2], [10, 7, 6], [7, 1, 8],
    [3, 9, 4], [3, 4, 2], [3, 2, 6], [3, 6, 8], [3, 8, 9],
    [4, 9, 5], [2, 4, 11], [6, 2, 10], [8, 6, 7], [9, 8, 1],
  ]);

  static const _octaVertices = [
    [1.0, 0.0, 0.0], [-1.0, 0.0, 0.0], [0.0, 1.0, 0.0], //
    [0.0, -1.0, 0.0], [0.0, 0.0, 1.0], [0.0, 0.0, -1.0],
  ];
  static final _octaFaces = [
    for (final a in [0, 1])
      for (final b in [2, 3])
        for (final c in [4, 5]) [a, b, c],
  ];

  static final octahedron = Polyhedron(_octaVertices, _octaFaces);

  /// A tall bipyramid: an octahedron stretched into a gem.
  static final crystal =
      Polyhedron(_octaVertices, _octaFaces, sx: 0.62, sy: 1, sz: 0.62);

  static final tetrahedron = Polyhedron([
    [1, 1, 1], [1, -1, -1], [-1, 1, -1], [-1, -1, 1], //
  ], [
    [0, 1, 2],
    [0, 1, 3],
    [0, 2, 3],
    [1, 2, 3],
  ]);
}
