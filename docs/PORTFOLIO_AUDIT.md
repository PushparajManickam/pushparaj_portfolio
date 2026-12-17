# Portfolio audit & roadmap — December 2026

Scope: every file in `lib/`, `test/`, `web/`, `pubspec.yaml`, `analysis_options.yaml`,
`.github/workflows/deploy.yml`, bundled assets, and the bundled resume PDF (used as
the source of truth for all career facts).

Baseline before changes: `flutter analyze` clean, 4/4 tests passing, Flutter 3.35.3 (FVM).

---

## 1. What exists today

| Area | State |
|---|---|
| Architecture | 7 Dart files, ~585 lines. One `PortfolioPage` whose `build()` is ~300 lines and holds all six sections inline. `section()` / `columns()` helper methods instead of widgets. |
| Content | `portfolio_content.dart` holds projects, roles, skills; hero copy, recognition, education, about and contact copy are hard-coded in the page. |
| Theme | Material 3 seeded from `#2B59C3`, light/dark with persisted toggle. No type scale: ~15 ad-hoc `fontSize` literals. Default Roboto. |
| Sections | Hero · Selected work · Experience · Skills · Recognition · About · Contact · footer. |
| Navigation | AppBar text buttons (4 of 6 sections on desktop), popup menu on mobile, `ensureVisible` smooth scroll. Logo jumps to *About*, not the top. No active-section indicator. |
| Motion | None (besides scroll). |
| Web shell | Good: meta description, OG/Twitter tags, canonical, theme-aware loader, `<noscript>` fallback, manifest. |
| Tests | Theme persistence + layout/navigation at 375/768/1440 px. |
| CI | Analyze → test → build → deploy to `gh-pages`. |

## 2. Recruiter-lens assessment — does it read as *Senior*?

**No — the site undersells the resume.** A recruiter spends 6–10 seconds on the hero and
skims headings. Today they see a name, a title and two paragraphs; nothing proves seniority.

| Signal a hiring manager looks for | On the resume | On the site |
|---|---|---|
| Quantified impact | +35% recurring-payment adoption, +25% in-app payment adoption, +40% maintainability, app with 1M+ active users / 50L+ downloads / 4.3★ | **Absent** |
| Architecture ownership | "Architected Simpli Invest", Clean Architecture + Repository pattern for payment modules | **Absent** |
| Depth of stack | BLoC, Riverpod, Provider, Kotlin, Swift, Firebase, GraphQL, testing, CI/CD | Only "Flutter, Dart, Mobile development" |
| Exact titles | Flutter Developer / Mobile App Developer | "Mobile development" (placeholder) |
| Shipped products | Push Portfolio on Google Play, `push_widgets` on pub.dev | Play Store app not linked |
| Regulated-domain credibility | NPCI-compliant UPI AutoPay, multi-PSP failover, reconciliation | Partially |

## 3. Issues by priority

### P0 — content & credibility
1. Hero has no proof points (years, scale, awards). Add an impact strip.
2. Experience uses placeholder titles and one-line summaries; resume has 3–5 strong bullets each.
3. Skills omit the stack that signals seniority (state management, architecture, testing, CI/CD, native languages).
4. Projects are not "showcased": no visual, no outcome, no role, no links beyond one.

### P1 — UX & visual design
5. No visual identity or memorable moment; the landing view is plain text on a flat surface.
6. Inconsistent typography (ad-hoc sizes, no scale, default font).
7. Desktop nav hides Skills/Recognition/About; logo targets About; no active state.
8. Portrait hidden on mobile/tablet; no personal presence on small screens.
9. "About" sits after Recognition — the story should come early.
10. Contact is three generic buttons; no copy-email, no clear recruiter CTA.

### P1 — architecture & maintainability
11. Monolithic `build()`; helper methods returning widgets defeat const and rebuild scoping.
12. Copy split between content file and page — editing a fact means touching UI code.
13. Unused dependencies: `font_awesome_flutter`, `cupertino_icons`, `web` (never imported).

### P2 — performance, SEO, a11y
14. `profile_picture_0.png` is 225 KB for a ~250 px display; `favicon.png` is a 512 px, 21 KB file.
15. OG image is the square logo with `twitter:card=summary`; no 1200×630 social card.
16. No JSON-LD `Person` schema, `robots.txt` or `sitemap.xml` — Flutter renders to canvas, so crawlers rely entirely on the HTML shell.
17. No visible keyboard-focus styling beyond defaults; no skip-to-content.
18. Stray untracked `icon.png` (120 KB) at repo root.

### Not issues (keep)
- Persisted theme + pre-paint theme script in `index.html` (no flash of wrong theme).
- `ensureSemantics()` on web: costs some DOM work but exposes headings/links to assistive tech and text selection. Keep.
- Reduced-motion awareness in scroll; responsive tests at three widths.

