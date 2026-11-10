import 'package:flutter/material.dart';
import 'content/portfolio_content.dart';
import 'theme/theme_controller.dart';
import 'widgets/portfolio_widgets.dart';

class PortfolioPage extends StatefulWidget {
  const PortfolioPage({super.key, required this.themeController});
  final ThemeController themeController;
  @override
  State<PortfolioPage> createState() => _PortfolioPageState();
}

class _PortfolioPageState extends State<PortfolioPage> {
  final sections = {
    for (final label in [
      'Work',
      'Experience',
      'Skills',
      'Recognition',
      'About',
      'Contact'
    ])
      label: GlobalKey()
  };

  void goTo(String name) {
    final target = sections[name]?.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(target,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic);
  }

  Widget section(String name, String number, List<Widget> children) => Padding(
        key: sections[name],
        padding: const EdgeInsets.symmetric(vertical: 42),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SectionHeading(number, name == 'Work' ? 'Selected work' : name),
          ...children,
        ]),
      );

  Widget columns(List<Widget> children, double width) {
    final count = width >= 760 ? 2 : 1;
    return Wrap(spacing: 20, runSpacing: 20, children: [
      for (final child in children)
        SizedBox(width: (width - (count - 1) * 20) / count, child: child),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final wide = MediaQuery.sizeOf(context).width >= 1000;
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 76,
        title: TextButton(
            onPressed: () => goTo('About'),
            child: const Text('PM /',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700))),
        actions: [
          if (wide)
            for (final name in ['Work', 'Experience', 'Skills', 'Contact'])
              TextButton(onPressed: () => goTo(name), child: Text(name)),
          IconButton(
            tooltip: Theme.of(context).brightness == Brightness.dark
                ? 'Switch to light theme'
                : 'Switch to dark theme',
            onPressed: () =>
                widget.themeController.toggle(Theme.of(context).brightness),
            icon: Icon(Theme.of(context).brightness == Brightness.dark
                ? Icons.light_mode_outlined
                : Icons.dark_mode_outlined),
          ),
          if (!wide)
            PopupMenuButton<String>(
              tooltip: 'Open navigation',
              icon: const Icon(Icons.menu),
              onSelected: goTo,
              itemBuilder: (_) => [
                for (final name in sections.keys)
                  PopupMenuItem(value: name, child: Text(name))
              ],
            ),
          const SizedBox(width: 16),
        ],
      ),
      body: SelectionArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1160),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: wide ? 40 : 22),
                child: LayoutBuilder(builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding:
                              EdgeInsets.only(top: wide ? 72 : 36, bottom: 48),
                          child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                    child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                      Text(
                                          'CHENNAI, INDIA  /  5+ YEARS IN MOBILE',
                                          style: TextStyle(
                                              fontSize: 12,
                                              letterSpacing: 1.4,
                                              fontWeight: FontWeight.w600,
                                              color: colors.primary)),
                                      const SizedBox(height: 24),
                                      Semantics(
                                          header: true,
                                          child: Text(PortfolioContent.name,
                                              style: TextStyle(
                                                  fontSize: wide ? 52 : 38,
                                                  height: 1.12,
                                                  fontWeight: FontWeight.w700,
                                                  letterSpacing: -1.5))),
                                      const SizedBox(height: 18),
                                      Text('Senior Flutter / Mobile Engineer',
                                          style: TextStyle(
                                              fontSize: wide ? 27 : 22,
                                              color: colors.primary,
                                              fontWeight: FontWeight.w600)),
                                      const SizedBox(height: 20),
                                      const Text(
                                          'Building production mobile apps for fintech, UPI payments, digital banking and e-commerce. Currently a Senior Flutter Developer at Dexian.',
                                          style: TextStyle(
                                              fontSize: 18, height: 1.65)),
                                      const SizedBox(height: 28),
                                      Wrap(
                                          spacing: 12,
                                          runSpacing: 12,
                                          children: [
                                            FilledButton.icon(
                                                onPressed: () => goTo('Work'),
                                                label: const Text(
                                                    'View selected work'),
                                                icon: const Icon(
                                                    Icons.arrow_downward,
                                                    size: 18)),
                                            const ExternalLink(
                                                'Download resume',
                                                PortfolioContent.resume,
                                                outlined: true),
                                          ]),
                                      const SizedBox(height: 14),
                                      const Wrap(spacing: 12, children: [
                                        ExternalLink(
                                            'GitHub', PortfolioContent.github),
                                        ExternalLink('LinkedIn',
                                            PortfolioContent.linkedin)
                                      ]),
                                    ])),
                                if (wide) ...[
                                  const SizedBox(width: 64),
                                  ClipRRect(
                                      borderRadius: BorderRadius.circular(24),
                                      child: Image.asset(
                                          'assets/images/profile_picture_0.png',
                                          width: 248,
                                          height: 300,
                                          fit: BoxFit.cover,
                                          semanticLabel:
                                              'Portrait of Pushparaj Manickam')),
                                ],
                              ]),
                        ),
                        const Divider(),
                        section('Work', '01', [
                          const Padding(
                              padding: EdgeInsets.only(bottom: 24),
                              child: Text(
                                  'Selected contributions across payments, commerce and the Flutter community. Employer work is described at a public, high level.',
                                  style: TextStyle(fontSize: 16, height: 1.6))),
                          columns([
                            for (final item in PortfolioContent.projects)
                              SurfaceCard(
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                    Text(item.context,
                                        style: TextStyle(
                                            fontSize: 11,
                                            letterSpacing: 1,
                                            fontWeight: FontWeight.w600,
                                            color: colors.primary)),
                                    const SizedBox(height: 16),
                                    Text(item.title,
                                        style: const TextStyle(
                                            fontSize: 23,
                                            fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 14),
                                    Text(item.description,
                                        style: const TextStyle(
                                            fontSize: 16, height: 1.6)),
                                    const SizedBox(height: 20),
                                    Wrap(spacing: 8, runSpacing: 8, children: [
                                      for (final tag in item.tags)
                                        Chip(
                                            label: Text(tag),
                                            visualDensity:
                                                VisualDensity.compact)
                                    ]),
                                    if (item.url != null)
                                      Padding(
                                          padding:
                                              const EdgeInsets.only(top: 12),
                                          child: ExternalLink(
                                              item.linkLabel!, item.url!)),
                                  ]))
                          ], width),
                        ]),
                        section('Experience', '02', [
                          for (final role in PortfolioContent.roles) ...[
                            Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 20),
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(role.context,
                                          style: TextStyle(
                                              color: colors.primary,
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600)),
                                      const SizedBox(height: 10),
                                      Text(role.title,
                                          style: const TextStyle(
                                              fontSize: 23,
                                              fontWeight: FontWeight.w600)),
                                      const SizedBox(height: 10),
                                      Text(role.description,
                                          style: const TextStyle(
                                              fontSize: 16, height: 1.6)),
                                    ])),
                            const Divider(),
                          ],
                        ]),
                        section('Skills', '03', [
                          columns([
                            for (final entry in PortfolioContent.skills.entries)
                              SurfaceCard(
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                    Text(entry.key,
                                        style: const TextStyle(
                                            fontSize: 19,
                                            fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 16),
                                    Wrap(spacing: 8, runSpacing: 8, children: [
                                      for (final skill in entry.value)
                                        Chip(label: Text(skill))
                                    ]),
                                  ])),
                          ], width)
                        ]),
                        section('Recognition', '04', [
                          columns([
                            const SurfaceCard(
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                  Icon(Icons.workspace_premium_outlined),
                                  SizedBox(height: 18),
                                  Text('Recognition',
                                      style: TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.w600)),
                                  SizedBox(height: 16),
                                  Text(
                                      'Neurealm Star Performer\nQ2 2024\n\nABCD EDGE Award\nSeptember 2024',
                                      style:
                                          TextStyle(fontSize: 16, height: 1.6)),
                                ])),
                            const SurfaceCard(
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                  Icon(Icons.school_outlined),
                                  SizedBox(height: 18),
                                  Text('B.Tech · Information Technology',
                                      style: TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.w600)),
                                  SizedBox(height: 16),
                                  Text(
                                      'University College of Engineering Villupuram\n2016–2020',
                                      style:
                                          TextStyle(fontSize: 16, height: 1.6)),
                                ])),
                          ], width)
                        ]),
                        section('About', '05', [
                          ConstrainedBox(
                            constraints: BoxConstraints(maxWidth: 800),
                            child: Text(
                                'I’m Pushparaj, a mobile engineer based in Chennai. Over 5+ years, I’ve worked on Flutter products across fintech, digital banking and e-commerce. My focus is on clear, maintainable app code and thoughtful mobile experiences. Outside my professional work, I share Flutter projects through my portfolio app and push_widgets package.',
                                style: TextStyle(fontSize: 19, height: 1.7)),
                          )
                        ]),
                        section('Contact', '06', [
                          const Text('Let’s talk mobile engineering.',
                              style: TextStyle(
                                  fontSize: 30, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 16),
                          const Text(
                              'For engineering opportunities and professional conversations, reach me by email or LinkedIn.',
                              style: TextStyle(fontSize: 17, height: 1.6)),
                          const SizedBox(height: 22),
                          const Wrap(spacing: 12, runSpacing: 12, children: [
                            ExternalLink(
                                'Email me', 'mailto:${PortfolioContent.email}',
                                outlined: true),
                            ExternalLink('LinkedIn', PortfolioContent.linkedin,
                                outlined: true),
                            ExternalLink('GitHub', PortfolioContent.github,
                                outlined: true),
                          ]),
                        ]),
                        const Divider(),
                        const Padding(
                            padding: EdgeInsets.symmetric(vertical: 28),
                            child: Text(
                                'Pushparaj Manickam / Built with Flutter',
                                style: TextStyle(fontSize: 13))),
                      ]);
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

