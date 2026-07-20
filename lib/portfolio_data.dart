class BackendPreview {
  const BackendPreview({
    required this.title,
    required this.summary,
    required this.points,
  });

  final String title;
  final String summary;
  final List<String> points;
}

class PortfolioProject {
  const PortfolioProject({
    required this.number,
    required this.title,
    required this.description,
    required this.stack,
    required this.year,
    required this.status,
    this.imagePath,
    this.liveUrl,
    this.liveLabel = 'OPEN LIVE',
    this.repoUrl,
    this.codeImagePath,
    this.backend,
    this.templateLabel,
  });

  final String number;
  final String title;
  final String description;
  final List<String> stack;
  final String? imagePath;
  final String year;
  final String status;

  /// Optional fields are rendered only when supplied.
  final String? liveUrl;
  final String liveLabel;
  final String? repoUrl;
  final String? codeImagePath;
  final BackendPreview? backend;
  final String? templateLabel;

  /// Compatibility aliases for the archived first-pass UI in `main.dart`.
  List<String> get tags => stack;
  String? get githubUrl => repoUrl;

  bool get hasLinks => liveUrl != null || repoUrl != null;
  bool get hasTechnicalPreview => codeImagePath != null || backend != null;
}

class PortfolioSignal {
  const PortfolioSignal({
    required this.kind,
    required this.title,
    required this.summary,
    required this.period,
    this.url,
    this.actionLabel,
  });

  final String kind;
  final String title;
  final String summary;
  final String period;
  final String? url;
  final String? actionLabel;

  bool get isRenderable => title.trim().isNotEmpty && summary.trim().isNotEmpty;
}

/// Add another project with one call. Screenshots, live URLs, source URLs,
/// code images, and backend notes are all optional and hide themselves when
/// omitted, so unfinished deployments never create broken UI.
PortfolioProject projectPreview({
  required String number,
  required String title,
  required String description,
  required List<String> stack,
  required String year,
  required String status,
  String? imagePath,
  String? liveUrl,
  String liveLabel = 'OPEN LIVE',
  String? repoUrl,
  String? codeImagePath,
  BackendPreview? backend,
  String? templateLabel,
}) {
  return PortfolioProject(
    number: number,
    title: title,
    description: description,
    stack: stack,
    year: year,
    status: status,
    imagePath: imagePath,
    liveUrl: liveUrl,
    liveLabel: liveLabel,
    repoUrl: repoUrl,
    codeImagePath: codeImagePath,
    backend: backend,
    templateLabel: templateLabel,
  );
}

class PortfolioData {
  static const String name = 'MASHRAFI\nELAHI';
  static const String shortName = 'Mashrafi Elahi';
  static const String role =
      'FINAL-YEAR CSE • FULL-STACK ENGINEER • CTF PLAYER WITH N_S_I';
  static const String intro =
      'I build useful web and app products from frontend to infrastructure, with a security mindset and a bias toward shipping.';

  static const String location = 'Dhaka, Bangladesh · Available remotely';
  static const String linkedInUrl =
      'https://www.linkedin.com/in/mashrafielahi/';
  static const String githubUrl = 'https://github.com/Mashrafi-Elahi';
  // TODO(cv): replace this placeholder with the hosted résumé URL once CVHere ships.
  static const String cvUrl = githubUrl;
  static const String primaryContactUrl = linkedInUrl;
  static const String ctfTeamName = 'Null Script Infiltrators (N_S_I)';
  static const String ctfTeamUrl = 'https://ctftime.org/team/394081';

  // TODO(launch): Promote CVHere and add “Co-founder, Xerzen Studio” only
  // after their public launches.

  static const List<String> identityLines = <String>[
    'Full-stack engineer.',
    'Flutter product builder.',
    'CTF player with N_S_I.',
    'Security-minded problem solver.',
    'You imagine it. I build it.',
  ];

  static const List<String> skills = <String>[
    'React',
    'Next.js',
    'TypeScript',
    'Node.js',
    'Express',
    'Flutter',
    'Dart',
    'Python / FastAPI',
    'MongoDB',
    'Supabase / Postgres',
    'Firebase',
    'Docker',
    'Tailwind CSS',
    'Kali Linux',
    'Burp Suite',
  ];

