// All copy and career facts on the site live here, so content can change
// without touching UI code. Facts are taken from the bundled resume
// (assets/resume/Pushparaj_Manickam_Flutter_Developer.pdf).

/// A headline number with a short caption, e.g. "35%" / "lift in ...".
class Metric {
  const Metric(this.value, this.label);
  final String value;
  final String label;
}

class Role {
  const Role({
    required this.company,
    required this.title,
    required this.period,
    required this.domain,
    required this.highlights,
    this.metrics = const [],
    this.stack = const [],
    this.current = false,
  });

  final String company;
  final String title;
  final String period;
  final String domain;
  final List<String> highlights;
  final List<Metric> metrics;
  final List<String> stack;
  final bool current;
}

enum ProjectCategory {
  fintech('Fintech'),
  commerce('Commerce'),
  personal('Open source & personal');

  const ProjectCategory(this.label);
  final String label;
}

/// Picks the illustration drawn on a project card.
enum ProjectArt { invest, autopay, wallet, car, phone, widgets, web }

class ProjectLink {
  const ProjectLink(this.label, this.url);
  final String label;
  final String url;
}

class Project {
  const Project({
    required this.title,
    required this.context,
    required this.category,
    required this.art,
    required this.summary,
    required this.role,
    this.outcomes = const [],
    this.stack = const [],
    this.links = const [],
    this.caseStudy,
  });

  final String title;
  final String context;
  final ProjectCategory category;
  final ProjectArt art;
  final String summary;
  final String role;
  final List<Metric> outcomes;
  final List<String> stack;
  final List<ProjectLink> links;

  /// Optional long-form write-up, opened from the project card.
  final CaseStudy? caseStudy;
}

/// Problem → approach → outcome write-up for a project. Client work stays at
/// a public level of detail.
class CaseStudy {
  const CaseStudy({
    required this.challenge,
    required this.approach,
    required this.outcome,
    this.decisions = const [],
    this.recognition,
  });

  final String challenge;
  final List<String> approach;
  final String outcome;

  /// Key technical decisions and their trade-offs. Rendered only when
  /// non-empty — this is the strongest signal a reviewer looks for, so add
  /// real ones here (e.g. why a failover strategy or state approach won).
  final List<String> decisions;
  final String? recognition;
}

/// A primary technology shown as a large tile.
class CoreSkill {
  const CoreSkill(this.name, this.note);
  final String name;
  final String note;
}

/// One area of engineering expertise, backed by a result from the résumé.
class Expertise {
  const Expertise({
    required this.title,
    required this.body,
    required this.proof,
    required this.tools,
  });
  final String title;
  final String body;

  /// A concrete outcome that evidences the claim.
  final Metric proof;
  final List<String> tools;
}

enum MilestoneKind { education, role, award, credential }

/// A stop on the career journey.
class Milestone {
  const Milestone(this.date, this.title, this.detail, this.kind,
      {this.current = false});
  final String date;
  final String title;
  final String detail;
  final MilestoneKind kind;
  final bool current;
}

/// A short labelled fact for the About profile card.
class Fact {
  const Fact(this.label, this.value);
  final String label;
  final String value;
}

class Award {
  const Award(this.title, this.issuer, this.date, this.description);
  final String title;
  final String issuer;
  final String date;
  final String description;
}

class Certification {
  const Certification(this.title, this.issuer, this.year, {this.url});
  final String title;
  final String issuer;
  final String year;
  final String? url;
}

abstract final class PortfolioContent {
  // ── Identity ────────────────────────────────────────────────────────────
  static const name = 'Pushparaj Manickam';
  static const firstName = 'Pushparaj';
  static const lastName = 'Manickam';
  static const role = 'Senior Flutter Engineer';
  static const location = 'Chennai, India';

  /// Line under the name in the logo lockup.
  static const brandTagline = 'Senior Mobile Software Engineer · Flutter';

  /// Shown as a status pill in the hero. Set to null to hide it.
  // ignore: unnecessary_nullable_for_final_variable_declarations
  static const String? availability = 'Open to senior Flutter roles';

