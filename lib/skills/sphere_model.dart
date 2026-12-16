import 'dart:math' as math;

/// A unit quaternion, just enough to turn the skill sphere: compose drags,
/// rotate points and ease between orientations without gimbal lock.
class Quat {
  const Quat(this.w, this.x, this.y, this.z);
  static const identity = Quat(1, 0, 0, 0);

  final double w, x, y, z;

  /// Rotation by [angle] radians about the unit axis ([ax], [ay], [az]).
  factory Quat.axisAngle(double ax, double ay, double az, double angle) {
    final s = math.sin(angle / 2);
    return Quat(math.cos(angle / 2), ax * s, ay * s, az * s);
  }

  /// The shortest rotation taking unit vector [from] onto unit vector [to].
  factory Quat.between(Vec3 from, Vec3 to) {
    final d = from.dot(to);
    if (d < -0.999999) {
      // Opposite: turn half a revolution about any perpendicular axis.
      var axis = const Vec3(1, 0, 0).cross(from);
      if (axis.length < 1e-6) axis = const Vec3(0, 1, 0).cross(from);
      final a = axis.normalized;
      return Quat.axisAngle(a.x, a.y, a.z, math.pi);
    }
    final c = from.cross(to);
    return Quat(1 + d, c.x, c.y, c.z).normalized;
  }

  /// The rotation taking the right-handed orthonormal frame ([u], [v], [w])
  /// onto the x, y and z axes.
  factory Quat.fromFrame(Vec3 u, Vec3 v, Vec3 w) {
    // Rows of the rotation matrix are u, v, w.
    final m00 = u.x, m01 = u.y, m02 = u.z;
    final m10 = v.x, m11 = v.y, m12 = v.z;
    final m20 = w.x, m21 = w.y, m22 = w.z;
    final trace = m00 + m11 + m22;
    if (trace > 0) {
      final s = 0.5 / math.sqrt(trace + 1);
      return Quat(0.25 / s, (m21 - m12) * s, (m02 - m20) * s, (m10 - m01) * s);
    } else if (m00 > m11 && m00 > m22) {
      final s = 2 * math.sqrt(1 + m00 - m11 - m22);
      return Quat((m21 - m12) / s, 0.25 * s, (m01 + m10) / s, (m02 + m20) / s);
    } else if (m11 > m22) {
      final s = 2 * math.sqrt(1 + m11 - m00 - m22);
      return Quat((m02 - m20) / s, (m01 + m10) / s, 0.25 * s, (m12 + m21) / s);
    }
    final s = 2 * math.sqrt(1 + m22 - m00 - m11);
    return Quat((m10 - m01) / s, (m02 + m20) / s, (m12 + m21) / s, 0.25 * s);
  }

  Quat operator *(Quat o) => Quat(
        w * o.w - x * o.x - y * o.y - z * o.z,
        w * o.x + x * o.w + y * o.z - z * o.y,
        w * o.y - x * o.z + y * o.w + z * o.x,
        w * o.z + x * o.y - y * o.x + z * o.w,
      );

  Quat get normalized {
    final l = math.sqrt(w * w + x * x + y * y + z * z);
    return Quat(w / l, x / l, y / l, z / l);
  }

  Vec3 rotate(Vec3 v) {
    // v' = v + 2w(q × v) + 2 q × (q × v), with q the vector part.
    final tx = 2 * (y * v.z - z * v.y);
    final ty = 2 * (z * v.x - x * v.z);
    final tz = 2 * (x * v.y - y * v.x);
    return Vec3(
      v.x + w * tx + (y * tz - z * ty),
      v.y + w * ty + (z * tx - x * tz),
      v.z + w * tz + (x * ty - y * tx),
    );
  }

  /// Spherical interpolation toward [o] by [t] (0..1), the short way round.
  Quat slerp(Quat o, double t) {
    var d = w * o.w + x * o.x + y * o.y + z * o.z;
    var b = o;
    if (d < 0) {
      d = -d;
      b = Quat(-o.w, -o.x, -o.y, -o.z);
    }
    if (d > 0.9995) {
      return Quat(w + (b.w - w) * t, x + (b.x - x) * t, y + (b.y - y) * t,
              z + (b.z - z) * t)
          .normalized;
    }
    final theta = math.acos(d);
    final s = math.sin(theta);
    final ka = math.sin((1 - t) * theta) / s, kb = math.sin(t * theta) / s;
    return Quat(w * ka + b.w * kb, x * ka + b.x * kb, y * ka + b.y * kb,
        z * ka + b.z * kb);
  }