  /// A compact horizontal activity rail. Add writing only after a real article
  /// has a public title and URL; blank or incomplete entries never render.
  static const List<PortfolioSignal> currentSignals = <PortfolioSignal>[
    PortfolioSignal(
      kind: 'BUILD / PRODUCT',
      title: 'CVHere',
      summary:
          'A Flutter web product for publishing an existing résumé PDF at a memorable username URL, with private storage and link insights.',
      period: 'IN DEVELOPMENT',
      url: 'https://github.com/Mashrafi-Elahi/cvhere',
      actionLabel: 'VIEW SOURCE',
    ),
    PortfolioSignal(
      kind: 'PROFILE / RESUME',
      title: 'See CV',
      summary:
          'Full résumé — experience, coursework, and CTF results in one place.',
      period: 'UPDATED 2026',
      url: cvUrl,
      actionLabel: 'VIEW CV',
    ),
    PortfolioSignal(
      kind: 'BUILD / HACKATHON',
      title: 'CityCascade AI',
      summary:
          'A Dhaka disaster-propagation simulator and response planner built for the AMD Developer Challenge.',
      period: 'CASE STUDY',
      url:
          'https://lablab.ai/ai-hackathons/amd-developer/cascadecity-ai/cascadecity-ai',
      actionLabel: 'OPEN CASE STUDY',
    ),
    PortfolioSignal(
      kind: 'STUDY / ACADEMIC',
      title: 'CSE Undergraduate at BUP',
      summary:
          'Studying software engineering, systems, security, algorithms, and databases.',
      period: 'UNDERGRADUATE',
    ),
  ];

  /// The single project registry rendered by the frontend. Add or reorder one
  /// [projectPreview] call; optional fields are handled by the preview dialog.
  static final List<PortfolioProject> projects = <PortfolioProject>[
    projectPreview(
      number: '01',
      title: 'CityCascade AI',
      description:
          'An interactive Dhaka disaster simulator that propagates flood, fire, and heatwave impact across 19 neighborhoods, then creates zone-specific emergency response plans.',
      stack: <String>[
        'Next.js 16',
        'React 19',
        'TypeScript',
        'Leaflet',
        'MongoDB',
        'BFS Engine',
        'Gemma',
      ],
      year: 'HACKATHON',
      status: 'Case study',
      liveUrl:
          'https://lablab.ai/ai-hackathons/amd-developer/cascadecity-ai/cascadecity-ai',
      liveLabel: 'OPEN CASE STUDY',
      repoUrl: 'https://github.com/Mashrafi-Elahi/citycascade-ai',
      backend: const BackendPreview(
        title: 'Simulation + response engine',
        summary:
            'A custom breadth-first graph engine models how a disaster cascades between connected city zones before the AI response layer generates neighborhood-specific actions.',
        points: <String>[
          '19 connected Dhaka neighborhoods',
          'Flood, fire, and heatwave propagation',
          'Interactive Leaflet map editing',
          'Gemma-assisted emergency planning',
        ],
      ),
      templateLabel: 'DISASTER INTELLIGENCE / MIT',
    ),
    projectPreview(
      number: '02',
      title: 'DoctorDesk',
      description:
          'A Bangladesh-focused doctor discovery and appointment platform with location-aware search, wait-time reviews, anonymous Q&A, booking, and verified doctor profile claiming.',
      stack: <String>[
        'HTML / CSS / JS',
        'Node.js',
        'Express',
        'MongoDB',
        'Mongoose',
        'Firebase Auth',
        'MVC',
      ],
      imagePath: 'assets/images/project_doctordesk.png',
      year: 'CSE-3208',
      status: 'Live',
      liveUrl: 'https://docdesk-1e4cc.web.app',
      repoUrl: 'https://github.com/Mashrafi-Elahi/Doctor-Desk',
      backend: const BackendPreview(
        title: 'Backend Developer · Group 03',
        summary:
            'My role in this BUP academic team project focused on the Node/Express backend and the product data flow.',
        points: <String>[
          'Express routes for doctors, bookings, reviews, and claims',
          'MongoDB models with Mongoose',
          'Firebase authentication and admin boundary',
          'Location search and appointment workflow',
        ],
      ),
      templateLabel: 'ACADEMIC TEAM PROJECT / BACKEND',
    ),
  ];

  /// Compatibility views for the archived first-pass UI. The active portfolio
  /// renders [projects] directly from `portfolio_app.dart`.
  static List<PortfolioProject> get featuredProjects => projects;
  static const List<PortfolioProject> moreProjects = <PortfolioProject>[];

  static const List<Map<String, String>> experience = <Map<String, String>>[
    <String, String>{
      'period': 'UNDERGRADUATE',
      'role': 'CSE Undergraduate at BUP',
      'detail':
          'Studying software engineering, systems, security, algorithms, and databases.',
    },
    <String, String>{
      'period': 'CTF PLAYER',
      'role': 'Null Script Infiltrators · N_S_I',
      'detail':
          'Competing and practicing web exploitation, reverse engineering, reconnaissance, and forensics with the BUP academic team.',
    },
  ];
}