  static const email = 'pushparaj27091998@gmail.com';
  static const github = 'https://github.com/PushparajManickam';
  static const linkedin = 'https://www.linkedin.com/in/pushparajmanickam/';
  static const resume =
      'assets/assets/resume/Pushparaj_Manickam_Flutter_Developer.pdf';
  static const sourceCode =
      'https://github.com/PushparajManickam/pushparaj_portfolio';

  // ── Hero ────────────────────────────────────────────────────────────────
  static const heroLead = 'I build secure, high-scale mobile apps for';
  static const heroDomains = [
    'UPI payments',
    'digital banking',
    'mutual-fund investing',
    'e-commerce',
  ];
  static const heroBody =
      '5+ years shipping production Flutter apps for Android and iOS — from '
      'NPCI-compliant UPI AutoPay to the investing module of an app with '
      '1M+ active users. Currently a Senior Flutter Developer at Dexian.';

  /// Orbiting labels around the hero portrait.
  static const orbitLabels = [
    'Flutter',
    'Dart',
    'Kotlin',
    'Java',
    'Swift',
    'Firebase',
    'BLoC',
    'Riverpod',
  ];

  static const impact = [
    Metric('5+', 'years shipping production mobile apps'),
    Metric('1M+', 'active users on an app I helped build'),
    Metric('35%', 'lift in recurring-payment adoption'),
    Metric('2', 'awards for fintech delivery'),
  ];

  // ── About ───────────────────────────────────────────────────────────────
  static const aboutTitle = 'Engineering money-moving apps people trust.';
  static const about = [
    'I’m a mobile engineer in Chennai who has spent the last five years '
        'building Flutter products where reliability isn’t optional — UPI '
        'payments, recurring mandates, wallets and investing.',
    'I like owning a feature end to end: shaping the architecture, getting '
        'the edge cases of a payment lifecycle right, and shipping it '
        'through to the Play Store. Outside work I publish Flutter packages '
        'and apps for the community.',
  ];
  static const aboutFacts = [
    Fact('Based in', 'Chennai, India'),
    Fact('Now', 'Senior Flutter Developer at Dexian'),
    Fact('Domain', 'Fintech — UPI, wallets and investing'),
    Fact('Ships to', 'Android and iOS from one Flutter codebase'),
    Fact('Open source', 'push_widgets on pub.dev'),
    Fact('Studied', 'B.Tech, Information Technology · 2020'),
  ];

  // ── Engineering expertise ───────────────────────────────────────────────
  static const expertiseTitle = 'Where I go deep.';
  static const expertiseIntro =
      'Four areas I own end to end, each one proven in production.';
  static const expertise = [
    Expertise(
      title: 'Architecture',
      body: 'Clean Architecture, the Repository pattern and BLoC, Riverpod or '
          'Provider — structured so a team can grow a codebase without '
          'slowing down.',
      proof: Metric('40%', 'more maintainable payment modules'),
      tools: ['Clean Architecture', 'Repository pattern', 'BLoC', 'Riverpod'],
    ),
    Expertise(
      title: 'Payments domain',
      body: 'Multi-PSP UPI with Intent, Collect and Mandate flows, PPI '
          'wallets, reconciliation and the NPCI rules that govern them.',
      proof: Metric('100%', 'NPCI compliance on UPI AutoPay journeys'),
      tools: ['Multi-PSP UPI', 'UPI AutoPay', 'UPI Lite', 'PPI wallets'],
    ),
    Expertise(
      title: 'Product delivery',
      body: 'The whole lifecycle on Android and iOS: build, test, CI/CD, Play '
          'Store release and the care that follows it.',
      proof: Metric('1M+', 'active users on an app I helped ship'),
      tools: ['Widget & integration tests', 'GitHub Actions', 'Jenkins'],
    ),
    Expertise(
      title: 'Reliability',
      body: 'Error handling, failover and production troubleshooting that keep '
          'high-traffic money flows stable.',
      proof: Metric('2', 'payment providers with failover between them'),
      tools: ['Crashlytics', 'Performance Monitoring', 'Reconciliation'],
    ),
  ];

