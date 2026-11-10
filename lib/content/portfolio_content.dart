class WorkItem {
  const WorkItem(this.title, this.context, this.description, this.tags,
      {this.url, this.linkLabel});
  final String title;
  final String context;
  final String description;
  final List<String> tags;
  final String? url;
  final String? linkLabel;
}

class PortfolioContent {
  static const name = 'Pushparaj Manickam';
  static const email = 'pushparaj27091998@gmail.com';
  static const github = 'https://github.com/PushparajManickam';
  static const linkedin = 'https://www.linkedin.com/in/pushparajmanickam/';
  static const resume =
      'assets/assets/resume/Pushparaj_Manickam_Flutter_Developer.pdf';
  static const projects = [
    WorkItem(
        'Payments that fit everyday life',
        '01 / DEXIAN · FINTECH',
        'Contributing to multi-PSP UPI integrations, including ICICI and Axis, across Intent, Collect and Mandate flows, alongside PPI wallet features.',
        ['Flutter', 'Dart', 'UPI', 'PPI wallets']),
    WorkItem(
        'Banking, payments & investing',
        '02 / NEUREALM · DIGITAL BANKING',
        'Worked on UPI AutoPay, UPI Lite, delegate payments and the Simpli Invest module for Aditya Birla Capital OneApp.',
        ['Flutter', 'Dart', 'UPI AutoPay', 'Digital banking']),
    WorkItem(
        'Automobile commerce on mobile',
        '03 / NOVAC · E-COMMERCE',
        'Worked on a Flutter e-commerce automobile platform, bringing mobile development experience to an online shopping product.',
        ['Flutter', 'Dart', 'E-commerce']),
    WorkItem(
        'Building beyond the day job',
        '04 / PERSONAL · OPEN SOURCE',
        'Published a portfolio app and the push_widgets package on pub.dev. A space to share Flutter work with the developer community.',
        ['Flutter', 'Dart', 'pub.dev'],
        url: 'https://pub.dev/packages/push_widgets',
        linkLabel: 'Explore push_widgets'),
  ];
  static const roles = [
    WorkItem(
        'Senior Flutter Developer',
        'Dexian · Nov 2025–present',
        'Multi-PSP UPI integrations, Intent, Collect and Mandate flows, and PPI wallet features.',
        []),
    WorkItem(
        'Mobile development',
        'Neurealm (formerly GS Lab | GAVS) · Aug 2023–Nov 2025',
        'UPI AutoPay, UPI Lite, delegate payments and Simpli Invest for Aditya Birla Capital OneApp.',
        []),
    WorkItem(
        'Mobile development',
        'Novac Technology Solutions · Jul 2021–Jul 2023',
        'Flutter development for an e-commerce automobile platform.', []),
  ];
  // Keep this list limited to skills supported by the supplied profile.
  static const skills = {
    'Core development': ['Flutter', 'Dart', 'Mobile development'],
    'Payment integrations': [
      'Multi-PSP UPI',
      'Intent & Collect',
      'Mandates',
      'PPI wallets'
    ],
    'Product domains': ['Fintech', 'Digital banking', 'E-commerce'],
    'Community': ['Package publishing', 'pub.dev', 'Portfolio app'],
  };
}
