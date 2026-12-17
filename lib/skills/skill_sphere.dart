import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../theme/tokens.dart';
import 'sphere_model.dart';

/// A draggable 3D sphere of skill labels, clustered by group.
///
/// Motion is spent only on interaction: it spins briefly when [intro] first
/// turns true, coasts after a drag, and eases a group to the front when
/// [selected] changes — then the ticker stops. Tapping a label selects its
/// group. Under reduced motion it never coasts and focus jumps.
///
/// The canvas is decorative for assistive technology: the same skills are
/// listed as text beside it, and the group buttons drive it.
class SkillSphere extends StatefulWidget {
  const SkillSphere({
    super.key,
    required this.model,
    required this.selected,
    required this.onSelect,
    this.intro = true,
  });

  final SphereModel model;
  final int selected;
  final ValueChanged<int> onSelect;
  final bool intro;

  @override
  State<SkillSphere> createState() => _SkillSphereState();
}

class _SkillSphereState extends State<SkillSphere>
    with SingleTickerProviderStateMixin {
  // Created on first use: a sphere nobody reaches never needs one.
  Ticker? _ticker;
  final _repaint = _Repaint();
  Duration _last = Duration.zero;
  bool _dragged = false;
  int? _hovered;
  Size _size = Size.zero;
  _LabelCache? _cache;

  SphereModel get _model => widget.model;
  bool get _reduced => Motion.reduced(context);

  @override
  void initState() {
    super.initState();
    _model.focus(widget.selected, instant: true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.intro && !_reduced && !_introPlayed) _playIntro();
  }

  bool _introPlayed = false;

  /// True while the intro spin runs; as it slows, the chosen group is eased
  /// to the front so the sphere always comes to rest showing it.
  bool _introSettling = false;

  void _playIntro() {
    _introPlayed = true;
    _introSettling = true;
    _model.spinY = 2.4;
    _model.spinX = 0.35;
    _dragged = false;
    _wake();
  }

  @override
  void didUpdateWidget(SkillSphere old) {
    super.didUpdateWidget(old);
    if (widget.selected != old.selected) {
      _model.focus(widget.selected, instant: _reduced);
      _wake();
    }
    if (widget.intro && !old.intro && !_reduced && !_introPlayed) {
      _playIntro();
    }
  }

  void _wake() {
    _repaint.ping();
    if (!_model.isMoving) return;
    final ticker = _ticker ??= createTicker(_tick);
    if (!ticker.isActive) {
      _last = Duration.zero;
      ticker.start();
    }
  }

  void _tick(Duration elapsed) {
    final dt = ((elapsed - _last).inMicroseconds / 1e6).clamp(0.0, 0.05);
    _last = elapsed;
    _model.tick(dt);
    if (_introSettling && _model.spinY.abs() < 0.6) {
      _introSettling = false;
      _model.focus(widget.selected);
    }
    _repaint.ping();
    if (!_model.isMoving) {
      _ticker?.stop();
      _settled();
    }
  }

  /// After a drag comes to rest, follow it: select the group now facing the
  /// reader (which also eases it neatly to the front).
  void _settled() {
    if (!_dragged) return;
    _dragged = false;
    final g = _model.frontGroup;
    if (g != widget.selected) widget.onSelect(g);
  }

  double get _radius => sphereRadius(_size);

  void _onDragUpdate(Offset delta) {
    _introSettling = false;
    _model.drag(delta.dx, delta.dy, _radius);
    _repaint.ping();
  }

  void _onDragEnd(Velocity v) {
    _dragged = true;
    if (!_reduced) {
      _model.fling(v.pixelsPerSecond.dx, v.pixelsPerSecond.dy, _radius);
    }
    _wake();
    if (!_model.isMoving) _settled(); // no coasting: settle at once
  }

  int? _labelAt(Offset local) {
    final cache = _cache;
    if (cache == null) return null;
    int? hit;
    var hitZ = -2.0;
    for (final l in projectLabels(_model, _size)) {
      if (l.z < 0) continue; // only the front half is clickable
      final tp = cache.painter(l.index, 4, false);
      final rect = Rect.fromCenter(
        center: l.offset,
        width: (tp.width + 12) * l.scale,
        height: (tp.height + 8) * l.scale,
      );
      if (rect.contains(local) && l.z > hitZ) {
        hit = l.index;
        hitZ = l.z;
      }
    }
    return hit;
  }

  @override
  void dispose() {
    _ticker?.dispose();
    _repaint.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final base = context.text.labelLarge?.copyWith(fontSize: 14) ??
        const TextStyle(fontSize: 14);
    final cache = _cache = _LabelCache.reuse(
      _cache,
      model: _model,
      style: base,
      text: p.text,
      accent: dark ? p.accent : Lavender.deep,
    );

    const pointers = {
      PointerDeviceKind.mouse,
      PointerDeviceKind.trackpad,
      PointerDeviceKind.stylus,
      PointerDeviceKind.invertedStylus,
      PointerDeviceKind.unknown,
    };

    return LayoutBuilder(builder: (context, constraints) {
      _size = constraints.biggest;
      return Semantics(
        label: 'Skill sphere. Drag to turn it; choose a group to bring '
            'its skills to the front.',
        excludeSemantics: true,
        child: MouseRegion(
          cursor: _hovered != null
              ? SystemMouseCursors.click
              : SystemMouseCursors.grab,
          onHover: (e) {
            final hit = _labelAt(e.localPosition);
            if (hit != _hovered) {
              setState(() => _hovered = hit);
              _repaint.ping();
            }
          },
          onExit: (_) {
            if (_hovered != null) {
              setState(() => _hovered = null);
              _repaint.ping();
            }
          },
          child: RawGestureDetector(
            behavior: HitTestBehavior.opaque,
            gestures: {
              // Mouse and pen turn freely. On touch only sideways drags turn
              // the sphere, so vertical swipes still scroll the page.
              PanGestureRecognizer:
                  GestureRecognizerFactoryWithHandlers<PanGestureRecognizer>(
                () => PanGestureRecognizer(supportedDevices: pointers),
                (r) => r
                  ..onUpdate = ((d) => _onDragUpdate(d.delta))
                  ..onEnd = ((d) => _onDragEnd(d.velocity)),
              ),
              HorizontalDragGestureRecognizer:
                  GestureRecognizerFactoryWithHandlers<
                      HorizontalDragGestureRecognizer>(
                () => HorizontalDragGestureRecognizer(
                    supportedDevices: {PointerDeviceKind.touch}),
                (r) => r
                  ..onUpdate = ((d) => _onDragUpdate(Offset(d.delta.dx, 0)))
                  ..onEnd = ((d) => _onDragEnd(Velocity(
                      pixelsPerSecond:
                          Offset(d.velocity.pixelsPerSecond.dx, 0)))),
              ),
              TapGestureRecognizer:
                  GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
                TapGestureRecognizer.new,
                (r) => r
                  ..onTapUp = (d) {
                    final hit = _labelAt(d.localPosition);
                    if (hit != null) {
                      widget.onSelect(_model.points[hit].group);
                    }
                  },
              ),
            },
            child: RepaintBoundary(
              child: CustomPaint(
                size: Size.infinite,
                painter: _SpherePainter(
                  model: _model,
                  cache: cache,
                  selected: widget.selected,
                  hovered: () => _hovered,
                  accent: dark ? p.accent : Lavender.deep,
                  line: p.border,
                  glow: p.accent,
                  body: p.background,
                  repaint: _repaint,
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}

class _Repaint extends ChangeNotifier {
  void ping() => notifyListeners();
}

/// A label's place on screen this frame.
class ProjectedLabel {
  const ProjectedLabel(this.index, this.offset, this.z, this.scale);
  final int index;
  final Offset offset;

  /// Depth, −1 (back) … 1 (front).
  final double z;
  final double scale;
}

/// The sphere's radius in a canvas of [size]: a little smaller on narrow
/// screens, leaving room for labels at the rim.
double sphereRadius(Size size) =>
    size.shortestSide * (size.shortestSide < 440 ? 0.35 : 0.4);

/// Label size relative to the design size, so a phone-sized sphere is not
/// crowded with desktop-sized text.
double labelFit(Size size) => (size.shortestSide / 540).clamp(0.68, 1.0);

/// Projects every label of [model] into a canvas of [size], back to front.
List<ProjectedLabel> projectLabels(SphereModel model, Size size) {
  final c = size.center(Offset.zero);
  final r = sphereRadius(size);
  final focal = r * 4;
  final fit = labelFit(size);
  final out = <ProjectedLabel>[
    for (final (i, pt) in model.points.indexed)
      () {
        final v = model.orientation.rotate(pt.position);
        final p = focal / (focal - v.z * r);
        return ProjectedLabel(i, c + Offset(v.x, v.y) * r * p, v.z,
            (0.7 + 0.38 * (v.z + 1) / 2) * p * fit);
      }(),
  ]..sort((a, b) => a.z.compareTo(b.z));
  return out;
}

/// Laid-out labels: five depth shades × plain/highlighted, built lazily and
/// kept until the theme changes, so painting never lays out text.
class _LabelCache {
  _LabelCache({
    required this.model,
    required this.style,
    required this.text,
    required this.accent,
  });

  factory _LabelCache.reuse(
    _LabelCache? old, {
    required SphereModel model,
    required TextStyle style,
    required Color text,
    required Color accent,
  }) =>
      old != null &&
              old.model == model &&
              old.style == style &&
              old.text == text &&
              old.accent == accent
          ? old
          : _LabelCache(model: model, style: style, text: text, accent: accent);

  final SphereModel model;
  final TextStyle style;
  final Color text, accent;
  final _painters = <int, TextPainter>{};

  static const shades = [0.12, 0.24, 0.55, 0.8, 1.0];

  TextPainter painter(int index, int shade, bool highlight) =>
      _painters.putIfAbsent(index * 10 + shade * 2 + (highlight ? 1 : 0), () {
        final colour = highlight ? accent : text.withValues(alpha: 0.78);
        return TextPainter(
          text: TextSpan(
            text: model.points[index].label,
            style: style.copyWith(
              color: colour.withValues(alpha: colour.a * shades[shade]),
              fontWeight: highlight ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
      });
}

class _SpherePainter extends CustomPainter {
  _SpherePainter({
    required this.model,
    required this.cache,
    required this.selected,
    required this.hovered,
    required this.accent,
    required this.line,
    required this.glow,
    required this.body,
    super.repaint,
  });

  final SphereModel model;
  final _LabelCache cache;
  final int selected;
  final int? Function() hovered;
  final Color accent, line, glow, body;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = sphereRadius(size);
    final q = model.orientation;
    final labels = projectLabels(model, size);
    final hover = hovered();

    // Back to front: far half of the guides and labels, then a frosted body
    // that veils them, then the near half on top. The veil is what keeps
    // the far side legible as "behind" instead of clutter.
    final (nearGuides, farGuides) = _guides(q, c, r);
    canvas.drawPath(
        farGuides,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = line.withValues(alpha: 0.35));
    for (final l in labels) {
      if (l.z >= 0) break; // sorted by depth
      _label(canvas, l, hover);
    }

    canvas.drawCircle(
        c, r * 1.02, Paint()..color = body.withValues(alpha: 0.62));
    canvas.drawCircle(
      c,
      r * 1.3,
      Paint()
        ..shader = ui.Gradient.radial(c.translate(-r * 0.2, -r * 0.25), r * 1.3,
            [glow.withValues(alpha: 0.14), glow.withValues(alpha: 0)]),
    );
    canvas.drawPath(
        nearGuides,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = line.withValues(alpha: 0.9));

    // The selected group's pole, with threads to its skills.
    final pole = q.rotate(SphereModel.axes[selected]);
    final poleAt = c + Offset(pole.x, pole.y) * r;
    final thread = Paint()..strokeWidth = 1;
    for (final l in labels) {
      if (model.points[l.index].group != selected || l.z < 0) continue;
      thread.color = accent.withValues(alpha: 0.3 * ((l.z + pole.z) / 2));
      canvas.drawLine(poleAt, l.offset, thread);
    }
    if (pole.z > 0) {
      canvas.drawCircle(
          poleAt, 14, Paint()..color = accent.withValues(alpha: 0.12 * pole.z));
      canvas.drawCircle(poleAt, 4 + 2 * pole.z,
          Paint()..color = accent.withValues(alpha: 0.4 + 0.6 * pole.z));
    }

    for (final l in labels) {
      if (l.z >= 0) _label(canvas, l, hover);
    }
  }

  void _label(Canvas canvas, ProjectedLabel l, int? hover) {
    final z = l.z;
    // Labels near the rim are seen edge-on and crowd together, so they
    // stay faint until they turn toward the reader.
    final shade = z < -0.4
        ? 0
        : z < 0.2
            ? 1
            : z < 0.45
                ? 2
                : z < 0.7
                    ? 3
                    : 4;
    final highlight =
        model.points[l.index].group == selected || l.index == hover;
    // Other groups step back a shade until they turn well toward the
    // reader, so the chosen cluster always reads first.
    final tp = cache.painter(l.index,
        !highlight && shade > 0 && z < 0.7 ? shade - 1 : shade, highlight);
    canvas.save();
    canvas.translate(l.offset.dx, l.offset.dy);
    canvas.scale(l.scale);
    if (l.index == hover) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
              center: Offset.zero, width: tp.width + 16, height: tp.height + 8),
          const Radius.circular(99),
        ),
        Paint()..color = accent.withValues(alpha: 0.14),
      );
    }
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
    canvas.restore();
  }

  /// Three great circles, one around each pair of poles, split into the
  /// halves facing toward and away from the viewer.
  static (Path, Path) _guides(Quat q, Offset c, double r) {
    final near = Path(), far = Path();
    for (final (a, b) in const [
      (Vec3(1, 0, 0), Vec3(0, 1, 0)),
      (Vec3(0, 1, 0), Vec3(0, 0, 1)),
      (Vec3(1, 0, 0), Vec3(0, 0, 1)),
    ]) {
      const steps = 72;
      bool? wasFront;
      for (var i = 0; i <= steps; i++) {
        final t = i / steps * 2 * math.pi;
        final v = q.rotate(Vec3(
          a.x * math.cos(t) + b.x * math.sin(t),
          a.y * math.cos(t) + b.y * math.sin(t),
          a.z * math.cos(t) + b.z * math.sin(t),
        ));
        final pt = c + Offset(v.x, v.y) * r;
        final isFront = v.z >= 0;
        final path = isFront ? near : far;
        if (wasFront != isFront) {
          path.moveTo(pt.dx, pt.dy);
        } else {
          path.lineTo(pt.dx, pt.dy);
        }
        wasFront = isFront;
      }
    }
    return (near, far);
  }

  @override
  bool shouldRepaint(_SpherePainter old) =>
      old.model != model ||
      old.cache != cache ||
      old.selected != selected ||
      old.accent != accent ||
      old.line != line ||
      old.body != body;
}