  // ── Experience ──────────────────────────────────────────────────────────
  static const roles = [
    Role(
      company: 'Dexian',
      title: 'Senior Flutter Developer',
      period: 'Nov 2025 — Present',
      domain: 'Fintech · UPI & wallets',
      current: true,
      highlights: [
        'Building secure UPI payment modules with multi-PSP integrations (ICICI Bank, Axis Bank) for high availability and failover across providers.',
        'Implemented the complete UPI transaction lifecycle — Intent, Collect and Mandate flows — with robust error handling and reconciliation logic.',
        'Designed and integrated Prepaid Payment Instrument (PPI) wallet features: wallet loading, balance management and transaction history.',
      ],
      stack: ['Flutter', 'Dart', 'UPI', 'Multi-PSP', 'PPI wallets'],
    ),
    Role(
      company: 'Neurealm (formerly GS Lab | GAVS)',
      title: 'Flutter Developer',
      period: 'Aug 2023 — Nov 2025',
      domain: 'Digital banking · Aditya Birla Capital OneApp',
      highlights: [
        'Delivered UPI AutoPay and recurring mandate journeys with 100% compliance to NPCI guidelines.',
        'Architected payment modules on Clean Architecture and the Repository pattern, improving maintainability by 40%.',
        'Implemented UPI Intent and Collect flows across multiple banking providers, plus real-time UPI Lite auto top-up and delegate payments.',
        'Architected and developed the Simpli Invest module — mutual funds, SIP management and portfolio tracking.',
      ],
      metrics: [
        Metric('+35%', 'recurring-payment adoption'),
        Metric('+25%', 'in-app payment adoption'),
        Metric('1M+', 'active users'),
      ],
      stack: [
        'Flutter',
        'Dart',
        'Clean Architecture',
        'UPI AutoPay',
        'UPI Lite'
      ],
    ),
    Role(
      company: 'Novac Technology Solutions',
      title: 'Flutter Developer',
      period: 'Jul 2021 — Jul 2023',
      domain: 'E-commerce · Automobile',
      highlights: [
        'Built a feature-rich automobile e-commerce platform with secure payments and real-time inventory tracking.',
        'Designed and implemented responsive cross-platform UI in Flutter for Android and iOS.',
        'Improved scalability, reliability and performance through optimised backend integrations and clean architecture.',
        'Led troubleshooting sessions to resolve production issues quickly; active in sprint planning, grooming and retrospectives.',
      ],
      metrics: [Metric('+25%', 'customer engagement')],
      stack: ['Flutter', 'Dart', 'REST APIs', 'Payments'],
    ),
  ];

