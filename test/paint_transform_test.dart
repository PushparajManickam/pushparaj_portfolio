import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pushparaj_portfolio/motion/paint_transform.dart';

void main() {
  Widget host(Offset offset, VoidCallback onTap) => Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: PaintTransform.translate(
            offset: offset,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: const SizedBox(width: 40, height: 40),
            ),
          ),
        ),
      );

  testWidgets('hit testing follows the painted position', (tester) async {
    var taps = 0;
    await tester.pumpWidget(host(const Offset(100, 0), () => taps++));

    await tester.tapAt(const Offset(20, 20)); // Layout position: empty.
    expect(taps, 0);
    await tester.tapAt(const Offset(120, 20)); // Painted position.
    expect(taps, 1);
    expect(tester.getTopLeft(find.byType(SizedBox)), const Offset(100, 0));
  });

  testWidgets('semantics settle on the resting geometry', (tester) async {
    final handle = tester.ensureSemantics();
    Widget labelled(Offset offset) => Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            alignment: Alignment.topLeft,
            child: PaintTransform.translate(
              offset: offset,
              child: Semantics(
                label: 'card',
                container: true,
                child: const SizedBox(width: 40, height: 40),
              ),
            ),
          ),
        );

    await tester.pumpWidget(labelled(const Offset(0, 30)));
    await tester.pumpWidget(labelled(Offset.zero));
    final node = tester.getSemantics(find.bySemanticsLabel('card'));
    final rect = MatrixUtils.transformRect(
      node.transform ?? Matrix4.identity(),
      node.rect,
    );
    expect(rect.top, 0);
    handle.dispose();
  });
}
