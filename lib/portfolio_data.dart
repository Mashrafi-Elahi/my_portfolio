enum ProjectGroup { hackathon, internship, own, academic }

extension ProjectGroupText on ProjectGroup {
  int get shownFirst => this == ProjectGroup.hackathon ? 3 : 1;

  String get label => switch (this) {
        ProjectGroup.hackathon => 'Hackathons and challenges',
        ProjectGroup.internship => 'Internship',
        ProjectGroup.own => 'Own projects',
        ProjectGroup.academic => 'Academic',
      };
}

class RoleShot {
  const RoleShot(this.role, this.summary, this.imagePath);

  final String role;
  final String summary;
  final String imagePath;
}

class PortfolioProject {
  const PortfolioProject({
    required this.number,
    required this.title,
    required this.description,
    required this.stack,
    required this.year,
    required this.status,
    required this.group,
    this.context,
    this.team,
    this.points = const <String>[],
    this.note,
    this.imagePath,
    this.roles = const <RoleShot>[],
    this.sample,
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
  final ProjectGroup group;
  final String? context;
  final String? team;
  final List<String> points;
  final String? note;
  final String? imagePath;
  final List<RoleShot> roles;
  final String? sample;
  final String? liveUrl;
  final String liveLabel;
  final String? repoUrl;

  bool get hasLinks => liveUrl != null || repoUrl != null;
}

/// Add a project with one call. Links, image, team and log are
/// optional and hide themselves when omitted, so a project without a public
/// deployment never renders a broken link.
PortfolioProject projectPreview({
  required String number,
  required String title,
  required String description,
  required List<String> stack,
  required String year,
  required String status,
  required ProjectGroup group,
  String? context,
  String? team,
  List<String> points = const <String>[],
  String? note,
  String? imagePath,
  List<RoleShot> roles = const <RoleShot>[],
  String? sample,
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
    group: group,
    context: context,
    team: team,
    points: points,
    note: note,
    imagePath: imagePath,
    roles: roles,
    sample: sample,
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

/// A blog post or academic note. With a [url] it opens where it was published.
/// Without one, [paragraphs] are shown on this site at `/#/notes/slug`.
class Note {
  const Note({
    required this.slug,
    required this.title,
    required this.summary,
    required this.date,
    this.url,
    this.paragraphs = const <String>[],
  });

  final String slug;
  final String title;
  final String summary;
  final String date;
  final String? url;
  final List<String> paragraphs;
}

/// Who did the work on an AI project.
class AiShelf {
  const AiShelf(this.title, this.summary,
      [this.projects = const <LabProject>[]]);

  final String title;
  final String summary;
  final List<LabProject> projects;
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
      'AI engineer who builds mobile apps and rarely skips a hackathon.';
  static const String intro =
      'I turn ideas into working products with Flutter and AI. CSE undergraduate at Bangladesh University of Professionals, batch\u00A0of\u00A023.';
  static const List<String> about = <String>[
    'I\'m Mashrafi, an AI engineer from Dhaka. I plan, build and ship apps and backends, with AI inside the product and AI agents helping me build it.',
    'I\'m a regular at hackathons and competitions, from RUET and SUST to NASA Space Apps. I also played CTFs, so I tend to ask how something breaks before I call it finished.',
  ];
  static const String ambition =
      'I want to be the engineer who can take an AI product from idea to launch and keep it secure. Mobile app security is what I\'m learning next.';
  static const String lookingFor =
      'Open to DevOps and product roles that mix software and security.';

  static const String location = 'Dhaka, Bangladesh';
  static const String linkedInUrl =
      'https://www.linkedin.com/in/mashrafielahi/';
  static const String githubUrl = 'https://github.com/Mashrafi-Elahi';

  /// The project shown big at the top of Projects. Change it when a newer one ships.
  static const String latestProjectNumber = '01';
  static PortfolioProject get latestProject => projects
      .firstWhere((PortfolioProject p) => p.number == latestProjectNumber);

  /// Served from web/cv/, relative to the page's base href so it works on
  /// GitHub Pages under /my_portfolio/ and at a domain root.
  static const String cvUrl = 'cv/Mashrafi-Elahi-CV.pdf';
  static const String ctfTeamName = 'Null Script Infiltrators (N_S_I)';
  static const String ctfTeamUrl = 'https://ctftime.org/team/394081';

  static final List<PortfolioProject> projects = <PortfolioProject>[
    projectPreview(
      number: '01',
      title: 'DoctorDesk Mobile',
      group: ProjectGroup.academic,
      description:
          'Find a doctor in Bangladesh, book a visit and follow the queue from your phone.',
      stack: <String>['Flutter', 'Cloud Firestore', 'Firebase Auth', 'Gemini'],
      points: const <String>[
        'One app, four roles: patient, doctor, desk operator and admin',
        'More than 6,000 doctors to search, even offline',
        'Search by symptom in English, Bangla or Banglish, with Gemini as backup',
      ],
      imagePath: 'assets/images/projects/doctordesk-role-patient.webp',
      roles: const <RoleShot>[
        RoleShot('Patient', 'Books a visit and watches the queue move',
            'assets/images/projects/doctordesk-role-patient.webp'),
        RoleShot('Doctor', 'Runs every chamber from one place',
            'assets/images/projects/doctordesk-role-doctor.webp'),
        RoleShot('Desk operator', 'Confirms requests and calls the next token',
            'assets/images/projects/doctordesk-role-operator.webp'),
        RoleShot('Admin', 'Checks doctors and appoints moderators',
            'assets/images/projects/doctordesk-role-admin.webp'),
      ],
      year: '2026',
      status: 'Source',
      context: 'University project',
      note: 'Real screens with sample data. Not endorsed by BMDC.',
      repoUrl: 'https://github.com/Mashrafi-Elahi/doctordesk_mobile',
    ),
    projectPreview(
      number: '02',
      title: 'Night Watch',
      group: ProjectGroup.hackathon,
      description:
          'An AI-assisted fraud engine for a simulated bank. Gemini turns rules written in plain English into exact logic, and a Go engine applies that logic to every transaction.',
      stack: <String>['Go', 'Gemini', 'Docker', 'Railway'],
      points: const <String>[
        'Kept AI out of money decisions: it reads the rules, plain Go applies them',
        'Every number and quoted value in a rule is checked against what Gemini returned',
        'Requests move between models and keys when one is slow or over its limit',
        'go test -race, plus a replay tool for recorded nights',
        'Docker image on Railway with /health and /decide endpoints',
        'Malformed or unknown requests get a typed 400 error, never a guess',
      ],
      sample:
          'TRANSFER 15,000 Taka\nto a new payee,\n15 min after a SIM swap\n\n200 HOLD\nACCOUNT_TAKEOVER',
      year: '2026',
      status: 'Live API',
      context: 'RUET CSE Fest 2K27',
      team:
          'Team Accio Tesseram. My part: the AI rule reader, backend and deployment',
      liveUrl: 'https://night-watch-production-7238ec73.up.railway.app',
      liveLabel: 'Check the live API',
      repoUrl: 'https://github.com/Mashrafi-Elahi/night-watch',
    ),
    projectPreview(
      number: '03',
      title: 'CoTwin',
      group: ProjectGroup.own,
      description:
          'A real-time workspace where a team of people and a team of AI agents build together. A director model plans, coder models implement in parallel, and a fast reviewer model checks their work.',
      stack: <String>['Rust', 'TypeScript', 'Yjs CRDT', 'WebSockets', 'Ollama'],
      points: const <String>[
        'Split the work between director, coder and reviewer agents',
        'Routes tasks by quota and capability without spending model tokens',
        'Adapters for OpenAI, Anthropic, Gemini, DeepSeek and Ollama',
        'Shared documents synced with Yjs over a self-hosted WebSocket server',
        'Alerts when the tester and builder roles get mixed up',
      ],
      imagePath: 'assets/images/projects/cotwin.jpg',
      year: '2026',
      status: 'In development',
      context: 'Personal product',
      note: 'Source is private while it is in development.',
    ),
    projectPreview(
      number: '04',
      title: 'MFS Super Agent',
      group: ProjectGroup.hackathon,
      description:
          'A liquidity and risk dashboard for mobile money agents who serve several providers from one counter. It forecasts cash shortfalls and explains every alert it raises.',
      stack: <String>['Next.js', 'TypeScript', 'Vercel'],
      points: const <String>[
        'Kept each provider\'s e-money separate from shared physical cash',
        'Alert queue that shows its evidence and uncertainty to a human',
        'Synthetic data only, and it never moves money',
        'Next.js on Vercel, proxying the backend to avoid CORS problems',
      ],
      imagePath: 'assets/images/projects/mfs-super-agent.jpg',
      year: '2026',
      status: 'Live',
      context: 'SUST Carnival Codex AI Hackathon',
      team: 'Team Token Crusher. My part: the web dashboard',
      note:
          'The free backend can take a minute to wake up. Until then the page shows sample data.',
      liveUrl: 'https://superagent-web-virid.vercel.app',
      repoUrl: 'https://github.com/Mashrafi-Elahi/SUPERAGENT-WEB',
    ),
    projectPreview(
      number: '05',
      title: 'KnowledgeNest AI',
      group: ProjectGroup.internship,
      description:
          'Upload PDFs, documents or a website and chat with them. Answers come from your own sources through retrieval-augmented generation.',
      stack: <String>[
        'Django REST',
        'ChromaDB',
        'Neon PostgreSQL',
        'OpenRouter',
        'Railway',
      ],
      points: const <String>[
        'Django REST API with JWT auth and Swagger docs',
        'Retrieval over uploaded PDF, DOCX, TXT and website sources',
        'Endpoints tested in Postman',
        'Chat backend on Railway with ChromaDB and Neon PostgreSQL',
      ],
      imagePath: 'assets/images/projects/knowledgenest.jpg',
      year: '2026',
      status: 'Source',
      context: 'Kloud Technologies internship',
      team:
          'team of 6. My part: sign-in, the summary API and the Railway deployment',
      repoUrl: 'https://github.com/Mashrafi-Elahi/rag_chat',
    ),
    projectPreview(
      number: '10',
      title: 'Travel Agency Dashboard',
      group: ProjectGroup.internship,
      description:
          'An admin dashboard for a travel agency: packages, bookings, customer inquiries, payments and reviews in one place.',
      stack: <String>['React', 'TypeScript', 'Vite', 'Tailwind CSS'],
      points: const <String>[
        'Search and filter packages by category and status',
        'Changing a booking updates revenue and pending work at once',
        'Works on desktop, tablet and phone',
      ],
      imagePath: 'assets/images/projects/travel-dashboard.jpg',
      year: '2026',
      status: 'Source',
      context: 'Kloud Technologies internship',
      team: 'team of 6. My part: the app shell and merging the modules',
      note: 'A frontend with sample data.',
      repoUrl: 'https://github.com/Mashrafi-Elahi/travel-_agency',
    ),
    projectPreview(
      number: '11',
      title: 'Chatbot API',
      group: ProjectGroup.internship,
      description:
          'A Django REST backend for an AI chatbot, with accounts, chat sessions, message history and usage tracking.',
      stack: <String>['Python', 'Django REST', 'JWT', 'Swagger'],
      points: const <String>[
        'Sign-up, login and password reset with JWT',
        'Chat sessions with saved history and usage per user',
        '60 automated tests, with Swagger docs for every endpoint',
      ],
      sample:
          'POST /login/\nGET /chat-sessions/\nGET /ai-usage/\n\nmanage.py test\n60 tests, OK',
      year: '2026',
      status: 'Source',
      context: 'Kloud Technologies internship',
      note:
          'Replies come from a mock AI. The work here is the accounts, chat history and tests.',
      repoUrl: 'https://github.com/Mashrafi-Elahi/chatbot-drf/tree/dev',
    ),
    projectPreview(
      number: '06',
      title: 'CityCascade AI',
      group: ProjectGroup.hackathon,
      description:
          'Simulates how a flood, fire or heatwave spreads across 19 connected Dhaka neighbourhoods, then drafts a response plan for each zone.',
      stack: <String>['Next.js', 'TypeScript', 'Leaflet', 'MongoDB', 'Gemma'],
      points: const <String>[
        'Modelled 19 Dhaka neighbourhoods as a connected graph',
        'Breadth-first engine spreads flood, fire or heatwave impact',
        'Editable Leaflet map, with Gemma drafting each zone\'s response plan',
      ],
      imagePath: 'assets/images/projects/citycascade.jpg',
      year: '2026',
      status: 'Source',
      context: 'AMD Developer Challenge',
      repoUrl: 'https://github.com/Mashrafi-Elahi/citycascade-ai',
    ),
    projectPreview(
      number: '07',
      title: 'GovUI: myGov redesign',
      group: ProjectGroup.hackathon,
      description:
          'One search box for every government service, typed or spoken in Bangla, English or Banglish. A rule-based matcher sends "passport renew korbo" to the right page, with no AI and no server.',
      stack: <String>['HTML', 'CSS', 'JavaScript'],
      points: const <String>[
        'Studied myGov\'s directory of 7,664 offices and 3,035 websites',
        'Rule-based Bangla, English and Banglish matcher with no AI or server',
        'WCAG AA contrast, 44px targets, keyboard and screen-reader support',
      ],
      imagePath: 'assets/images/projects/govui.jpg',
      year: '2026',
      status: 'In development',
      context: 'a2i UI Design Challenge',
      note:
          'A concept redesign, not an official government website. Source is private until judging ends.',
    ),
    projectPreview(
      number: '08',
      title: 'Cha Ride',
      group: ProjectGroup.own,
      description:
          'A short film you can play, set in a Bengali riverside bazaar: a rider on a giant Hargila stork, a cup of cha, and a mango that will not sit still.',
      stack: <String>['JavaScript', 'Canvas', 'GitHub Pages'],
      points: const <String>[
        'Canvas short film with faceless, culturally careful characters',
        'Static site on GitHub Pages',
      ],
      imagePath: 'assets/images/projects/cha-ride.jpg',
      year: '2026',
      status: 'Live',
      context: 'Hobby project',
      liveUrl: 'https://mashrafi-elahi.github.io/cha-ride/',
      liveLabel: 'Play it',
      repoUrl: 'https://github.com/Mashrafi-Elahi/cha-ride',
    ),
    projectPreview(
      number: '09',
      title: 'DoctorDesk Web',
      group: ProjectGroup.academic,
      description:
          'The first DoctorDesk: doctor search, wait-time reviews, anonymous questions and booking. I wrote the Node and Express backend.',
      stack: <String>['Node.js', 'Express', 'MongoDB', 'Firebase Auth'],
      points: const <String>[
        'Express routes for doctors, bookings, reviews and claims',
        'MongoDB models with Mongoose, and Firebase sign-in',
        'Frontend on Firebase Hosting',
      ],
      imagePath: 'assets/images/projects/doctordesk-web.jpg',
      year: '2026',
      status: 'Frontend only',
      context: 'Course project',
      team: 'Group 03',
      liveUrl: 'https://docdesk-1e4cc.web.app',
      liveLabel: 'Open the frontend',
      note:
          'The hosted page is the frontend. The backend is not running, and its source is private.',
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

  /// Add a LabProject to either shelf and it replaces the "coming soon" line.
  static const List<AiShelf> aiShelves = <AiShelf>[
    AiShelf('I planned it, AI helped',
        'My idea, plan and review. AI wrote most of the code.'),
    AiShelf(
        'AI did all of it',
        'I set the goal and checked the result. Agents wrote the code.',
        <LabProject>[
          LabProject(
            'This portfolio',
            'The site you are on. The idea, the feedback and every "no, change that" are mine.',
            'Flutter, custom animation, tested before every release',
          ),
        ]),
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
    ResultEntry('2026', 'RUET CSE Fest AI Hackathon',
        'Built Night Watch with Team Accio Tesseram'),
    ResultEntry('2026', 'Codex Community AI Hackathon, SUST Carnival',
        'Built MFS Super Agent with Team Token Crusher'),
    ResultEntry('2026', 'AMD Developer Challenge', 'Built CityCascade AI'),
    ResultEntry('2026', 'a2i UI Design Challenge',
        'Redesigned myGov, judging in progress'),
    ResultEntry('2026', 'NASA Space Apps Challenge', 'Quarterfinalist'),
    ResultEntry('2026', 'Grameenphone FutureMakers',
        'Semifinalist with Team Olive, for mobile wallet fraud protection'),
    ResultEntry('2025', 'Solvio AI Hackathon', 'Hosted by Sheba XYZ'),
  ];

  /// Add a Note here and it shows up under Notes on the About page.
  static const List<Note> notes = <Note>[];

  static const List<ResultEntry> ctfs = <ResultEntry>[
    ResultEntry('2026', 'NSU Cybernauts CTF', 'Onsite, Team Yeagerist BUP'),
    ResultEntry('2026', 'BCS ICT CTF', 'Team I_S_I'),
  ];

  static const List<String> securityGoals = <String>[
    'Mobile app testing: check an app the way a real user and a real attacker would',
    'Mobile exploitation: take apps apart in a safe lab to see how attacks work',
    'OWASP Mobile Top 10: work through every risk on the list',
  ];

  static const List<String> owaspMobile = <String>[
    'Improper credential usage',
    'Inadequate supply chain security',
    'Insecure authentication and authorization',
    'Insufficient input and output validation',
    'Insecure communication',
    'Inadequate privacy controls',
    'Insufficient binary protections',
    'Security misconfiguration',
    'Insecure data storage',
    'Insufficient cryptography',
  ];

  /// Home lab write-ups. They appear on the Security page once added.
  static const List<LabProject> securityLabs = <LabProject>[];

  static const List<String> education = <String>[
    'B.Sc. in Computer Science and Engineering, Bangladesh University of Professionals, session 2022-23, graduating in 2027',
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
    'Security': 'Kali Linux, Burp Suite, Wireshark',
  };
}
