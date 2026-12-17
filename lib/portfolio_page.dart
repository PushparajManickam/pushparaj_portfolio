import 'package:flutter/material.dart';

import 'ambient/ambient_background.dart';
import 'navigation/nav_bar.dart';
import 'sections/about_section.dart';
import 'sections/contact_section.dart';
import 'sections/experience_section.dart';
import 'sections/expertise_section.dart';
import 'sections/hero_section.dart';
import 'sections/journey_section.dart';
import 'sections/projects_section.dart';
import 'sections/skills_section.dart';
import 'theme/theme_controller.dart';
import 'theme/tokens.dart';
import 'widgets/section_seam.dart';

/// Single-page shell: owns scrolling, section anchors and the active-section
/// state; every section is its own widget under `sections/`.
class PortfolioPage extends StatefulWidget {
  const PortfolioPage({super.key, required this.themeController});
  final ThemeController themeController;

  @override
  State<PortfolioPage> createState() => _PortfolioPageState();
}

class _PortfolioPageState extends State<PortfolioPage> {
  final _scroll = ScrollController();
  final _keys = {for (final s in PageSection.values) s: GlobalKey()};
  final _active = ValueNotifier<PageSection?>(null);
  final _scrolled = ValueNotifier(false);

  /// Mouse position on the page, for the ambient cursor glow.
  final _pointer = ValueNotifier<Offset?>(null);

  /// The text selection area's focus: kept out of Tab order, where it would
  /// be an invisible stop that does nothing for keyboard users.
  final _selectionFocus = FocusNode(skipTraversal: true);

  double get _navHeight => context.windowSize.isCompact ? 64 : 76;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.dispose();
    _active.dispose();
    _scrolled.dispose();
    _pointer.dispose();
    _selectionFocus.dispose();
    super.dispose();
  }

  void _onScroll() {
    _scrolled.value = _scroll.offset > 8;
    // Active = last section whose top has passed ~40% of the viewport.
    final line = MediaQuery.sizeOf(context).height * 0.4;
    PageSection? current;
    for (final s in PageSection.values) {
      final box = _keys[s]!.currentContext?.findRenderObject() as RenderBox?;
      if (box == null || !box.attached) continue;
      if (box.localToGlobal(Offset.zero).dy <= line) current = s;
    }
    // At the very bottom the last section is always active.
    final pos = _scroll.position;
    if (pos.pixels >= pos.maxScrollExtent - 4) {
      current = PageSection.values.last;
    }
    _active.value = current;
  }

  Future<void> _animateTo(double offset) {
    final target = offset.clamp(0.0, _scroll.position.maxScrollExtent);
    if (Motion.reduced(context)) {
      _scroll.jumpTo(target);
      return Future.value();
    }
    final distance = (target - _scroll.offset).abs();
    return _scroll.animateTo(
      target,
      duration: Duration(
          milliseconds: (350 + distance * 0.12).clamp(350, 900).round()),
      curve: Curves.easeInOutCubic,
    );
  }

  void _goTo(PageSection section) {
    final box =
        _keys[section]!.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;
    final top = box.localToGlobal(Offset.zero).dy;
    _animateTo(_scroll.offset + top - _navHeight + 8);
  }

  void _goHome() => _animateTo(0);

  @override
  Widget build(BuildContext context) {
    final nav = _navHeight;
    // Each section is its own semantics container. Flutter positions semantic
    // nodes relative to their nearest container, so while the page scrolls
    // only these few section nodes move instead of every text node on the
    // page — this is what keeps scrolling smooth with the accessibility tree
    // enabled on the web.
    //
    // Each is also its own repaint boundary: a scroll repaints the scroll
    // view, which otherwise re-records every section's drawing, off-screen
    // ones included, on every scroll frame. With boundaries the recorded
    // sections are reused and only re-composited.
    Widget anchor(PageSection s, Widget child) => KeyedSubtree(
          key: _keys[s],
          child: RepaintBoundary(
            child: Semantics(
                container: true, explicitChildNodes: true, child: child),
          ),
        );

    return Scaffold(
      body: MouseRegion(
        opaque: false,
        onHover: (e) => _pointer.value = e.position,
        onExit: (_) => _pointer.value = null,
        child: Stack(children: [
          Positioned.fill(
            child: AmbientBackground(scroll: _scroll, pointer: _pointer),
          ),
          SelectionArea(
            focusNode: _selectionFocus,
            child: SingleChildScrollView(
              controller: _scroll,
              child: Column(children: [
                RepaintBoundary(
                  child: Semantics(
                    container: true,
                    explicitChildNodes: true,
                    child: HeroSection(
                      scroll: _scroll,
                      topInset: nav,
                      onViewWork: () => _goTo(PageSection.work),
                    ),
                  ),
                ),
                anchor(PageSection.about, const AboutSection()),
                const SectionSeam(),
                anchor(PageSection.expertise, const ExpertiseSection()),
                const SectionSeam(),
                anchor(PageSection.experience, const ExperienceSection()),
                const SectionSeam(),
                anchor(PageSection.work, const ProjectsSection()),
                const SectionSeam(),
                anchor(PageSection.skills, const SkillsSection()),
                const SectionSeam(),
                anchor(PageSection.journey, const JourneySection()),
                const SectionSeam(),
                anchor(PageSection.contact, const ContactSection()),
                RepaintBoundary(
                  child: Semantics(
                    container: true,
                    explicitChildNodes: true,
                    child: SiteFooter(onBackToTop: _goHome),
                  ),
                ),
              ]),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: NavBar(
              height: nav,
              scroll: _scroll,
              active: _active,
              scrolled: _scrolled,
              onSelect: _goTo,
              onHome: _goHome,
              themeController: widget.themeController,
            ),
          ),
          _SkipToContent(onActivate: () => _goTo(PageSection.about)),
        ]),
      ),
    );
  }
}

/// Keyboard-only "Skip to content" link: invisible until it receives focus,
/// and the first stop in the tab order.
class _SkipToContent extends StatefulWidget {
  const _SkipToContent({required this.onActivate});
  final VoidCallback onActivate;

  @override
  State<_SkipToContent> createState() => _SkipToContentState();
}

class _SkipToContentState extends State<_SkipToContent> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Positioned(
      left: 12,
      top: 12,
      child: IgnorePointer(
        ignoring: !_focused,
        child: Opacity(
          opacity: _focused ? 1 : 0,
          child: Focus(
            skipTraversal: true,
            onFocusChange: (v) => setState(() => _focused = v),
            child: FilledButton(
              onPressed: widget.onActivate,
              style: FilledButton.styleFrom(
                backgroundColor: p.accent,
                foregroundColor: p.onAccent,
              ),
              child: const Text('Skip to content'),
            ),
          ),
        ),
      ),
    );
  }
}