  /// Angle between two orientations, radians.
  double angleTo(Quat o) {
    final d = (w * o.w + x * o.x + y * o.y + z * o.z).abs().clamp(0.0, 1.0);
    return 2 * math.acos(d);
  }
}

class Vec3 {
  const Vec3(this.x, this.y, this.z);
  final double x, y, z;

  double dot(Vec3 o) => x * o.x + y * o.y + z * o.z;
  Vec3 cross(Vec3 o) =>
      Vec3(y * o.z - z * o.y, z * o.x - x * o.z, x * o.y - y * o.x);
  double get length => math.sqrt(dot(this));
  Vec3 get normalized {
    final l = length;
    return Vec3(x / l, y / l, z / l);
  }

  Vec3 operator *(double k) => Vec3(x * k, y * k, z * k);
  Vec3 operator +(Vec3 o) => Vec3(x + o.x, y + o.y, z + o.z);
}

/// A group's pole and the two directions spanning its cap: [u] reads left
/// to right and [v] top to bottom when the group faces the reader.
class GroupFrame {
  const GroupFrame(this.u, this.v, this.axis);
  final Vec3 u, v, axis;

  factory GroupFrame.around(Vec3 axis) {
    // Keep "down" pointing down the screen where possible: start from +y
    // (or +z for the two vertical poles) and square it up.
    final down = axis.y.abs() > 0.9 ? const Vec3(0, 0, 1) : const Vec3(0, 1, 0);
    final u = down.cross(axis).normalized;
    return GroupFrame(u, axis.cross(u), axis);
  }

  /// The orientation that shows this group upright, facing [front].
  Quat get facing =>
      Quat.between(const Vec3(0, 0, 1), SphereModel.front) *
      Quat.fromFrame(u, v, axis);
}

/// One label on the sphere.
class SpherePoint {
  const SpherePoint(this.label, this.group, this.position);
  final String label;
  final int group;
  final Vec3 position;
}

/// Where the skills sit and how the sphere turns. Pure Dart, so placement
/// and motion are unit-tested without a widget.
///
/// Up to six groups each own a pole of an octahedron (±x, ±y, ±z) — 90°
/// apart, so clusters never mix — and their skills spiral out from that pole
/// over a small cap. Turning a group to the front is then a single rotation
/// of its pole onto the view direction.
class SphereModel {
  SphereModel(Map<String, List<String>> groups)
      : groupNames = groups.keys.toList(),
        points = _place(groups);

  final List<String> groupNames;
  final List<SpherePoint> points;

  static const axes = [
    Vec3(0, 0, 1), Vec3(1, 0, 0), Vec3(0, -1, 0), //
    Vec3(-1, 0, 0), Vec3(0, 1, 0), Vec3(0, 0, -1),
  ];

  /// Toward the viewer: a focused group faces straight out, so its layout
  /// is seen exactly as it was laid out.
  static const front = Vec3(0, 0, 1);

  /// Angular size of a label, as a fraction of the radius: a rough width
  /// per character and a line height, with a little padding.
  static const _charWidth = 0.031, _lineHeight = 0.1, _pad = 0.035;

