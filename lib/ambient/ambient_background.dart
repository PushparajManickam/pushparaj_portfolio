import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../theme/tokens.dart';
import '../widgets/section_shell.dart';
import 'ambient_field.dart';

/// The full-page ambient layer behind every section: parallax aurora, a
/// particle constellation that parts around the cursor, and a cursor glow.
///
/// Flutter Web redraws the whole page on any animated frame, so this layer
/// never animates on its own: scrolling or moving the pointer wakes it, and
/// its ticker stops about a second after the visitor stops. Under reduced
/// motion it never ticks; it only repaints the aurora as the page scrolls.
class AmbientBackground extends StatefulWidget {
  const AmbientBackground({
    super.key,
    required this.scroll,
    required this.pointer,
  });

  final ScrollController scroll;

  /// Pointer position in the page's (viewport) coordinates.
  final ValueListenable<Offset?> pointer;

  @override
  State<AmbientBackground> createState() => _AmbientBackgroundState();
}

class _AmbientBackgroundState extends State<AmbientBackground>
    with SingleTickerProviderStateMixin {
  final _field = AmbientField();
  // Created on first wake; never from dispose(), where looking up the
  // TickerMode ancestor is no longer allowed.
  Ticker? _ticker;
  Duration _last = Duration.zero;
  bool _reduced = false;

  @override
  void initState() {
    super.initState();
    widget.scroll.addListener(_onScroll);
    widget.pointer.addListener(_onPointer);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !widget.scroll.hasClients) return;
      final pos = widget.scroll.position;
      _field
        ..syncScroll(pos.pixels, pos.maxScrollExtent)
        ..repaint();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = Motion.reduced(context);
    if (_reduced) {
      _ticker?.stop();
      _field.setPointer(null);
      _field.glowOpacity = 0;
    }
  }

  @override
  void didUpdateWidget(AmbientBackground old) {
    super.didUpdateWidget(old);
    if (old.scroll != widget.scroll) {
      old.scroll.removeListener(_onScroll);
      widget.scroll.addListener(_onScroll);
    }
    if (old.pointer != widget.pointer) {
      old.pointer.removeListener(_onPointer);
      widget.pointer.addListener(_onPointer);
    }
  }

  void _onScroll() {
    final s = widget.scroll;
    if (!s.hasClients) return;
    final pos = s.position;
    final max = pos.hasContentDimensions ? pos.maxScrollExtent : 0.0;
    if (_reduced) {
      _field
        ..syncScroll(pos.pixels, max)
        ..repaint();
    } else {
      _field.scrollTo(pos.pixels, max);
      _wake();
    }
  }

  void _onPointer() {
    if (_reduced) return;
    _field.setPointer(widget.pointer.value);
    _wake();
  }

  void _wake() {
    final ticker = _ticker ??= createTicker(_onTick);
    if (ticker.isActive) return;
    _last = Duration.zero;
    ticker.start();
  }

  void _onTick(Duration elapsed) {
    final dt = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    if (!_field.tick(dt)) _ticker?.stop();
  }

  @override
  void dispose() {
    widget.scroll.removeListener(_onScroll);
    widget.pointer.removeListener(_onPointer);
    _ticker?.dispose();
    _field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final count = switch (context.windowSize) {
      WindowSize.expanded => 84,
      WindowSize.medium => 56,
      WindowSize.compact => 34,
    };
    return ExcludeSemantics(
      child: IgnorePointer(
        child: RepaintBoundary(
          child: LayoutBuilder(builder: (context, constraints) {
            _field.resize(constraints.biggest, count);
            return CustomPaint(
              size: constraints.biggest,
              painter: AmbientPainter(
                field: _field,
                palette: p,
                dark: dark,
                parallax: !_reduced,
                contentWidth: kContentMaxWidth,
                repaint: _field,
              ),
            );
          }),
        ),
      ),
    );
  }
}
