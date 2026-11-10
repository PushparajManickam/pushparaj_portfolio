# Pushparaj Manickam – Portfolio

[![Live site](https://img.shields.io/badge/Live%20site-2B59C3?style=for-the-badge&logo=google-chrome&logoColor=white)](https://pushparajmanickam.github.io/pushparaj_portfolio/)
[![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)

Personal portfolio of Pushparaj Manickam, Senior Flutter Developer. Built with
Flutter Web and deployed to GitHub Pages.

## Features

- Responsive layout for mobile, tablet, and desktop
- Light and dark themes; follows the system setting on first visit and
  remembers the visitor's choice
- Sticky navigation with section links and a mobile menu
- Accessible markup: real headings and links in the web accessibility tree,
  visible keyboard focus, and reduced-motion support
- Material typography with no additional font dependency

## Editing content

All copy lives in [`lib/content/portfolio_content.dart`](lib/content/portfolio_content.dart):
profile, projects, roles, skill groups, awards, education, and links. Add or
remove list items there; the sections render whatever is listed.

## Project structure

```
lib/
├── content/     # Site copy and data models
├── theme/       # Design tokens, ThemeData, theme persistence
├── widgets/     # Shared layout and link components
├── app.dart
├── main.dart
└── portfolio_page.dart
test/            # Responsive layout, theme, and navigation widget tests
web/             # index.html (metadata, loader), manifest, icons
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