  static List<SpherePoint> _place(Map<String, List<String>> groups) {
    assert(groups.length <= axes.length, 'one pole per group');
    final out = <SpherePoint>[];
    const golden = 2.399963229728653; // golden angle, radians
    for (final (g, skills) in groups.values.indexed) {
      final frame = GroupFrame.around(axes[g]);
      final n = skills.length;
      // Start from a sunflower spiral (even spacing for any count), in the
      // plane of the cap as the reader will see it...
      final cap = 0.15 * math.sqrt(n) + 0.12;
      final px = <double>[], py = <double>[];
      for (var i = 0; i < n; i++) {
        final r = cap * math.sqrt((i + 0.5) / n);
        px.add(r * math.cos(i * golden + 0.4) * 1.35); // wider than tall
        py.add(r * math.sin(i * golden + 0.4) * 0.85);
      }
      // ...then push apart any labels whose boxes overlap, along the axis
      // that frees them soonest, with a gentle pull back to the pole.
      final w = [for (final s in skills) s.length * _charWidth + _pad];
      const h = _lineHeight + _pad / 2;
      for (var iter = 0; iter < 400; iter++) {
        var moved = false;
        for (var i = 0; i < n; i++) {
          for (var j = i + 1; j < n; j++) {
            final dx = px[j] - px[i], dy = py[j] - py[i];
            final ox = (w[i] + w[j]) / 2 - dx.abs();
            final oy = h - dy.abs();
            if (ox <= 0 || oy <= 0) continue;
            moved = true;
            if (ox / (w[i] + w[j]) < oy / h) {
              final push = ox / 2 * (dx >= 0 ? 1 : -1);
              px[i] -= push;
              px[j] += push;
            } else {
              final push = oy / 2 * (dy >= 0 ? 1 : -1);
              py[i] -= push;
              py[j] += push;
            }
          }
        }
        if (!moved) break;
        for (var i = 0; i < n; i++) {
          px[i] *= 0.995;
          py[i] *= 0.995;
        }
      }
      for (var i = 0; i < n; i++) {
        // Plane → sphere, so that seen from the front (orthographically) a
        // label lands exactly where the layout put it: sin(polar) = distance.
        final polar =
            math.asin(math.sqrt(px[i] * px[i] + py[i] * py[i]).clamp(0.0, 0.9));
        final dir = polar == 0 ? 0.0 : math.atan2(py[i], px[i]);
        final p = frame.axis * math.cos(polar) +
            (frame.u * math.cos(dir) + frame.v * math.sin(dir)) *
                math.sin(polar);
        out.add(SpherePoint(skills[i], g, p));
      }
    }
    return out;
  }

  // ── Motion ────────────────────────────────────────────────────────────
  Quat orientation = Quat.axisAngle(0, 1, 0, 0.5) *
      Quat.axisAngle(1, 0, 0, -0.35); // a three-quarter view to start

  /// Angular velocity about the screen's x and y axes, radians per second.
  double spinX = 0, spinY = 0;

  Quat? _target;

  bool get isMoving =>
      _target != null || spinX.abs() > 0.01 || spinY.abs() > 0.01;

  /// Turns by a drag of ([dx], [dy]) pixels on a sphere of [radius] pixels,
  /// so the label under the finger roughly follows it.
  void drag(double dx, double dy, double radius) {
    _target = null;
    _turn(dy / radius, dx / radius);
  }

  /// Sets the coasting speed after a drag ends (pixels per second).
  void fling(double vx, double vy, double radius) {
    spinX = (vy / radius).clamp(-6.0, 6.0);
    spinY = (vx / radius).clamp(-6.0, 6.0);
  }

  /// Starts turning group [g] to the front; [instant] jumps there.
  void focus(int g, {bool instant = false}) {
    spinX = spinY = 0;
    // Always the same upright view of a group, so its layout reads cleanly.
    final target = GroupFrame.around(axes[g]).facing;
    if (instant) {
      orientation = target;
      _target = null;
    } else {
      _target = target;
    }
  }

  /// The group whose pole faces the viewer most directly.
  int get frontGroup {
    var best = 0;
    var bestZ = -2.0;
    for (var g = 0; g < groupNames.length; g++) {
      final z = orientation.rotate(axes[g]).dot(front);
      if (z > bestZ) {
        bestZ = z;
        best = g;
      }
    }
    return best;
  }

  /// Advances [dt] seconds: coasts with friction or eases to a focus target.
  void tick(double dt) {
    final target = _target;
    if (target != null) {
      orientation = orientation.slerp(target, 1 - math.exp(-dt * 7));
      if (orientation.angleTo(target) < 0.002) {
        orientation = target;
        _target = null;
      }
      return;
    }
    _turn(spinX * dt, spinY * dt);
    final friction = math.exp(-dt * 2.2);
    spinX *= friction;
    spinY *= friction;
    if (!isMoving) spinX = spinY = 0;
  }

  /// Rotates about screen axes: [ax] tilts (about x), [ay] turns (about y).
  void _turn(double ax, double ay) {
    if (ax == 0 && ay == 0) return;
    // Screen-space drag: pre-multiply, so the motion is relative to the
    // viewer rather than to the sphere's current pose. Dragging down (+y on
    // screen) brings the top toward the viewer.
    final turn = Quat.axisAngle(0, 1, 0, ay) * Quat.axisAngle(1, 0, 0, -ax);
    orientation = (turn * orientation).normalized;
  }
}
