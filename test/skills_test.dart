import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:pushparaj_portfolio/content/portfolio_content.dart';
import 'package:pushparaj_portfolio/skills/sphere_model.dart';

void main() {
  const groups = PortfolioContent.skillGroups;

  test('every skill sits once on the unit sphere, nearest its own pole', () {
    final model = SphereModel(groups);
    final all = [for (final g in groups.values) ...g];
    expect(model.points.map((p) => p.label), unorderedEquals(all));
    for (final p in model.points) {
      expect(p.position.length, closeTo(1, 1e-9));
      final own = p.position.dot(SphereModel.axes[p.group]);
      for (var g = 0; g < groups.length; g++) {
        if (g == p.group) continue;
        expect(own, greaterThan(p.position.dot(SphereModel.axes[g])),
            reason: '${p.label} belongs with its group');
      }
    }
  });

  test('labels in a cluster keep clear of each other', () {
    final model = SphereModel(groups);
    for (final a in model.points) {
      for (final b in model.points) {
        if (identical(a, b) || a.group != b.group) continue;
        final angle = math.acos(a.position.dot(b.position).clamp(-1.0, 1.0));
        expect(angle, greaterThan(0.12), reason: '${a.label} / ${b.label}');
      }
    }
  });

  test('a focused group reads upright with no overlapping labels', () {
    final model = SphereModel(groups);
    for (var g = 0; g < groups.length; g++) {
      model.focus(g, instant: true);
      final shown = [
        for (final p in model.points)
          if (p.group == g) (p.label, model.orientation.rotate(p.position)),
      ];
      // Boxes in the reader's view, using the layout's own size estimates
      // without padding: none may overlap.
      for (final (i, (a, pa)) in shown.indexed) {
        for (final (b, pb) in shown.skip(i + 1)) {
          final ox = (a.length + b.length) * 0.031 / 2 - (pa.x - pb.x).abs();
          final oy = 0.1 - (pa.y - pb.y).abs();
          expect(ox <= 0 || oy <= 0, isTrue, reason: '$a overlaps $b');
        }
      }
      // Upright: the group's frame "right" maps to screen right.
      final u = GroupFrame.around(SphereModel.axes[g]).u;
      expect(model.orientation.rotate(u).x, greaterThan(0.95));
    }
  });

  test('quaternion helpers rotate and interpolate correctly', () {
    final from = const Vec3(1, 2, 3).normalized;
    final to = const Vec3(-2, 0.5, 1).normalized;
    final q = Quat.between(from, to);
    final r = q.rotate(from);
    expect(r.dot(to), closeTo(1, 1e-9));

    final opposite = Quat.between(const Vec3(0, 0, 1), const Vec3(0, 0, -1));
    expect(opposite.rotate(const Vec3(0, 0, 1)).z, closeTo(-1, 1e-9));

    final half = Quat.identity.slerp(q, 0.5);
    expect(Quat.identity.angleTo(half),
        closeTo(Quat.identity.angleTo(q) / 2, 1e-6));
  });

  test('focusing a group eases its cluster to the front, then rests', () {
    final model = SphereModel(groups);
    for (var g = 0; g < groups.length; g++) {
      model.focus(g);
      var t = 0.0;
      while (model.isMoving && t < 5) {
        model.tick(1 / 60);
        t += 1 / 60;
      }
      expect(model.isMoving, isFalse, reason: 'settles');
      expect(model.frontGroup, g);
      final pole = model.orientation.rotate(SphereModel.axes[g]);
      expect(pole.dot(SphereModel.front), closeTo(1, 1e-3));
    }
  });

  test('a fling coasts with friction and comes to rest', () {
    final model = SphereModel(groups);
    final before = model.orientation;
    model.fling(2400, -900, 200);
    expect(model.isMoving, isTrue);
    var t = 0.0;
    while (model.isMoving && t < 10) {
      model.tick(1 / 60);
      t += 1 / 60;
    }
    expect(model.isMoving, isFalse);
    expect(t, lessThan(5));
    expect(before.angleTo(model.orientation), greaterThan(0.5));
  });

  test('dragging right turns the front of the sphere to the right', () {
    final model = SphereModel(groups)..orientation = Quat.identity;
    model.drag(20, 0, 200);
    expect(model.orientation.rotate(const Vec3(0, 0, 1)).x, greaterThan(0));
    model.orientation = Quat.identity;
    model.drag(0, 20, 200);
    expect(model.orientation.rotate(const Vec3(0, 0, 1)).y, greaterThan(0));
  });
}