## 4. What makes a top developer portfolio in 2026

Drawn from widely referenced engineer portfolios (e.g. Brittany Chiang, Lee Robinson,
Josh Comeau, Bruno Simon) and hiring-manager guidance:

- **Clarity in 5 seconds:** who, what level, which domain, proof — then a single primary CTA.
- **Impact over adjectives:** metrics, scale, ownership verbs ("architected", "led").
- **Case-study cards:** problem → role → outcome → stack, rather than tag clouds.
- **One signature visual moment** (a 3D object, shader, or generative scene) used once, in the
  hero, never fighting readability; everything else is calm, precise micro-interaction.
- **Dark-first, high-contrast palette** with one accent gradient; generous whitespace; one
  display face + one text face on a strict type scale.
- **Motion with purpose:** scroll-reveal, hover depth, cursor-aware light; honours
  `prefers-reduced-motion`; pauses when off-screen.
- **Recruiter utilities:** resume download, copy-email, availability status, LinkedIn/GitHub.
- **Technical credibility of the site itself** — for a Flutter engineer, the portfolio *is* a
  code sample: clean architecture, tests, CI, Lighthouse-friendly shell.

## 5. 3D options in Flutter Web

| Option | Verdict |
|---|---|
| Three.js via `HtmlElementView` | Real WebGL, but adds a JS bundle, platform-view compositing cost, pointer-event conflicts with Flutter, and the site stops being "pure Flutter". Rejected. |
| `flutter_cube` / `three_dart` packages | Heavy, low maintenance, slow on web. Rejected. |
| Fragment shaders (`FragmentProgram`) | Excellent for backgrounds; GLSL toolchain + web renderer caveats. Future option. |
| **CustomPainter + `Matrix4` perspective projection** | Zero dependencies, ~150 lines, 60 fps, fully controllable, pointer-reactive. **Chosen** for a 3D particle orbit/globe in the hero, plus perspective tilt on cards. |

## 6. Roadmap

| Phase | Goal | Key changes |
|---|---|---|
| **1. Architecture & content** | Maintainable base, truthful rich content | Split into `sections/` widgets; single content source from resume; remove unused deps; fix nav (all sections, logo → top, active indicator). |
| **2. Design system & hero** | Memorable first impression | Tokens (spacing, radii, palette, gradients), bundled subset fonts on a type scale, new hero with identity, impact metrics, CTAs and portrait. |
| **3. 3D & motion** | Premium interactivity | Pointer-reactive 3D particle sphere (CustomPainter), parallax, scroll-reveal, hover tilt/glow cards, animated gradient; reduced-motion + off-screen pause. |
| **4. Sections** | Showcase depth | Impact/About, experience timeline, case-study project cards, grouped skills with core-stack emphasis, achievements & education (certifications slot), recruiter contact block with copy-email. |
| **5. Performance, SEO, a11y** | Fast, discoverable, accessible | Optimised images, social card, JSON-LD, robots/sitemap, focus styles, tests for new behaviour. |

Each phase ends with `flutter analyze`, `flutter test` and a release web build.

## 7. Facts needing confirmation

- **Java**: requested to be highlighted but not on the resume (resume lists Dart, Kotlin, Swift).
- **Certifications**: none on the resume; the section is data-driven and hidden while empty.
- **Metrics** (35%, 25%, 40%, 1M+ users): taken from the public resume; confirm they are cleared to publish.
- **Project screenshots**: employer apps are confidential, so cards use stylised device visuals; real Play Store screenshots of Push Portfolio can be dropped in.
- **Case-study trade-offs**: `CaseStudy.decisions` is empty for every project because only the engineer knows the real trade-offs (e.g. why a given state-management or PSP-failover design). The dialog shows a "Key decisions" section as soon as it is filled in.
- **"50L+" downloads**: the résumé's lakh notation; "5M+" reads more clearly to non-Indian recruiters.

## 8. Pass 2 — measured in real browsers (December 2026)

Pass 1 was checked with `flutter test` and golden screenshots only. Pass 2 drives
the **release build** in real Chrome and Edge (puppeteer-core, GPU on: ANGLE /
Intel Iris Xe D3D11), served under the production base path, and measures frame
pacing with `requestAnimationFrame`: idle for 3 s, then a scroll through the page
(mouse-wheel on desktop, real touch-swipe gestures on a 390×844 @3x phone).

### Finding: scrolling was janky, and the cause was the accessibility tree

Desktop scrolled at ~30 fps with ~50 frames over 33 ms. Instead of guessing, each
suspect was switched off in its own build and measured twice:

