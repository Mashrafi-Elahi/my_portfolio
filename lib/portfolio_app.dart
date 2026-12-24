import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'platform/open_link.dart';
import 'portfolio_data.dart';
import 'ui/about_page.dart';
import 'ui/agents.dart';
import 'ui/common.dart';
import 'ui/contact_dialog.dart';
import 'ui/hero.dart';
import 'ui/projects.dart';
import 'ui/sections.dart';
import 'ui/security_page.dart';
import 'ui/sub_page.dart';
import 'ui/tokens.dart';

export 'ui/tokens.dart' show Palette;

/// `?theme=dark` or `?theme=light` pins a theme; otherwise the system decides.
ThemeMode initialThemeMode([Uri? uri]) {
  final String? requested = (uri ?? Uri.base).queryParameters['theme'];
  return switch (requested) {
    'dark' || 'night' || 'midnight' => ThemeMode.dark,
    'light' || 'paper' => ThemeMode.light,
    _ => ThemeMode.system,
  };
}

class MashrafiPortfolioApp extends StatefulWidget {
  const MashrafiPortfolioApp({super.key});

  @override
  State<MashrafiPortfolioApp> createState() => _MashrafiPortfolioAppState();
}

class _MashrafiPortfolioAppState extends State<MashrafiPortfolioApp> {
  late ThemeMode _mode = initialThemeMode();
  final BuildDirector _director = BuildDirector();

  void _toggle(Brightness current) {
    setState(() {
      _mode = current == Brightness.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: '${PortfolioData.shortName}: AI engineer and mobile developer',
      theme: buildTheme(Palette.light),
      darkTheme: buildTheme(Palette.dark),
      themeAnimationDuration: const Duration(milliseconds: 600),
      themeMode: _mode,
      builder: (BuildContext context, Widget? child) =>
          DirectorScope(director: _director, child: child!),
      onGenerateRoute: (RouteSettings settings) => _route(settings.name ?? '/'),
      onGenerateInitialRoutes: (String name) => <Route<void>>[
        _route('/'),
        if (_subPage(name) != null) _route(name),
      ],
    );
  }

  static Widget? _subPage(String name) {
    if (name == securityRoute) {
      return const SecurityPage(onContact: showContactForm);
    }
    if (name == aboutRoute) return const AboutPage(onContact: showContactForm);
    for (final Note note in PortfolioData.notes) {
      if (note.url == null && name == '$notesRoute${note.slug}') {
        return NotePage(note: note);
      }
    }
    return null;
  }

  Route<void> _route(String name) {
    final Widget? page = _subPage(name);
    if (page == null) {
      return MaterialPageRoute<void>(
        settings: const RouteSettings(name: '/'),
        builder: (BuildContext context) => PortfolioPage(
          director: _director,
          onToggleTheme: () => _toggle(Theme.of(context).brightness),
        ),
      );
    }
    return PageRouteBuilder<void>(
      settings: RouteSettings(name: name),
      transitionDuration: const Duration(milliseconds: 500),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, Animation<double> a, __, Widget child) =>
          FadeTransition(opacity: a, child: child),
    );
  }
}

enum PageSection { projects, experience, results, security, about, contact }

extension on PageSection {
  String get label => switch (this) {
        PageSection.projects => 'Projects',
        PageSection.experience => 'Experience',
        PageSection.results => 'Hackathons',
        PageSection.security => 'Security',
        PageSection.about => 'About',
        PageSection.contact => 'Contact',
      };
}

class PortfolioPage extends StatefulWidget {
  const PortfolioPage({
    required this.director,
    required this.onToggleTheme,
    super.key,
  });

  final BuildDirector director;
  final VoidCallback onToggleTheme;

  @override
  State<PortfolioPage> createState() => _PortfolioPageState();
}

