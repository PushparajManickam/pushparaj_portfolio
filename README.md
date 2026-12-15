# Pushparaj Manickam – Portfolio

[![Live site](https://img.shields.io/badge/Live%20site-2B59C3?style=for-the-badge&logo=google-chrome&logoColor=white)](https://pushparajmanickam.github.io/pushparaj_portfolio/)
[![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)

Personal portfolio of Pushparaj Manickam, Senior Flutter Developer. Built with
Flutter Web and deployed to GitHub Pages.

## Features

- **3D hero, no dependencies:** a perspective-projected particle sphere with an
  orbit of technology labels, drawn with `CustomPainter`. The portrait sits
  between the back and front layers for real depth; it leans toward the
  pointer and pauses when scrolled away.
- Scroll-triggered reveals, parallax, count-up metrics, 3D hover-tilt cards,
  active-section navigation and a scroll-progress bar.
- All motion honours the OS "reduce motion" setting.
- Sections: hero with impact metrics, about, experience timeline, filterable
  projects with long-form case studies (challenge → what I did → outcome) in
  an accessible dialog, skills, recognition, recruiter contact (copy email,
  résumé, profiles).
- Responsive at compact (<640), medium (<1024) and expanded widths.
- Light and dark themes; follows the system setting, remembers the choice.
- Accessibility: real headings and links in the web accessibility tree,
  skip-to-content, keyboard focus, readable contrast in both themes.
- Performance, measured in real Chrome and Edge: 60 fps idle with the 3D hero
  running; per-section semantics containers and paint-only motion transforms
  keep scrolling cheap with the accessibility tree on (see
  [`docs/PORTFOLIO_AUDIT.md`](docs/PORTFOLIO_AUDIT.md#8-pass-2--measured-in-real-browsers-december-2026)).
- SEO: description, Open Graph/Twitter large-image card, JSON-LD `Person`,
  sitemap, crawlable `<noscript>` summary.
- Fonts: Space Grotesk, Inter and JetBrains Mono as static, Latin-subset
  files (~250 KB total, OFL licensed, see `assets/fonts/`).

## Editing content

All copy and career facts live in
[`lib/content/portfolio_content.dart`](lib/content/portfolio_content.dart):
identity, hero text, impact metrics, roles, projects, skills, awards,
certifications and education. Sections render whatever is listed; the
certifications block stays hidden while its list is empty, and setting
`availability` to `null` hides the hero status pill. Give a project a
`caseStudy` to add a "Read case study" button; its `decisions` list (key
trade-offs) shows up in the dialog as soon as it has entries.

## Project structure

```
lib/
├── content/      # Site copy and data models (single source of truth)
├── hero/         # 3D orbit scene (maths + painters) and hero widget
├── motion/       # Scroll reveal, count-up, paint-only transform
├── navigation/   # Nav bar, section enum, mobile menu
├── sections/     # One widget per page section
├── theme/        # Tokens (palette, spacing, breakpoints, motion), ThemeData
├── widgets/      # Buttons/links, hover card, tags, section shell, grid
├── app.dart
├── main.dart
└── portfolio_page.dart   # Scroll shell, anchors, active-section tracking
test/             # Layout at 3 widths, navigation, filter, case study,
                  # clipboard, motion smoke test, PaintTransform; real fonts
                  # loaded via flutter_test_config
web/              # index.html (SEO, JSON-LD, loader), social card, manifest
docs/             # Audit and roadmap
```

## Development

The Flutter version is pinned in `.fvmrc` (3.35.3).

```bash
fvm install
fvm use
fvm flutter pub get
fvm flutter analyze
fvm flutter test
fvm flutter run -d chrome
```

Production build (same flags as CI):

```bash
fvm flutter build web --release --base-href "/pushparaj_portfolio/"
```

## Deployment

`.github/workflows/deploy.yml` runs on every push to `main`: it analyzes,
tests, builds, and publishes `build/web` to the `gh-pages` branch.

## Contact

- Portfolio: [pushparajmanickam.github.io/pushparaj_portfolio](https://pushparajmanickam.github.io/pushparaj_portfolio/)
- LinkedIn: [in/pushparajmanickam](https://www.linkedin.com/in/pushparajmanickam/)
- GitHub: [@PushparajManickam](https://github.com/PushparajManickam)
- Email: [pushparaj27091998@gmail.com](mailto:pushparaj27091998@gmail.com)
