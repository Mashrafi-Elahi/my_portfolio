enum BuildStage { plan, build, test, ship, defend }

extension BuildStageText on BuildStage {
  String get label => switch (this) {
        BuildStage.plan => 'Plan',
        BuildStage.build => 'Build',
        BuildStage.test => 'Test',
        BuildStage.ship => 'Ship',
        BuildStage.defend => 'Defend',
      };
}

class StageNote {
  const StageNote(this.stage, this.summary, this.tools);

  final BuildStage stage;
  final String summary;
  final String tools;
}

class PortfolioProject {
  const PortfolioProject({
    required this.number,
    required this.title,
    required this.description,
    required this.stack,
    required this.year,
    required this.status,
    this.context,
    this.team,
    this.stages = const <BuildStage>{},
    this.points = const <String>[],
    this.note,
    this.imagePath,
    this.liveUrl,
    this.liveLabel = 'Open live site',
    this.repoUrl,
  });

  final String number;
  final String title;
  final String description;
  final List<String> stack;
  final String year;
  final String status;
  final String? context;
  final String? team;
  final Set<BuildStage> stages;
  final List<String> points;
  final String? note;
  final String? imagePath;
  final String? liveUrl;
  final String liveLabel;
  final String? repoUrl;

  bool get hasLinks => liveUrl != null || repoUrl != null;
}

/// Add a project with one call. Links, image, team, stages and points are
/// optional and hide themselves when omitted, so a project without a public
/// deployment never renders a broken link.
PortfolioProject projectPreview({
  required String number,
  required String title,
  required String description,
  required List<String> stack,
  required String year,
  required String status,
  String? context,
  String? team,
  Set<BuildStage> stages = const <BuildStage>{},
  List<String> points = const <String>[],
  String? note,
  String? imagePath,
  String? liveUrl,
  String liveLabel = 'Open live site',
  String? repoUrl,
}) {
  return PortfolioProject(
    number: number,
    title: title,
    description: description,
    stack: stack,
    year: year,
    status: status,
    context: context,
    team: team,
    stages: stages,
    points: points,
    note: note,
    imagePath: imagePath,
    liveUrl: liveUrl,
    liveLabel: liveLabel,
    repoUrl: repoUrl,
  );
}

class LabProject {
  const LabProject(this.title, this.summary, this.detail);

  final String title;
  final String summary;
  final String detail;
}

class Experience {
  const Experience({
    required this.role,
    required this.org,
    required this.period,
    required this.points,
  });

  final String role;
  final String org;
  final String period;
  final List<String> points;
}

class ResultEntry {
  const ResultEntry(this.year, this.title, this.detail, {this.url});

  final String year;
  final String title;
  final String detail;
  final String? url;
}

class PortfolioData {
  static const String shortName = 'Mashrafi Elahi';
  static const String firstName = 'Mashrafi';
  static const String lastName = 'Elahi';
  static const String headline =
      'I build software with AI agents in the loop, and I build the agents too.';
  static const String intro =
      'CSE undergraduate at BUP. I plan, build, test and ship full-stack and Flutter apps on Docker, GitHub Actions and Railway, then try to break them the way CTFs taught me.';
  static const String lookingFor =
      'Open to DevOps and product roles that mix software and security.';

  static const String location = 'Dhaka, Bangladesh';
  static const String timezone = 'UTC+6';
  static const String linkedInUrl =
      'https://www.linkedin.com/in/mashrafielahi/';
  static const String githubUrl = 'https://github.com/Mashrafi-Elahi';

  /// Served from web/cv/, relative to the page's base href so it works on
  /// GitHub Pages under /my_portfolio/ and at a domain root.
  static const String cvUrl = 'cv/Mashrafi-Elahi-CV.pdf';
  static const String ctfTeamName = 'Null Script Infiltrators (N_S_I)';
  static const String ctfTeamUrl = 'https://ctftime.org/team/394081';

