# PM brand kit

The monogram: a monoline **P** whose lower stem becomes the left leg of a
small-cap **M**. The M's diagonals sit at 45°, the angle of Flutter's beams. It
is drawn as one pen path (the pen lifts once), which is what the draw-on intro
animates.

Every file here is generated from `lib/brand/brand_mark.dart`. Don't edit them
by hand. Change the geometry, then regenerate:

```sh
fvm flutter test test/tool/export_brand_test.dart --dart-define=EXPORT_BRAND=true
```

`test/brand_test.dart` fails if `web/favicon.svg` or the HTML loader no longer
match the geometry.

| File | Use |
|---|---|
| `pm-lockup-on-dark.png` / `-on-light.png` | Primary logo: mark, name and tagline (transparent, 2×) |
| `pm-mark-on-dark.svg` / `-on-light.svg` | Monogram on its tile: avatars, app icons |
| `pm-monogram-on-dark.svg` / `-on-light.svg` | Monogram alone, gradient stroke: watermarks, small inline use |
| `pm-intro-on-dark.svg` / `-on-light.svg` | Animated draw-on (CSS; respects reduced motion) |

Generated into `web/`: `favicon.svg`, `favicon.png`, `icons/Icon-*.png`,
`icons/Icon-maskable-*.png`, `icons/apple-touch-icon.png` and `og-image.png`.

## Variants

- **On dark**: lavender tile `#E5D1FA → #B793EC`, ink stroke `#1C1230`.
- **On light**: deep tile `#6B3FB0 → #8655D1`, brand stroke `#E5D1FA`.
- **Favicon**: the on-light tile with a heavier stroke and a smaller bowl, an
  optical-size variant that stays legible at 16 px on light and dark tab bars.

Keep clear space of at least a quarter of the mark's width around it, and don't
recolour it outside the lavender palette.
