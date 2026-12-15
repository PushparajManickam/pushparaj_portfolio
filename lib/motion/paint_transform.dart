import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Moves [child] on screen without re-sending it to the accessibility tree
/// on every frame.
///
/// Paints and hit-tests exactly like [Transform], but a new [transform] only
/// repaints. The stock [Transform] also marks semantics dirty, and on Flutter
/// Web that means DOM work for the whole subtree on every frame of a
/// scroll-linked parallax, a reveal or a hover tilt — measurably the biggest
/// cost of scrolling this page with the accessibility tree enabled.
///
/// Semantics are refreshed whenever the transform settles back to identity,
/// so assistive technology always ends up with the resting geometry. Use it
/// only for transient, decorative motion.
class PaintTransform extends SingleChildRenderObjectWidget {
  const PaintTransform({
    super.key,
    required this.transform,
    this.alignment = Alignment.center,
    super.child,
  });

  /// A paint-only translation by [offset].
  PaintTransform.translate({super.key, required Offset offset, super.child})
      : transform = Matrix4.translationValues(offset.dx, offset.dy, 0),
        alignment = Alignment.topLeft;

  final Matrix4 transform;

  /// The origin of [transform], relative to the child's size.
  final Alignment alignment;

  @override
  RenderPaintTransform createRenderObject(BuildContext context) =>
      RenderPaintTransform(transform, alignment);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderPaintTransform renderObject,
  ) {
    renderObject
      ..transform = transform
      ..alignment = alignment;
  }
}

/// The render object behind [PaintTransform].
class RenderPaintTransform extends RenderProxyBox {
  RenderPaintTransform(this._transform, this._alignment);

  Matrix4 _transform;
  set transform(Matrix4 value) {
    if (value == _transform) return;
    final wasIdentity = _transform.isIdentity();
    _transform = value;
    markNeedsPaint();
    if (value.isIdentity() && !wasIdentity) markNeedsSemanticsUpdate();
  }

  Alignment _alignment;
  set alignment(Alignment value) {
    if (value == _alignment) return;
    _alignment = value;
    markNeedsPaint();
  }

  Matrix4 get _effective {
    if (_alignment == Alignment.topLeft) return _transform;
    final origin = _alignment.alongSize(size);
    return Matrix4.translationValues(origin.dx, origin.dy, 0)
      ..multiply(_transform)
      ..translateByDouble(-origin.dx, -origin.dy, 0, 1);
  }

  // Like RenderTransform: the child decides whether it is hit, because the
  // untransformed bounds say nothing about where it is drawn.
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      hitTestChildren(result, position: position);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      result.addWithPaintTransform(
        transform: _effective,
        position: position,
        hitTest: (result, position) =>
            super.hitTestChildren(result, position: position),
      );

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null) return;
    final transform = _effective;
    final translation = MatrixUtils.getAsTranslation(transform);
    if (translation != null) {
      layer = null;
      super.paint(context, offset + translation);
      return;
    }
    final det = transform.determinant();
    if (det == 0 || !det.isFinite) {
      layer = null;
      return;
    }
    layer = context.pushTransform(
      needsCompositing,
      offset,
      transform,
      super.paint,
      oldLayer: layer is TransformLayer ? layer! as TransformLayer : null,
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) =>
      transform.multiply(_effective);
}