  static const List<StageNote> pipeline = <StageNote>[
    StageNote(
      BuildStage.plan,
      'Read the problem statement twice, then scope it',
      'Figma, research notes, user flows',
    ),
    StageNote(
      BuildStage.build,
      'Write the code with agents doing the grunt work',
      'Flutter, Next.js, Django, Go, Node',
    ),
    StageNote(
      BuildStage.test,
      'Prove it works before anyone else has to',
      'Postman, Firebase emulator rules, go test -race',
    ),
    StageNote(
      BuildStage.ship,
      'Put it on a public URL and keep it there',
      'Docker, GitHub Actions, Railway, Vercel, Cloud Run',
    ),
    StageNote(
      BuildStage.defend,
      'Attack it the way a CTF player would',
      'Burp Suite, Kali Linux, Wireshark',
    ),
  ];

  static final List<PortfolioProject> projects = <PortfolioProject>[
    projectPreview(
      number: '01',
      title: 'CoTwin',
      description:
          'A real-time workspace where a team of people and a team of AI agents build together. A director model plans, coder models implement in parallel, and a fast reviewer model checks their work.',
      stack: <String>['Rust', 'TypeScript', 'Yjs CRDT', 'WebSockets', 'Ollama'],
      year: '2026',
      status: 'In development',
      context: 'Personal product',
      stages: <BuildStage>{BuildStage.plan, BuildStage.build, BuildStage.test},
      points: <String>[
        'Director, coder and reviewer agent roles with task routing that spends no model tokens',
        'Adapters for OpenAI, Anthropic, Gemini, DeepSeek and local Ollama models',
        'Shared documents synced with Yjs over a self-hosted WebSocket server',
        'Local speech-to-text with whisper.cpp',
      ],
      note: 'Source is private while it is in development.',
    ),
    projectPreview(
      number: '02',
      title: 'Night Watch',
      description:
          'A real-time fraud rule engine for a simulated bank. Gemini turns plain-language rules into code once; every transaction decision after that runs without an LLM call.',
      stack: <String>['Go', 'Gemini', 'Docker', 'Railway'],
      year: '2026',
      status: 'Live API',
      context: 'RUET CSE Fest 2K27',
      team: 'Team Accio Tesseram',
      stages: <BuildStage>{
        BuildStage.plan,
        BuildStage.build,
        BuildStage.test,
        BuildStage.ship,
        BuildStage.defend,
      },
      points: <String>[
        'LLM kept off the hot path: rules compile once, decisions stay fast',
        'Rotates between Gemini keys when one hits its quota',
        'Race-checked Go tests and a replay tool for recorded nights',
      ],
      liveUrl: 'https://night-watch-production-7238ec73.up.railway.app/health',
      liveLabel: 'Check the live API',
      repoUrl: 'https://github.com/Mashrafi-Elahi/night-watch',
    ),
    projectPreview(
      number: '03',
      title: 'MFS Super Agent',
      description:
          'A liquidity and risk dashboard for mobile money agents who serve several providers from one counter. It forecasts cash shortfalls and explains every alert it raises.',
      stack: <String>['Next.js', 'TypeScript', 'Vercel'],
      year: '2026',
      status: 'Live',
      context: 'SUST Carnival Codex AI Hackathon',
      team: 'Team Token Crusher',
      stages: <BuildStage>{BuildStage.plan, BuildStage.build, BuildStage.ship},
      points: <String>[
        'Keeps each provider\'s e-money separate from shared physical cash',
        'Alert queue shows evidence and uncertainty, and needs a human to decide',
        'Uses synthetic data only and never moves money',
      ],
      liveUrl: 'https://superagent-web-virid.vercel.app',
      repoUrl: 'https://github.com/Mashrafi-Elahi/SUPERAGENT-WEB',
    ),
    projectPreview(
      number: '04',
      title: 'KnowledgeNest AI',
      description:
          'Upload PDFs, documents or a website and chat with them. Answers come from your own sources through retrieval-augmented generation.',
      stack: <String>[
        'Django REST',
        'ChromaDB',
        'Neon PostgreSQL',
        'OpenRouter',
        'Railway',
      ],
      year: '2026',
      status: 'Source',
      context: 'Kloud Technologies internship',
      team: 'Intern team of 6',
      stages: <BuildStage>{BuildStage.build, BuildStage.test, BuildStage.ship},
      points: <String>[
        'JWT auth, Swagger docs and Postman-tested endpoints',
        'Deployed the chat backend on Railway with ChromaDB and Neon',
      ],
      repoUrl: 'https://github.com/Mashrafi-Elahi/rag_chat',
    ),
    projectPreview(
      number: '05',
      title: 'DoctorDesk Mobile',
      description:
          'Find a nearby doctor in Bangladesh and book a visit. Search covers about 6,700 real doctor records, in Bangla, English or Banglish.',
      stack: <String>['Flutter', 'Firebase', 'Node.js', 'MongoDB'],
      year: '2026',
      status: 'Source',
      context: 'Personal project',
      stages: <BuildStage>{
        BuildStage.plan,
        BuildStage.build,
        BuildStage.test,
        BuildStage.defend,
      },
      points: <String>[
        'Nearest-doctor lookup with MongoDB geospatial queries',
        'Separate patient, doctor, chamber operator and admin roles',
        'Doctors verified against BMDC certificate records',
        'Firestore security rules covered by emulator tests',
      ],
      repoUrl: 'https://github.com/Mashrafi-Elahi/doctordesk-flutter',
    ),
    projectPreview(
      number: '06',
      title: 'CityCascade AI',
      description:
          'Simulates how a flood, fire or heatwave spreads across 19 connected Dhaka neighbourhoods, then drafts a response plan for each zone.',
      stack: <String>['Next.js', 'TypeScript', 'Leaflet', 'MongoDB', 'Gemma'],
      year: '2026',
      status: 'Source',
      context: 'AMD Developer Challenge',
      stages: <BuildStage>{BuildStage.plan, BuildStage.build},
      points: <String>[
        'Breadth-first graph engine for the cascade',
        'Editable Leaflet map of the city zones',
      ],
      repoUrl: 'https://github.com/Mashrafi-Elahi/citycascade-ai',
    ),
    projectPreview(
      number: '07',
      title: 'GovUI: myGov redesign',
      description:
          'One search box for every government service, typed or spoken in Bangla, English or Banglish. A rule-based matcher sends "passport renew korbo" to the right page, with no AI and no server.',
      stack: <String>['HTML', 'CSS', 'JavaScript'],
      year: '2026',
      status: 'In development',
      context: 'a2i UI Design Challenge 2026',
      stages: <BuildStage>{BuildStage.plan, BuildStage.build},
      points: <String>[
        'WCAG AA contrast, 44px targets, keyboard and screen-reader support',
        'Text size and contrast controls, and a reduced-motion layout',
      ],
      note:
          'A concept redesign, not an official government website. Source is private until judging ends.',
    ),
    projectPreview(
      number: '08',
      title: 'Cha Ride',
      description:
          'A short film you can play, set in a Bengali riverside bazaar: a rider on a giant Hargila stork, a cup of cha, and a mango that will not sit still.',
      stack: <String>['JavaScript', 'Canvas', 'GitHub Pages'],
      year: '2026',
      status: 'Live',
      context: 'Personal project',
      stages: <BuildStage>{BuildStage.build, BuildStage.ship},
      liveUrl: 'https://mashrafi-elahi.github.io/cha-ride/',
      liveLabel: 'Play it',
      repoUrl: 'https://github.com/Mashrafi-Elahi/cha-ride',
    ),
    projectPreview(
      number: '09',
      title: 'DoctorDesk Web',
      description:
          'The first DoctorDesk: doctor search, wait-time reviews, anonymous questions and booking. I owned the Node and Express backend.',
      stack: <String>['Node.js', 'Express', 'MongoDB', 'Firebase Auth'],
      year: '2026',
      status: 'Live',
      context: 'CSE-3208 course project',
      team: 'Group 03',
      stages: <BuildStage>{BuildStage.build, BuildStage.ship},
      imagePath: 'assets/images/project_doctordesk.png',
      liveUrl: 'https://docdesk-1e4cc.web.app',
      repoUrl: 'https://github.com/Mashrafi-Elahi/Doctor-Desk',
    ),
  ];

