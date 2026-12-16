import 'dart:ui';

import 'brand_mark.dart';

/// SVG renditions of the monogram, generated from [BrandGeometry] so the
/// vector files can never drift from the in-app mark. Used by the icon export
/// (`test/tool/export_brand_test.dart`); tree-shaken from the web build.
abstract final class BrandSvg {
  /// `#RRGGBB` for [c] (alpha is written separately where needed).
  static String hex(Color c) {
    final v = c.toARGB32() & 0xFFFFFF;
    return '#${v.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }

  /// One `d` attribute per pen stroke (the mark lifts the pen once).
  static List<String> strokes(BrandGeometry g) {
    final out = <List<MarkOp>>[];
    for (final op in g.ops) {
      if (op is MoveOp || out.isEmpty) out.add([]);
      out.last.add(op);
    }
    return [for (final s in out) BrandGeometry(s).toSvgPath()];
  }

  /// `web/favicon.svg`: the bold optical size on the deep tile, which stands
  /// out on both light and dark browser tab bars.
  static String favicon() =>
      mark(tone: BrandTone.onLight, geometry: BrandGeometry.pmBold);

  static String mark({
    required BrandTone tone,
    bool tile = true,
    BrandGeometry geometry = BrandGeometry.pm,
    double tileRadius = 26,
    double inset = 0,
    int? size,
    bool animated = false,
  }) {
    final c = BrandColors.of(tone);
    final w = geometry.strokeWidth;
    final dims = size == null ? '' : ' width="$size" height="$size"';
    final paths = strokes(geometry);
    final scale = (100 - inset * 2) / 100;
    final group =
        inset == 0 ? '' : ' transform="translate($inset $inset) scale($scale)"';
    final strokeAttrs = 'fill="none" stroke-width="$w" stroke-linecap="round" '
        'stroke-linejoin="round"';
    final ink = tile ? 'stroke="${hex(c.stroke)}"' : 'stroke="url(#ink)"';

    final b = StringBuffer()
      ..writeln('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"'
          '$dims role="img" aria-label="Pushparaj Manickam">')
      ..writeln('<title>Pushparaj Manickam</title>')
      ..writeln('<defs>');
    if (tile) {
      b
        ..writeln('<linearGradient id="tile" x1="0" y1="0" x2="1" y2="1">'
            '<stop offset="0" stop-color="${hex(c.tileStart)}"/>'
            '<stop offset="1" stop-color="${hex(c.tileEnd)}"/></linearGradient>')
        ..writeln('<linearGradient id="sheen" x1=".5" y1="0" x2=".5" y2=".5">'
            '<stop offset="0" stop-color="#FFFFFF" stop-opacity=".22"/>'
            '<stop offset="1" stop-color="#FFFFFF" stop-opacity="0"/>'
            '</linearGradient>')
        ..writeln('<filter id="soft" x="-20%" y="-20%" width="140%" '
            'height="140%"><feGaussianBlur stdDeviation="1.6"/></filter>');
    } else {
      b.writeln('<linearGradient id="ink" gradientUnits="userSpaceOnUse" '
          'x1="20" y1="15" x2="80" y2="85">'
          '<stop offset="0" stop-color="${hex(c.bareStart)}"/>'
          '<stop offset="1" stop-color="${hex(c.bareEnd)}"/></linearGradient>');
    }
    b.writeln('</defs>');
    if (animated) {
      // Each stroke draws on in turn; reduced motion shows the finished mark.
      b.writeln('<style>.pen{stroke-dasharray:1;stroke-dashoffset:1;'
          'animation:draw .8s cubic-bezier(.2,0,0,1) forwards}'
          '.pen2{animation-delay:.55s}'
          '.depth{opacity:0;animation:fade .4s 1.1s forwards}'
          '@keyframes draw{to{stroke-dashoffset:0}}'
          '@keyframes fade{to{opacity:1}}'
          '@media (prefers-reduced-motion:reduce){.pen,.depth{animation:none;'
          'stroke-dashoffset:0;opacity:1}}</style>');
    }
    if (tile) {
      final r = tileRadius;
      b
        ..writeln('<rect width="100" height="100" rx="$r" fill="url(#tile)"/>')
        ..writeln(
            '<rect width="100" height="100" rx="$r" fill="url(#sheen)"/>');
    }
    b.writeln('<g$group>');
    if (tile) {
      final depth = animated ? ' class="depth"' : '';
      b.writeln('<g$depth transform="translate(0 2.5)" filter="url(#soft)" '
          'stroke="${hex(c.shadow)}" stroke-opacity=".28" $strokeAttrs>'
          '${[for (final d in paths) '<path d="$d"/>'].join()}</g>');
    }
    for (final (i, d) in paths.indexed) {
      final anim =
          animated ? ' pathLength="1" class="pen${i == 0 ? '' : ' pen2'}"' : '';
      b.writeln('<path d="$d" $ink $strokeAttrs$anim/>');
    }
    b
      ..writeln('</g>')
      ..writeln('</svg>');
    return b.toString();
  }
}
