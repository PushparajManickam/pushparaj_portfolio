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