  static const List<LabProject> labProjects = <LabProject>[
    LabProject(
      'Smart Conveyor Belt',
      'Adjusts motor speed from current readings, stops on a jam and sorts items by weight into two bins.',
      'Arduino Uno, C++. Computer Interfacing Lab, team of 4.',
    ),
    LabProject(
      'AlterGuard',
      'A window alarm that only stays off when a phone fingerprint check passes over Bluetooth.',
      'Arduino Nano, logic gates. Digital Logic Design Lab, team of 5.',
    ),
  ];

  static const List<Experience> experience = <Experience>[
    Experience(
      role: 'Software Intern',
      org: 'Kloud Technologies Limited, Dhaka',
      period: 'Jul 2026',
      points: <String>[
        'Four weeks of industrial training on AI-assisted development, covering testing, security and deployment.',
        'Built a Django REST backend with JWT auth and Swagger docs, and worked on a React and TypeScript admin dashboard with the team.',
        'Deployed the KnowledgeNest RAG chat backend on Railway, and worked with Docker, Vercel and Google Cloud Run.',
      ],
    ),
  ];

  static const List<ResultEntry> results = <ResultEntry>[
    ResultEntry(
      '2026',
      'NASA Space Apps Challenge',
      'Quarterfinalist, still in progress',
    ),
    ResultEntry(
      '2026',
      'NSU Cybernauts CTF',
      'Ranked 35th onsite with Team Yeagerist BUP',
    ),
    ResultEntry('2026', 'BCS ICT CTF', 'Ranked 42nd with Team I_S_I'),
    ResultEntry(
      '2026',
      'Grameenphone FutureMakers',
      'Semifinalist with Team Olive for a mobile wallet fraud-protection idea',
    ),
    ResultEntry(
      '2026',
      'Codex Community AI Hackathon',
      'Built MFS Super Agent with Team Token Crusher at SUST Carnival',
    ),
    ResultEntry(
      '2025',
      'Solvio AI Hackathon',
      'Top 100 nationally, hosted by Sheba XYZ',
    ),
  ];

  static const List<String> education = <String>[
    'B.Sc. in Computer Science and Engineering, Bangladesh University of Professionals, session 2022-23',
    'SSC and HSC, BAF Shaheen College Dhaka',
  ];

  static const List<String> community = <String>[
    'Joint Secretary, IEEE Computer Society BUP Student Branch Chapter',
    'Volunteer, three-month dengue prevention and cleanliness campaign with YVA (Prottyashi), 2026',
  ];

  static const List<String> certifications = <String>[
    'Mobile Development with Flutter, Ostad, 2025',
    'Aspire Leaders Program, Aspire Institute, cohort 3 graduate, 2025',
  ];

  static const Map<String, String> skills = <String, String>{
    'Languages': 'Dart, Python, TypeScript, JavaScript, Go, C, C++, Java',
    'Apps': 'Flutter, React, Next.js, Node.js, Express, Django REST',
    'Data': 'MongoDB, PostgreSQL, MySQL, Firebase, ChromaDB',
    'Ship': 'Docker, GitHub Actions, Railway, Vercel, Google Cloud Run',
    'Security': 'Kali Linux, Burp Suite, Wireshark, CTF',
  };
}