| Variant (desktop, 1440×900) | Scroll fps | Janky frames |
|---|---|---|
| Pass-1 build | 32 | 46–48 |
| Links as plain buttons (no platform views) | 32 | 35–47 |
| No hero backdrop | 31–32 | 41–45 |
| No card shadows | 33 | 38–42 |
| No 3D orbit | 32 | 38–44 |
| No `SelectionArea` | 32–33 | 39–40 |
| **Semantics not forced on** | **54–55** | **5–9** |
| Everything above off | 56 | 3–4 |

Only one factor mattered: `SemanticsBinding.ensureSemantics()`. Flutter Web mirrors
the accessibility tree into DOM nodes, and scrolling the page re-sent geometry for
every node on every frame. Url_launcher's `Link` platform views (13 on desktop)
cost nothing measurable, so they stay: they give real `<a>` elements with
middle-click, "open in new tab" and the URL in the status bar.

### Fixes (keeping the accessibility tree on)

1. **One semantics container per section** (`portfolio_page.dart`) with
   `explicitChildNodes`: Flutter positions semantic nodes relative to their nearest
   container, so while scrolling only ~8 section nodes move instead of every text
   node. The DOM still carries all 14 headings and the full text.
2. **Tag lists announce once** (`TagWrap`): one node reading "Flutter, Dart, UPI"
   instead of one per chip — also a better screen-reader experience.
3. **`PaintTransform`** (`lib/motion/paint_transform.dart`): reveal lift, orbit
   parallax and card tilt move the child in paint and hit-testing only. The stock
   `Transform` marked the whole subtree's semantics dirty on every frame. Semantics
   resync when the transform settles back to identity. Unit-tested.
4. **No full-hero `saveLayer`s**: the backdrop's `ShaderMask` fade and the dot
   grid's `dstIn` mask were replaced by a background-coloured gradient and per-row
   alpha. This is what took idle (orbit animating) to a steady 60 fps, and it
   matters most on high-density phones.

### Result (release build, same machine, two runs each)

| Scenario | Pass 1 | Pass 2 |
|---|---|---|
| Desktop Chrome, idle | 49–55 fps | **60 fps** |
| Desktop Chrome, wheel scroll | 30–32 fps, 44–52 janky | **43–45 fps, 22–23 janky** |
| Phone 390×844 @3x, idle | 39–41 fps | **60 fps** |
| Phone 390×844 @3x, touch scroll | 25–26 fps, 48–51 janky | **42–43 fps, 19–26 janky** |
| Tablet 768, scroll | — | 45 fps |
| Edge desktop, scroll (dark / light) | — | 42 / 43 fps |
| Console errors / failed requests | 0 / 0 | 0 / 0 |

Absolute numbers depend on hardware and power state. Re-run later on battery
(Windows power throttling), again interleaved: pass 1 scrolled at 15–19 fps
(idle 31–35) and pass 2 at 30–35 fps (idle at the frame cap) on both desktop and
phone. The gain holds, and is larger on a constrained device.

The remaining gap to ~55 fps is the price of keeping the accessibility tree on.
Flutter's default is the opposite trade (semantics off until a screen reader
presses a hidden "Enable accessibility" button). This site keeps it on so that
screen readers work with no extra step and the text, headings and links are in
the DOM for crawlers. To switch to the default, delete the `ensureSemantics()`
call in `main.dart`.

### Transfer (cold load, uncompressed as served locally)

~4.2 MB: app 2.57 MB (`main.dart.js` 2.29 MB, fonts, portrait), CanvasKit 1.6 MB
and Roboto 62 KB from Google's CDN (CanvasKit always loads Roboto as its fallback
font). GitHub Pages serves gzip, so the app part is much smaller on the wire.

### Wasm

`flutter build web --wasm` is not adopted yet. GitHub Pages cannot send the
COOP/COEP headers that multi-threaded skwasm needs, so it would run
single-threaded; the measured bottleneck (semantics DOM work) is not
Dart-execution bound, so the gain would be small for the deployment risk.
Revisit if the site moves to a host that can set headers.

### Content added in pass 2 — case studies

Research on what hiring managers read (2–3 deep write-ups beat many thin cards;
problem → approach → outcome; anonymised client work is fine) led to an optional
`CaseStudy` on `Project`, opened from a "Read case study" button into an
accessible dialog (Esc / close button / barrier, selectable text, instant under
reduced motion). Three case studies — Simpli Invest, UPI AutoPay & UPI Lite,
Multi-PSP UPI & PPI Wallet — use only facts from the résumé. Simpli Invest's
stack no longer claims patterns the résumé doesn't attribute to it.

Sources: underdog.io/blog/software-engineer-portfolio ·
mentorcruise.com/blog/how-to-build-a-portfolio-that-gets-hiring-managers-to-care ·
dice.com/career-advice/how-to-create-a-project-portfolio-that-will-actually-land-you-a-job ·
docs.flutter.dev/platform-integration/web/wasm · pub.dev/packages/url_launcher_web/changelog
