import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../content/portfolio_content.dart';
import '../theme/theme_controller.dart';
import '../theme/tokens.dart';
import '../widgets/buttons.dart';
import '../widgets/section_shell.dart';

/// Sections reachable from the navigation, in page order.
enum PageSection {
  about('About'),
  experience('Experience'),
  work('Work'),
  skills('Skills'),
  recognition('Recognition'),
  contact('Contact');

  const PageSection(this.label);
  final String label;
}

/// Floating top bar. Turns solid once the page scrolls, shows the active
/// section, and draws a thin scroll-progress line along its bottom edge.
class NavBar extends StatelessWidget {
  const NavBar({
    super.key,
    required this.height,
    required this.scroll,
    required this.active,
    required this.scrolled,
    required this.onSelect,
    required this.onHome,
    required this.themeController,
  });

  final double height;
  final ScrollController scroll;
  final ValueListenable<PageSection?> active;
  final ValueListenable<bool> scrolled;
  final ValueChanged<PageSection> onSelect;
  final VoidCallback onHome;
  final ThemeController themeController;

  Future<void> _openMenu(BuildContext context) async {
    final picked = await showGeneralDialog<PageSection>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Close navigation',
      barrierColor: Colors.black.withValues(alpha: 0.4),
      transitionDuration:
          Motion.reduced(context) ? Duration.zero : Motion.medium,
      pageBuilder: (context, _, __) => _MobileMenu(active: active.value),
      transitionBuilder: (context, animation, _, child) {
        final curved =
            CurvedAnimation(parent: animation, curve: Motion.emphasized);
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween(begin: const Offset(0, -0.04), end: Offset.zero)
                .animate(curved),
            child: child,
          ),
        );
      },
    );
    if (picked != null) onSelect(picked);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    // Six links + résumé need ~1100 px; below that use the menu.
    final wide = MediaQuery.sizeOf(context).width >= 1180;
    final dark = Theme.of(context).brightness == Brightness.dark;

    return ValueListenableBuilder<bool>(
      valueListenable: scrolled,
      builder: (context, isScrolled, child) => AnimatedContainer(
        duration: Motion.medium,
        height: height,
        decoration: BoxDecoration(
          color: isScrolled
              ? p.background.withValues(alpha: 0.97)
              : p.background.withValues(alpha: 0),
          border: Border(
            bottom: BorderSide(
              color: isScrolled ? p.border : p.border.withValues(alpha: 0),
            ),
          ),
        ),
        child: child,
      ),
      child: Stack(children: [
        ContentWidth(
          child: Row(children: [
            _Logo(onTap: onHome),
            const Spacer(),
            if (wide)
              ValueListenableBuilder<PageSection?>(
                valueListenable: active,
                builder: (context, current, _) => Row(children: [
                  for (final s in PageSection.values)
                    _NavLink(
                      label: s.label,
                      selected: s == current,
                      onTap: () => onSelect(s),
                    ),
                ]),
              ),
            const SizedBox(width: 8),
            IconButton(
              tooltip: dark ? 'Switch to light theme' : 'Switch to dark theme',
              onPressed: () =>
                  themeController.toggle(Theme.of(context).brightness),
              icon: AnimatedSwitcher(
                duration: Motion.medium,
                transitionBuilder: (child, anim) =>
                    RotationTransition(turns: anim, child: child),
                child: Icon(
                  dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                  key: ValueKey(dark),
                ),
              ),
            ),
            if (wide) ...[
              const SizedBox(width: 8),
              ExternalLink(
                url: PortfolioContent.resume,
                builder: (context, open) => OutlinedButton(
                  onPressed: open,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 14),
                    side: BorderSide(color: p.accent.withValues(alpha: 0.6)),
                    foregroundColor: p.accent,
                  ),
                  child: const Text('Résumé'),
                ),
              ),
            ] else
              IconButton(
                tooltip: 'Open navigation',
                onPressed: () => _openMenu(context),
                icon: const Icon(Icons.menu_rounded),
              ),
          ]),
        ),
        // Scroll progress.
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: ListenableBuilder(
            listenable: scroll,
            builder: (context, _) {
              final pos = scroll.hasClients ? scroll.position : null;
              final progress = pos == null ||
                      !pos.hasContentDimensions ||
                      pos.maxScrollExtent <= 0
                  ? 0.0
                  : (pos.pixels / pos.maxScrollExtent).clamp(0.0, 1.0);
              return Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: progress,
                  child: Container(
                    height: 2,
                    decoration: BoxDecoration(gradient: p.accentGradient),
                  ),
                ),
              );
            },
          ),
        ),
      ]),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      label: '${PortfolioContent.name}, back to top',
      button: true,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: p.accentGradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'PM',
                style: context.text.titleMedium?.copyWith(
                  fontFamily: Fonts.display,
                  fontWeight: FontWeight.w700,
                  color: p.onAccent,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              PortfolioContent.firstName,
              style: context.text.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ]),
        ),
      ),
    );
  }
}

class _NavLink extends StatefulWidget {
  const _NavLink({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_NavLink> createState() => _NavLinkState();
}

class _NavLinkState extends State<_NavLink> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final lit = widget.selected || _hover;
    return Semantics(
      selected: widget.selected,
      child: TextButton(
        onPressed: widget.onTap,
        onHover: (v) => setState(() => _hover = v),
        style: TextButton.styleFrom(
          foregroundColor: lit ? p.text : p.muted,
          overlayColor: Colors.transparent,
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(widget.label),
          const SizedBox(height: 4),
          AnimatedContainer(
            duration: Motion.medium,
            curve: Motion.emphasized,
            height: 2,
            width: widget.selected ? 18 : (_hover ? 10 : 0),
            decoration: BoxDecoration(
              gradient: p.accentGradient,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ]),
      ),
    );
  }
}

class _MobileMenu extends StatelessWidget {
  const _MobileMenu({required this.active});
  final PageSection? active;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Align(
      alignment: Alignment.topCenter,
      child: Material(
        color: p.background,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    tooltip: 'Close navigation',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ),
                for (final (i, s) in PageSection.values.indexed)
                  InkWell(
                    onTap: () => Navigator.of(context).pop(s),
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 14, horizontal: 8),
                      child: Row(children: [
                        Text('0${i + 1}',
                            style: context.text.labelMedium
                                ?.copyWith(color: p.accent)),
                        const SizedBox(width: 18),
                        Text(
                          s.label,
                          style: context.text.headlineMedium?.copyWith(
                            color: s == active ? p.accent : p.text,
                          ),
                        ),
                      ]),
                    ),
                  ),
                const SizedBox(height: 16),
                ExternalLink(
                  url: PortfolioContent.resume,
                  builder: (context, open) => GradientButton(
                    label: 'Download résumé',
                    icon: Icons.description_outlined,
                    onPressed: open,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
