import 'dart:math' as math;
import 'dart:typed_data';

/// A convex polyhedron centred on the origin, with outward face normals
/// precomputed. Convexity is what makes rendering cheap: the faces turned
/// toward the viewer never overlap, so back-face culling replaces depth
/// sorting.
class Polyhedron {
  Polyhedron._(this.vertices, this.faces)
      : normals = _normals(vertices, faces) {
    edgeMask = _featureEdges(faces, normals);
  }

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

  /// Per face, bit k set when edge k (vertex k → k+1) is a real crease
  /// rather than a diagonal splitting a flat face (a cube's square sides, a
  /// prism's caps), so outlines trace only the visible shape.
  late final Uint8List edgeMask;

  int get faceCount => faces.length ~/ 3;

  static Uint8List _featureEdges(List<int> f, Float32List n) {
    final owner = <(int, int), int>{};
    final mask = Uint8List(f.length ~/ 3);
    for (var t = 0; t < f.length ~/ 3; t++) {
      for (var k = 0; k < 3; k++) {
        final a = f[t * 3 + k], b = f[t * 3 + (k + 1) % 3];
        final key = a < b ? (a, b) : (b, a);
        final other = owner[key];
        if (other == null) {
          owner[key] = t * 3 + k;
          continue;
        }
        final o = other ~/ 3;
        final dot = n[t * 3] * n[o * 3] +
            n[t * 3 + 1] * n[o * 3 + 1] +
            n[t * 3 + 2] * n[o * 3 + 2];
        if (dot < 0.999) {
          mask[t] |= 1 << k;
          mask[o] |= 1 << (other % 3);
        }
      }
    }
    return mask;
  }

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

  static final cube = Polyhedron([
    for (final x in [-1.0, 1.0])
      for (final y in [-1.0, 1.0])
        for (final z in [-1.0, 1.0]) [x, y, z],
  ], [
    // Index = x·4 + y·2 + z with each coordinate 0 or 1; two per side.
    [0, 1, 3], [0, 3, 2], [4, 6, 7], [4, 7, 5], // x = −1, +1
    [0, 4, 5], [0, 5, 1], [2, 3, 7], [2, 7, 6], // y = −1, +1
    [0, 2, 6], [0, 6, 4], [1, 5, 7], [1, 7, 3], // z = −1, +1
  ]);

  /// A flat hexagonal prism, like a coin standing in for a token.
  static final coin = _prism(6, height: 0.42);

  static Polyhedron _prism(int sides, {required double height}) {
    final v = <List<double>>[
      for (final y in [-height, height])
        for (var i = 0; i < sides; i++)
          [
            math.cos(i * 2 * math.pi / sides),
            y,
            math.sin(i * 2 * math.pi / sides)
          ],
    ];
    return Polyhedron(v, [
      // Caps as fans, then two triangles per side.
      for (var i = 1; i < sides - 1; i++) [0, i, i + 1],
      for (var i = 1; i < sides - 1; i++) [sides, sides + i, sides + i + 1],
      for (var i = 0; i < sides; i++) ...[
        [i, (i + 1) % sides, sides + i],
        [(i + 1) % sides, sides + (i + 1) % sides, sides + i],
      ],
    ]);
  }

  static final tetrahedron = Polyhedron([
    [1, 1, 1], [1, -1, -1], [-1, 1, -1], [-1, -1, 1], //
  ], [
    [0, 1, 2],
    [0, 1, 3],
    [0, 2, 3],
    [1, 2, 3],
  ]);
}