  // ── Projects ────────────────────────────────────────────────────────────
  static const projects = [
    Project(
      title: 'Simpli Invest',
      context: 'Aditya Birla Capital OneApp · via Neurealm',
      category: ProjectCategory.fintech,
      art: ProjectArt.invest,
      summary:
          'Mutual-fund investing inside a large financial super-app: investments, SIP management and portfolio tracking.',
      role: 'Architected and developed the module in Flutter.',
      outcomes: [
        Metric('1M+', 'active users'),
        Metric('50L+', 'downloads'),
        Metric('4.3', 'Play Store rating'),
      ],
      stack: ['Flutter', 'Dart', 'Mutual funds', 'SIPs'],
      caseStudy: CaseStudy(
        challenge:
            'Bring mutual-fund investing — investments, SIPs and portfolio '
            'tracking — into a financial super-app already used by more than '
            'a million people.',
        approach: [
          'Architected the Simpli Invest module and developed it in Flutter.',
          'Built the core investing journeys: mutual-fund investments, SIP '
              'management and portfolio tracking.',
        ],
        outcome: 'Shipped inside Aditya Birla Capital’s OneApp: 1M+ active '
            'users, 50L+ downloads and a 4.3 rating on Google Play.',
      ),
    ),
    Project(
      title: 'UPI AutoPay & UPI Lite',
      context: 'Aditya Birla Capital OneApp · via Neurealm',
      category: ProjectCategory.fintech,
      art: ProjectArt.autopay,
      summary:
          'Recurring mandates, UPI Lite auto top-up and delegate payments, built to NPCI guidelines.',
      role:
          'Delivered mandate journeys and Intent & Collect flows across banks.',
      outcomes: [
        Metric('+35%', 'recurring payments'),
        Metric('+25%', 'in-app payments'),
        Metric('100%', 'NPCI compliance'),
      ],
      stack: ['Flutter', 'Dart', 'UPI', 'NPCI mandates'],
      caseStudy: CaseStudy(
        challenge: 'Recurring UPI payments have to follow NPCI’s mandate rules '
            'exactly, and work across multiple banking providers.',
        approach: [
          'Delivered UPI AutoPay and recurring mandate journeys to NPCI '
              'guidelines.',
          'Implemented UPI Intent and Collect flows across multiple banking '
              'providers.',
          'Built real-time UPI Lite auto top-up and delegate payments.',
          'Structured the payment modules on Clean Architecture and the '
              'Repository pattern, improving maintainability by 40%.',
        ],
        outcome: '+35% recurring-payment adoption and +25% in-app payment '
            'adoption, with 100% compliance to NPCI guidelines.',
        recognition: 'Star Performer of the Quarter (Q2 2024) for UPI AutoPay '
            'and BBPS integrations, and the ABCD EDGE Award (Sep 2024) for '
            'UPI Lite auto top-up and delegate payments.',
      ),
    ),
    Project(
      title: 'Multi-PSP UPI & PPI Wallet',
      context: 'Dexian · current',
      category: ProjectCategory.fintech,
      art: ProjectArt.wallet,
      summary:
          'UPI modules on ICICI and Axis PSPs with failover between providers, plus prepaid wallet loading, balances and history.',
      role: 'Implementing the full UPI lifecycle with reconciliation.',
      outcomes: [
        Metric('2', 'PSPs with failover'),
        Metric('3', 'UPI flows: Intent, Collect, Mandate'),
      ],
      stack: ['Flutter', 'Dart', 'UPI', 'PPI wallets'],
      caseStudy: CaseStudy(
        challenge: 'Keep UPI payments available even when one payment '
            'service provider (PSP) fails.',
        approach: [
          'Integrated two PSPs — ICICI Bank and Axis Bank — with failover '
              'between providers.',
          'Implemented the complete UPI transaction lifecycle: Intent, '
              'Collect and Mandate flows.',
          'Added robust error handling and reconciliation logic.',
          'Designed and integrated PPI wallet features: wallet loading, '
              'balance management and transaction history.',
        ],
        outcome: 'High availability and failover across payment providers.',
      ),
    ),
    Project(
      title: 'Automobile Commerce',
      context: 'Novac Technology Solutions',
      category: ProjectCategory.commerce,
      art: ProjectArt.car,
      summary:
          'A feature-rich e-commerce platform for automobiles with secure payments and real-time inventory tracking.',
      role: 'Built the responsive cross-platform UI and backend integrations.',
      outcomes: [Metric('+25%', 'customer engagement')],
      stack: ['Flutter', 'Dart', 'REST APIs', 'Android & iOS'],
    ),
    Project(
      title: 'Push Portfolio',
      context: 'Personal · Google Play',
      category: ProjectCategory.personal,
      art: ProjectArt.phone,
      summary:
          'My portfolio as a native Android app — professional journey, résumé and project links in an interactive design.',
      role: 'Owned the full lifecycle: design, build, release and updates.',
      stack: ['Flutter', 'Dart', 'Play Store'],
      links: [
        ProjectLink('Google Play',
            'https://play.google.com/store/apps/details?id=com.coderpush.push_potfolio'),
      ],
    ),
    Project(
      title: 'push_widgets',
      context: 'Open source · pub.dev',
      category: ProjectCategory.personal,
      art: ProjectArt.widgets,
      summary:
          'A reusable Flutter widget package with PW-prefixed components and a shared Material 3 theme for consistent UI across apps.',
      role: 'Author and maintainer; categorised widgets with an example app.',
      stack: ['Flutter', 'Dart', 'Material 3', 'pub.dev'],
      links: [
        ProjectLink('pub.dev', 'https://pub.dev/packages/push_widgets'),
      ],
    ),
    Project(
      title: 'This portfolio',
      context: 'Open source · Flutter Web',
      category: ProjectCategory.personal,
      art: ProjectArt.web,
      summary:
          'The site you’re on: Flutter Web with a dependency-free 3D hero, scroll-driven motion and a responsive design system.',
      role: 'Designed, built, tested and deployed with GitHub Actions.',
      stack: ['Flutter Web', 'CustomPainter', 'GitHub Actions'],
      links: [ProjectLink('Source', sourceCode)],
    ),
  ];