class _PortfolioPageState extends State<PortfolioPage> {
  final ScrollController _scroll = ScrollController();
  final Map<PageSection, GlobalKey> _anchors = <PageSection, GlobalKey>{
    for (final PageSection s in PageSection.values) s: GlobalKey(),
  };

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _goTo(PageSection section) {
    if (section == PageSection.security) {
      _security();
      return;
    }
    if (section == PageSection.about) {
      Navigator.of(context).pushNamed(aboutRoute);
      return;
    }
    final BuildContext? target = _anchors[section]?.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: context.reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 600),
      curve: Curves.easeInOutCubic,
    );
  }

  void _top() {
    if (context.reduceMotion) {
      _scroll.jumpTo(0);
    } else {
      _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void _security() => Navigator.of(context).pushNamed(securityRoute);

  void _agents() {
    if (widget.director.playing.value) {
      widget.director.stop();
    } else {
      _scroll.jumpTo(0);
      widget.director.replay();
    }
  }

  void _message() => showContactForm(context);

  void _cv() => openExternalLink(PortfolioData.cvUrl);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: <Widget>[
          _Header(
            onHome: _top,
            onNavigate: _goTo,
            playing: widget.director.playing,
            onAgents: _agents,
            onToggleTheme: widget.onToggleTheme,
            onCv: _cv,
          ),
          Expanded(
            child: SingleChildScrollView(
              key: const Key('page-scroll'),
              controller: _scroll,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  HeroSection(
                    onSeeWork: () => _goTo(PageSection.projects),
                    onMessage: _message,
                    onCv: _cv,
                  ),
                  KeyedSubtree(
                    key: _anchors[PageSection.projects],
                    child: const ProjectsSection(),
                  ),
                  const AiProjectsSection(),
                  KeyedSubtree(
                    key: _anchors[PageSection.experience],
                    child: ExperienceSection(onSecurity: _security),
                  ),
                  KeyedSubtree(
                    key: _anchors[PageSection.results],
                    child: const ResultsSection(),
                  ),
                  KeyedSubtree(
                    key: _anchors[PageSection.contact],
                    child: ContactSection(
                      onMessage: _message,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.onHome,
    required this.onNavigate,
    required this.playing,
    required this.onAgents,
    required this.onToggleTheme,
    required this.onCv,
  });

  final VoidCallback onHome;
  final ValueChanged<PageSection> onNavigate;
  final ValueListenable<bool> playing;
  final VoidCallback onAgents;
  final VoidCallback onToggleTheme;
  final VoidCallback onCv;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.palette;
    final double width = MediaQuery.sizeOf(context).width;
    final bool wide = width >= 980;
    final bool dark = Theme.of(context).brightness == Brightness.dark;

    final Widget themeButton = IconButton(
      key: const Key('theme-toggle'),
      tooltip: dark ? 'Use light theme' : 'Use dark theme',
      onPressed: onToggleTheme,
      icon: Icon(
        dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
        color: p.ink,
      ),
    );

    final Widget agentsButton = context.reduceMotion
        ? const SizedBox.shrink()
        : ValueListenableBuilder<bool>(
            valueListenable: playing,
            builder: (BuildContext context, bool on, _) => IconButton(
              key: const Key('agents-toggle'),
              tooltip: on ? 'Stop the agents' : 'Watch the agents build again',
              onPressed: onAgents,
              icon: Icon(
                on
                    ? Icons.stop_circle_outlined
                    : Icons.play_circle_outline_rounded,
                color: p.ink,
              ),
            ),
          );

    return Material(
      color: p.ground,
      child: Container(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: p.line)),
        ),
        padding: EdgeInsets.symmetric(horizontal: Gutter.of(width)),
        height: 64,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: maxContentWidth),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: HomeName(onTap: onHome),
                  ),
                ),
                if (wide) ...<Widget>[
                  for (final PageSection s in PageSection.values)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: _NavLink(
                        label: s.label,
                        onTap: () => onNavigate(s),
                      ),
                    ),
                  const SizedBox(width: 8),
                  _NavLink(label: 'CV', onTap: onCv),
                  const SizedBox(width: 8),
                  agentsButton,
                  themeButton,
                ] else ...<Widget>[
                  agentsButton,
                  themeButton,
                  IconButton(
                    tooltip: 'Open navigation',
                    icon: Icon(Icons.menu_rounded, color: p.ink),
                    onPressed: () => _openMenu(context),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openMenu(BuildContext context) {
    final Palette p = context.palette;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: p.surface,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (BuildContext sheet) {
        Widget item(String label, VoidCallback onTap) => ListTile(
              title: Text(
                label,
                style: display(size: 26, weight: 700, width: 88, color: p.ink),
              ),
              onTap: () {
                Navigator.of(sheet).pop();
                onTap();
              },
            );
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                for (final PageSection s in PageSection.values)
                  item(s.label, () => onNavigate(s)),
                item('CV', onCv),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.palette;
    return Pressable(
      label: label,
      onTap: onTap,
      radius: 4,
      child: Builder(
        builder: (BuildContext context) {
          final bool hot = HoverScope.of(context);
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Text(
              label,
              style: body(size: 15, weight: 600, color: hot ? p.link : p.ink),
            ),
          );
        },
      ),
    );
  }
}
