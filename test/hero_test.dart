import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pushparaj_portfolio/hero/floating_shapes.dart';
import 'package:pushparaj_portfolio/hero/polyhedron.dart';
import 'package:pushparaj_portfolio/motion/count_up.dart';
import 'package:pushparaj_portfolio/theme/tokens.dart';

void main() {
  group('polyhedra', () {
    final solids = {
      'icosahedron': (Polyhedron.icosahedron, 12, 20),
      'octahedron': (Polyhedron.octahedron, 6, 8),
      'crystal': (Polyhedron.crystal, 6, 8),
      'tetrahedron': (Polyhedron.tetrahedron, 4, 4),
      'cube': (Polyhedron.cube, 8, 12),
      'coin': (Polyhedron.coin, 12, 20),
    };

    for (final MapEntry(key: name, value: (solid, v, f)) in solids.entries) {
      test('$name is a closed convex solid with outward normals', () {
        expect(solid.vertices.length ~/ 3, v);
        expect(solid.faceCount, f);

        // Closed surface: every edge is shared by exactly two faces, and
        // Euler's formula holds (V − E + F = 2).
        final edges = <(int, int), int>{};
        for (var t = 0; t < solid.faces.length; t += 3) {
          for (var k = 0; k < 3; k++) {
            final a = solid.faces[t + k], b = solid.faces[t + (k + 1) % 3];
            final key = a < b ? (a, b) : (b, a);
            edges[key] = (edges[key] ?? 0) + 1;
          }
        }
        expect(edges.values.every((n) => n == 2), isTrue);
        expect(v - edges.length + f, 2);

        // Unit normals pointing away from the centre, and every vertex on
        // the inner side of every face plane (convexity, which is what lets
        // back-face culling stand in for depth sorting).
        final p = solid.vertices, n = solid.normals;
        for (var i = 0; i < f; i++) {
          final nx = n[i * 3], ny = n[i * 3 + 1], nz = n[i * 3 + 2];
          expect(math.sqrt(nx * nx + ny * ny + nz * nz), closeTo(1, 1e-5));
          final a = solid.faces[i * 3];
          final d = nx * p[a * 3] + ny * p[a * 3 + 1] + nz * p[a * 3 + 2];
          expect(d, greaterThan(0));
          for (var j = 0; j < v; j++) {
            final s = nx * p[j * 3] + ny * p[j * 3 + 1] + nz * p[j * 3 + 2];
            expect(s, lessThanOrEqualTo(d + 1e-5));
          }
        }
      });
    }
  });

  test('outlines trace creases, not the diagonals of flat faces', () {
    int creases(Polyhedron s) {
      var n = 0;
      for (final m in s.edgeMask) {
        n += (m & 1) + (m >> 1 & 1) + (m >> 2 & 1);
      }
      return n ~/ 2; // each crease is flagged on both of its faces
    }

    expect(creases(Polyhedron.cube), 12);
    expect(creases(Polyhedron.coin), 18);
    expect(creases(Polyhedron.icosahedron), 30);
  });

  test('hero lean eases toward the pointer and settles there', () {
    final motion = HeroMotion();
    motion.tick(1 / 60, const Offset(1, -1));
    expect(motion.lean.dx, inExclusiveRange(0, 0.2));
    for (var i = 0; i < 180; i++) {
      motion.tick(1 / 60, const Offset(1, -1));
    }
    expect(motion.lean.dx, closeTo(1, 0.01));
    expect(motion.lean.dy, closeTo(-1, 0.01));
    expect(motion.time, closeTo(181 / 60, 1e-9));
  });

  test('every window size has a layout of floating shapes', () {
    for (final size in WindowSize.values) {
      final shapes = FloatingShape.layoutFor(size);
      expect(shapes, isNotEmpty);
      expect(identical(shapes, FloatingShape.layoutFor(size)), isTrue,
          reason: 'cached, so rebuilds do not force a repaint');
      for (final s in shapes) {
        expect(s.depth, inInclusiveRange(0, 1));
      }
    }
  });

  testWidgets('count-up follows the progress it is given', (tester) async {
    Future<void> pumpAt(double t) => tester.pumpWidget(Directionality(
          textDirection: TextDirection.ltr,
          child: CountUp('1M+', progress: t),
        ));
    await pumpAt(0);
    expect(find.text('0M+'), findsOneWidget);
    await pumpAt(1);
    expect(find.text('1M+'), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
  });
}