  // ── Skills ──────────────────────────────────────────────────────────────
  static const coreSkills = [
    CoreSkill('Flutter', 'Production apps since 2021'),
    CoreSkill('Dart', 'Primary language'),
    CoreSkill('Kotlin', 'Android & native'),
    CoreSkill('Java', 'Android & JVM'),
    CoreSkill('Swift', 'iOS & native'),
    CoreSkill('Firebase', 'Auth, Firestore, Crashlytics'),
  ];

  static const skillGroups = {
    'State & architecture': [
      'BLoC',
      'Riverpod',
      'Provider',
      'GetX',
      'MVVM',
      'Clean Architecture',
      'Repository pattern',
      'Dependency injection',
      'SOLID',
    ],
    'Platforms & UI': [
      'Android SDK',
      'iOS SDK',
      'Material Design',
      'Cupertino',
      'Responsive design',
      'Custom animations',
      'Google Maps',
    ],
    'APIs & cloud': [
      'REST',
      'GraphQL',
      'Firebase Auth',
      'Firestore',
      'Realtime Database',
      'Cloud Functions',
      'Crashlytics',
      'Performance Monitoring',
      'Google Cloud',
    ],
    'Payments': [
      'Multi-PSP UPI',
      'Intent & Collect',
      'UPI AutoPay mandates',
      'UPI Lite',
      'PPI wallets',
      'BBPS',
    ],
    'Data & storage': ['SQLite', 'Hive', 'SharedPreferences'],
    'Quality & delivery': [
      'Unit & widget tests',
      'Integration tests',
      'Mockito',
      'Git',
      'GitHub Actions',
      'Jenkins',
      'Play Store releases',
      'Agile Scrum',
    ],
  };

  // ── Achievements ────────────────────────────────────────────────────────
  static const awards = [
    Award(
      'Star Performer of the Quarter',
      'Neurealm (formerly GS Lab | GAVS)',
      'Q2 2024',
      'Recognised for delivering UPI AutoPay and BBPS integrations that improved app performance and customer experience.',
    ),
    Award(
      'ABCD EDGE Award',
      'Aditya Birla Capital Digital',
      'Sep 2024',
      'Honoured for fintech innovation including UPI Lite auto top-up and delegate payments.',
    ),
  ];

  // ── Career journey ──────────────────────────────────────────────────────
  static const journeyTitle = 'The road so far.';
  static const journeyIntro =
      'From an IT degree to senior engineer — the roles, and the recognition '
      'along the way.';

  /// In order. Roles and awards mirror [roles] and [awards]; a test keeps
  /// them in step.
  static const milestones = [
    Milestone(
        '2016 — 2020',
        'B.Tech, Information Technology',
        'University College of Engineering, Villupuram',
        MilestoneKind.education),
    Milestone(
        'Jul 2021',
        'Flutter Developer',
        'Novac Technology Solutions · automobile e-commerce',
        MilestoneKind.role),
    Milestone('Aug 2023', 'Flutter Developer',
        'Neurealm · Aditya Birla Capital OneApp', MilestoneKind.role),
    Milestone('Q2 2024', 'Star Performer of the Quarter',
        'Neurealm · for UPI AutoPay and BBPS delivery', MilestoneKind.award),
    Milestone(
        'Sep 2024',
        'ABCD EDGE Award',
        'Aditya Birla Capital Digital · for UPI Lite and delegate payments',
        MilestoneKind.award),
    Milestone('Nov 2025', 'Senior Flutter Developer',
        'Dexian · UPI payments and PPI wallets', MilestoneKind.role,
        current: true),
  ];

  /// Add certifications here; they join the end of the career journey.
  static const certifications = <Certification>[];

  static const education = (
    degree: 'B.Tech, Information Technology',
    school: 'University College of Engineering, Villupuram',
    years: '2016 — 2020',
  );

  // ── Contact ─────────────────────────────────────────────────────────────
  static const contactTitle = 'Hiring a senior Flutter engineer?';
  static const contactBody =
      'I’m happy to talk about senior mobile roles, payments-heavy products '
      'and Flutter architecture. Email is the fastest way to reach me.';
}
