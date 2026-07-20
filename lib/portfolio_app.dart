// ignore_for_file: deprecated_member_use, prefer_const_constructors, prefer_const_literals_to_create_immutables

import 'dart:math' as math;
import 'dart:ui';

import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'contact_form_service.dart';
import 'platform/open_link.dart';
import 'portfolio_data.dart';

enum VisualMode { paper, midnight }

enum PortfolioSection { hero, work, about, contact }

VisualMode initialVisualMode([Uri? uri]) {
  final Uri source = uri ?? Uri.base;
  final String? requested =
      source.queryParameters['theme'] ?? source.queryParameters['mode'];
  if (requested == 'night' || requested == 'dark') {
    return VisualMode.midnight;
  }
  if (requested == 'glass') {
    return VisualMode.midnight;
  }
  return VisualMode.values.firstWhere(
    (VisualMode mode) => mode.name == requested,
    orElse: () => VisualMode.paper,
  );
}

bool initialGlassEnabled([Uri? uri]) {
  final Uri source = uri ?? Uri.base;
  final String? requested =
      source.queryParameters['view'] ?? source.queryParameters['glass'];
  return requested == 'glass' ||
      requested == 'true' ||
      requested == '1' ||
      source.queryParameters['mode'] == 'glass';
}

extension VisualModeLabel on VisualMode {
  String get label {
    switch (this) {
      case VisualMode.paper:
        return 'Paper';
      case VisualMode.midnight:
        return 'Night';
    }
  }

  IconData get icon {
    switch (this) {
      case VisualMode.paper:
        return Icons.light_mode_outlined;
      case VisualMode.midnight:
        return Icons.dark_mode_outlined;
    }
  }
}

@immutable
class PortfolioPalette extends ThemeExtension<PortfolioPalette> {
  const PortfolioPalette({
    required this.background,
    required this.surface,
    required this.ink,
    required this.muted,
    required this.accent,
    required this.secondary,
    required this.line,
    required this.isDark,
    required this.isGlass,
  });

  factory PortfolioPalette.forMode(
    VisualMode mode, {
    required bool glassEnabled,
  }) {
    final PortfolioPalette base;
    switch (mode) {
      case VisualMode.paper:
        base = const PortfolioPalette(
          background: Color(0xFFE8D9BF),
          surface: Color(0xFFF3E8D4),
          ink: Color(0xFF171512),
          muted: Color(0xFF655D50),
          accent: Color(0xFFC85B2A),
          secondary: Color(0xFF28455C),
          line: Color(0xFFB9A98E),
          isDark: false,
          isGlass: false,
        );
      case VisualMode.midnight:
        base = const PortfolioPalette(
          background: Color(0xFF080B0B),
          surface: Color(0xFF111616),
          ink: Color(0xFFF2EFE6),
          muted: Color(0xFF9AA3A0),
          accent: Color(0xFFF0A91B),
          secondary: Color(0xFF55DCE3),
          line: Color(0xFF293131),
          isDark: true,
          isGlass: false,
        );
    }
    return base.copyWith(isGlass: glassEnabled);
  }

  /// Hover-only Cyber palette preserved from the original portfolio archive.
  /// It is never exposed as a selectable site theme.
  static const PortfolioPalette cyberReveal = PortfolioPalette(
    background: Color(0xFF02060A),
    surface: Color(0xFF050D10),
    ink: Color(0xFF4EFF96),
    muted: Color(0xFF2A8A5E),
    accent: Color(0xFFFFEA00),
    secondary: Color(0xFFFF10F0),
    line: Color(0xFF173A27),
    isDark: true,
    isGlass: true,
  );

  final Color background;
  final Color surface;
  final Color ink;
  final Color muted;
  final Color accent;
  final Color secondary;
  final Color line;
  final bool isDark;
  final bool isGlass;

  bool get isCyberReveal =>
      background == cyberReveal.background &&
      ink == cyberReveal.ink &&
      accent == cyberReveal.accent;

  @override
  PortfolioPalette copyWith({
    Color? background,
    Color? surface,
    Color? ink,
    Color? muted,
    Color? accent,
    Color? secondary,
    Color? line,
    bool? isDark,
    bool? isGlass,
  }) {
    return PortfolioPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      ink: ink ?? this.ink,
      muted: muted ?? this.muted,
      accent: accent ?? this.accent,
      secondary: secondary ?? this.secondary,
      line: line ?? this.line,
      isDark: isDark ?? this.isDark,
      isGlass: isGlass ?? this.isGlass,
    );
  }

  @override
  PortfolioPalette lerp(
    covariant ThemeExtension<PortfolioPalette>? other,
    double t,
  ) {
    if (other is! PortfolioPalette) return this;
    return PortfolioPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      line: Color.lerp(line, other.line, t)!,
      isDark: t < .5 ? isDark : other.isDark,
      isGlass: t < .5 ? isGlass : other.isGlass,
    );
  }
}

extension PortfolioContext on BuildContext {
  PortfolioPalette get palette => Theme.of(this).extension<PortfolioPalette>()!;
}

ThemeData cyberRevealTheme(BuildContext context) {
  const PortfolioPalette cyber = PortfolioPalette.cyberReveal;
  final ThemeData base = Theme.of(context);
  return base.copyWith(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: cyber.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: cyber.accent,
      brightness: Brightness.dark,
      surface: cyber.surface,
    ),
    extensions: const <ThemeExtension<dynamic>>[cyber],
    textTheme: base.textTheme.apply(
      bodyColor: cyber.ink,
      displayColor: cyber.ink,
    ),
  );
}

class CyberRevealController extends ChangeNotifier {
  CyberRevealController({required bool enabled}) : _enabled = enabled;

  bool _enabled;
  bool _mouseInside = false;
  bool _touchActive = false;
  Offset _position = Offset.zero;

  bool get enabled => _enabled;
  bool get active => _enabled && (_mouseInside || _touchActive);
  Offset get position => _position;

  void setEnabled(bool value) {
    if (_enabled == value) return;
    _enabled = value;
    if (!value) _touchActive = false;
    notifyListeners();
  }

  void handleMouseEnter(PointerEnterEvent event) {
    _mouseInside = true;
    _setPosition(event.position, forceNotify: true);
  }

  void handleMouseHover(PointerHoverEvent event) {
    _setPosition(event.position);
  }

  void handleMouseExit(PointerExitEvent event) {
    if (!_mouseInside) return;
    _mouseInside = false;
    notifyListeners();
  }

  void handlePointerDown(PointerDownEvent event) {
    if (!_isDirectPointer(event.kind)) return;
    _touchActive = true;
    _setPosition(event.position, forceNotify: true);
  }

  void handlePointerMove(PointerMoveEvent event) {
    if (!_touchActive || !_isDirectPointer(event.kind)) return;
    _setPosition(event.position);
  }

  void handlePointerUp(PointerUpEvent event) {
    if (!_touchActive || !_isDirectPointer(event.kind)) return;
    _touchActive = false;
    _setPosition(event.position, forceNotify: true);
  }

  void handlePointerCancel(PointerCancelEvent event) {
    if (!_touchActive || !_isDirectPointer(event.kind)) return;
    _touchActive = false;
    notifyListeners();
  }

  void refreshAfterScroll() {
    if (active) notifyListeners();
  }

  void _setPosition(Offset value, {bool forceNotify = false}) {
    final bool moved = (_position - value).distanceSquared > .25;
    _position = value;
    if (moved || forceNotify) notifyListeners();
  }

  bool _isDirectPointer(PointerDeviceKind kind) =>
      kind == PointerDeviceKind.touch ||
      kind == PointerDeviceKind.stylus ||
      kind == PointerDeviceKind.invertedStylus;
}

class MashrafiPortfolioApp extends StatefulWidget {
  const MashrafiPortfolioApp({super.key});

  @override
  State<MashrafiPortfolioApp> createState() => _MashrafiPortfolioAppState();
}

class _MashrafiPortfolioAppState extends State<MashrafiPortfolioApp> {
  late VisualMode _mode;
  late bool _glassEnabled;

  @override
  void initState() {
    super.initState();
    _glassEnabled = initialGlassEnabled();
    _mode = initialVisualMode();
  }

  void _setMode(VisualMode mode) {
    if (mode == _mode) return;
    setState(() => _mode = mode);
  }

  void _setGlassEnabled(bool enabled) {
    if (enabled == _glassEnabled) return;
    setState(() => _glassEnabled = enabled);
  }

  void _cycleMode() {
    _setMode(
      _mode == VisualMode.paper ? VisualMode.midnight : VisualMode.paper,
    );
  }

  ThemeData _theme(PortfolioPalette palette) {
    final Brightness brightness =
        palette.isDark ? Brightness.dark : Brightness.light;
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: palette.accent,
      brightness: brightness,
      surface: palette.surface,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: palette.background,
      colorScheme: scheme,
      extensions: <ThemeExtension<dynamic>>[palette],
      textTheme: TextTheme(
        displayLarge: TextStyle(
          fontFamily: 'Georgia',
          fontFamilyFallback: const <String>['Times New Roman', 'serif'],
          color: palette.ink,
          fontWeight: FontWeight.w700,
          height: .86,
          letterSpacing: -4,
        ),
        displayMedium: TextStyle(
          fontFamily: 'Georgia',
          fontFamilyFallback: const <String>['Times New Roman', 'serif'],
          color: palette.ink,
          fontWeight: FontWeight.w700,
          height: .94,
          letterSpacing: -2,
        ),
        headlineMedium: TextStyle(
          color: palette.ink,
          fontWeight: FontWeight.w700,
          height: 1.05,
        ),
        titleLarge: TextStyle(
          color: palette.ink,
          fontWeight: FontWeight.w700,
        ),
        bodyLarge: TextStyle(
          color: palette.ink,
          fontSize: 18,
          height: 1.55,
        ),
        bodyMedium: TextStyle(
          color: palette.ink,
          fontSize: 15,
          height: 1.55,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 52),
          shape: const RoundedRectangleBorder(),
          textStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 52),
          shape: const RoundedRectangleBorder(),
          textStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final PortfolioPalette palette = PortfolioPalette.forMode(
      _mode,
      glassEnabled: _glassEnabled,
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: '${PortfolioData.shortName} | Portfolio',
      theme: _theme(palette),
      themeAnimationDuration: const Duration(milliseconds: 420),
      themeAnimationCurve: Curves.easeOutCubic,
      home: PortfolioExperience(
        mode: _mode,
        glassEnabled: _glassEnabled,
        onModeChanged: _setMode,
        onGlassChanged: _setGlassEnabled,
        onCycleMode: _cycleMode,
      ),
    );
  }
}

class PortfolioExperience extends StatefulWidget {
  const PortfolioExperience({
    required this.mode,
    required this.glassEnabled,
    required this.onModeChanged,
    required this.onGlassChanged,
    required this.onCycleMode,
    super.key,
  });

  final VisualMode mode;
  final bool glassEnabled;
  final ValueChanged<VisualMode> onModeChanged;
  final ValueChanged<bool> onGlassChanged;
  final VoidCallback onCycleMode;

  @override
  State<PortfolioExperience> createState() => _PortfolioExperienceState();
}

class _PortfolioExperienceState extends State<PortfolioExperience> {
  final ScrollController _scrollController = ScrollController();
  final ScrollController _signalScrollController = ScrollController();
  final ScrollController _cyberSignalScrollController = ScrollController();
  late final CyberRevealController _cyberRevealController;
  final GlobalKey _heroKey = GlobalKey();
  final GlobalKey _workKey = GlobalKey();
  final GlobalKey _aboutKey = GlobalKey();
  final GlobalKey _contactKey = GlobalKey();
  double _scrollProgress = 0;

  @override
  void initState() {
    super.initState();
    _cyberRevealController = CyberRevealController(
      enabled: widget.glassEnabled,
    );
    _scrollController.addListener(_updateScrollProgress);
    _signalScrollController.addListener(_syncSignalRail);
  }

  @override
  void didUpdateWidget(covariant PortfolioExperience oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.glassEnabled != widget.glassEnabled) {
      _cyberRevealController.setEnabled(widget.glassEnabled);
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_updateScrollProgress)
      ..dispose();
    _signalScrollController
      ..removeListener(_syncSignalRail)
      ..dispose();
    _cyberSignalScrollController.dispose();
    _cyberRevealController.dispose();
    super.dispose();
  }

  void _updateScrollProgress() {
    if (!_scrollController.hasClients) return;
    final double max = _scrollController.position.maxScrollExtent;
    final double next =
        max <= 0 ? 0 : (_scrollController.offset / max).clamp(0, 1);
    if ((next - _scrollProgress).abs() > .002) {
      setState(() => _scrollProgress = next);
    }
    _cyberRevealController.refreshAfterScroll();
  }

  void _syncSignalRail() {
    if (!_signalScrollController.hasClients ||
        !_cyberSignalScrollController.hasClients) {
      return;
    }
    final double target = _signalScrollController.offset
        .clamp(
          0.0,
          _cyberSignalScrollController.position.maxScrollExtent,
        )
        .toDouble();
    if ((_cyberSignalScrollController.offset - target).abs() > .5) {
      _cyberSignalScrollController.jumpTo(target);
    }
  }

  GlobalKey _keyFor(PortfolioSection section) {
    switch (section) {
      case PortfolioSection.hero:
        return _heroKey;
      case PortfolioSection.work:
        return _workKey;
      case PortfolioSection.about:
        return _aboutKey;
      case PortfolioSection.contact:
        return _contactKey;
    }
  }

  Future<void> _goTo(PortfolioSection section) async {
    final BuildContext? target = _keyFor(section).currentContext;
    if (target == null) return;
    await Scrollable.ensureVisible(
      target,
      duration: const Duration(milliseconds: 760),
      curve: Curves.easeInOutCubic,
      alignment: .02,
    );
  }

  Future<void> _openTerminal() async {
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Close terminal',
      barrierColor: Colors.black.withOpacity(.62),
      transitionDuration: const Duration(milliseconds: 260),
      transitionBuilder: (
        BuildContext context,
        Animation<double> animation,
        Animation<double> secondaryAnimation,
        Widget child,
      ) {
        final Animation<double> eased = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: eased,
          child: ScaleTransition(
            scale: Tween<double>(begin: .96, end: 1).animate(eased),
            child: child,
          ),
        );
      },
      pageBuilder: (
        BuildContext context,
        Animation<double> animation,
        Animation<double> secondaryAnimation,
      ) {
        return TerminalDialog(
          onCycleMode: widget.onCycleMode,
          onToggleGlass: () => widget.onGlassChanged(!widget.glassEnabled),
          onNavigate: (PortfolioSection section) {
            Navigator.of(context).pop();
            WidgetsBinding.instance.addPostFrameCallback(
              (_) => _goTo(section),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final PortfolioPalette palette = context.palette;
    final Map<ShortcutActivator, VoidCallback> shortcuts =
        <ShortcutActivator, VoidCallback>{
      const SingleActivator(LogicalKeyboardKey.keyT): _openTerminal,
      const SingleActivator(LogicalKeyboardKey.keyT, shift: true):
          widget.onCycleMode,
    };

    return CallbackShortcuts(
      bindings: shortcuts,
      child: Focus(
        autofocus: true,
        child: Scaffold(
          body: MouseRegion(
            key: const Key('sitewide-cyber-tracker'),
            opaque: false,
            onEnter: _cyberRevealController.handleMouseEnter,
            onHover: _cyberRevealController.handleMouseHover,
            onExit: _cyberRevealController.handleMouseExit,
            child: Listener(
              behavior: HitTestBehavior.translucent,
              onPointerDown: _cyberRevealController.handlePointerDown,
              onPointerMove: _cyberRevealController.handlePointerMove,
              onPointerUp: _cyberRevealController.handlePointerUp,
              onPointerCancel: _cyberRevealController.handlePointerCancel,
              child: Stack(
                children: <Widget>[
                  Positioned.fill(
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: PortfolioBackdropPainter(
                          palette: palette,
                          mode: widget.mode,
                        ),
                      ),
                    ),
                  ),
                  CustomScrollView(
                    controller: _scrollController,
                    physics: const ClampingScrollPhysics(),
                    slivers: <Widget>[
                      SliverPersistentHeader(
                        pinned: true,
                        delegate: PortfolioHeaderDelegate(
                          cyberRevealController: _cyberRevealController,
                          mode: widget.mode,
                          glassEnabled: widget.glassEnabled,
                          onModeChanged: widget.onModeChanged,
                          onGlassChanged: widget.onGlassChanged,
                          onHome: () => _goTo(PortfolioSection.hero),
                          onWork: () => _goTo(PortfolioSection.work),
                          onAbout: () => _goTo(PortfolioSection.about),
                          onContact: () => _goTo(PortfolioSection.contact),
                          onTerminal: _openTerminal,
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: CyberRevealRegion(
                          key: _heroKey,
                          id: 'hero',
                          controller: _cyberRevealController,
                          baseChild: HeroSection(
                            formalPortrait: false,
                            onWork: () => _goTo(PortfolioSection.work),
                            onTerminal: _openTerminal,
                            onCv: () => openExternalLink(PortfolioData.cvUrl),
                          ),
                          cyberChild: HeroSection(
                            formalPortrait: true,
                            onWork: () => _goTo(PortfolioSection.work),
                            onTerminal: _openTerminal,
                            onCv: () => openExternalLink(PortfolioData.cvUrl),
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: CyberRevealRegion(
                          key: _workKey,
                          id: 'work',
                          controller: _cyberRevealController,
                          baseChild: const SelectedWorkSection(),
                          cyberChild: const SelectedWorkSection(),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: CyberRevealRegion(
                          id: 'capabilities',
                          controller: _cyberRevealController,
                          baseChild: const CapabilitiesSection(),
                          cyberChild: const CapabilitiesSection(),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: CyberRevealRegion(
                          id: 'tools',
                          controller: _cyberRevealController,
                          baseChild: const ToolBeltSection(),
                          cyberChild: const ToolBeltSection(),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: CyberRevealRegion(
                          id: 'signals',
                          controller: _cyberRevealController,
                          baseChild: CurrentSignalsSection(
                            controller: _signalScrollController,
                          ),
                          cyberChild: CurrentSignalsSection(
                            controller: _cyberSignalScrollController,
                            interactive: false,
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: CyberRevealRegion(
                          key: _aboutKey,
                          id: 'about',
                          controller: _cyberRevealController,
                          baseChild: const AboutAndSecuritySection(),
                          cyberChild: const AboutAndSecuritySection(),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: CyberRevealRegion(
                          key: _contactKey,
                          id: 'contact',
                          controller: _cyberRevealController,
                          baseChild: const ContactSection(),
                          cyberChild: const ContactSection(),
                        ),
                      ),
                    ],
                  ),
                  Align(
                    alignment: Alignment.topCenter,
                    child: SizedBox(
                      height: 3,
                      child: LinearProgressIndicator(
                        value: _scrollProgress,
                        color: palette.accent,
                        backgroundColor: Colors.transparent,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class PortfolioHeaderDelegate extends SliverPersistentHeaderDelegate {
  PortfolioHeaderDelegate({
    required this.cyberRevealController,
    required this.mode,
    required this.glassEnabled,
    required this.onModeChanged,
    required this.onGlassChanged,
    required this.onHome,
    required this.onWork,
    required this.onAbout,
    required this.onContact,
    required this.onTerminal,
  });

  final CyberRevealController cyberRevealController;
  final VisualMode mode;
  final bool glassEnabled;
  final ValueChanged<VisualMode> onModeChanged;
  final ValueChanged<bool> onGlassChanged;
  final VoidCallback onHome;
  final VoidCallback onWork;
  final VoidCallback onAbout;
  final VoidCallback onContact;
  final VoidCallback onTerminal;

  @override
  double get minExtent => 82;

  @override
  double get maxExtent => 96;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return CyberRevealRegion(
      id: 'header',
      controller: cyberRevealController,
      baseChild: _headerSurface(context, controlKeyPrefix: ''),
      cyberChild: _headerSurface(context, controlKeyPrefix: 'cyber-'),
    );
  }

  Widget _headerSurface(
    BuildContext context, {
    required String controlKeyPrefix,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1360),
          child: GlassSurface(
            radius: 18,
            opacity: context.palette.isDark ? .72 : .68,
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final bool compact = constraints.maxWidth < 960;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    children: <Widget>[
                      InkWell(
                        onTap: onHome,
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 10,
                          ),
                          child: Row(
                            children: <Widget>[
                              Text(
                                'ME.',
                                style: TextStyle(
                                  fontFamily: 'Georgia',
                                  color: context.palette.ink,
                                  fontSize: 25,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(width: 12),
                              if (!compact)
                                Text(
                                  'PORTFOLIO / 2026',
                                  style: TextStyle(
                                    color: context.palette.muted,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(),
                      if (!compact) ...<Widget>[
                        HeaderLink(label: 'WORK', onTap: onWork),
                        HeaderLink(label: 'ABOUT', onTap: onAbout),
                        HeaderLink(label: 'CONTACT', onTap: onContact),
                        const SizedBox(width: 8),
                        ModeSwitcher(
                          keyPrefix: controlKeyPrefix,
                          mode: mode,
                          glassEnabled: glassEnabled,
                          onChanged: onModeChanged,
                          onGlassChanged: onGlassChanged,
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          key: Key('${controlKeyPrefix}terminal-button'),
                          tooltip: 'Open terminal (T)',
                          onPressed: onTerminal,
                          icon: const Icon(Icons.terminal_rounded, size: 20),
                        ),
                      ] else
                        IconButton(
                          tooltip: 'Open navigation',
                          onPressed: () => _showMobileMenu(context),
                          icon: const Icon(Icons.menu_rounded),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showMobileMenu(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) {
        void select(VoidCallback callback) {
          Navigator.of(sheetContext).pop();
          callback();
        }

        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
            child: ColoredBox(
              color: sheetContext.palette.surface.withOpacity(.94),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 18, 24, 28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Center(
                        child: Container(
                          width: 42,
                          height: 4,
                          color: sheetContext.palette.line,
                        ),
                      ),
                      const SizedBox(height: 24),
                      MobileMenuLink(
                        index: '01',
                        label: 'Selected work',
                        onTap: () => select(onWork),
                      ),
                      MobileMenuLink(
                        index: '02',
                        label: 'About + security',
                        onTap: () => select(onAbout),
                      ),
                      MobileMenuLink(
                        index: '03',
                        label: 'Contact',
                        onTap: () => select(onContact),
                      ),
                      MobileMenuLink(
                        index: '04',
                        label: 'CV',
                        onTap: () => select(
                          () => openExternalLink(PortfolioData.cvUrl),
                        ),
                      ),
                      const SizedBox(height: 22),
                      Text(
                        'THEME + MATERIAL',
                        style: TextStyle(
                          color: sheetContext.palette.muted,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ModeSwitcher(
                        mode: mode,
                        glassEnabled: glassEnabled,
                        onChanged: onModeChanged,
                        onGlassChanged: onGlassChanged,
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () => select(onTerminal),
                          icon: const Icon(Icons.terminal_rounded),
                          label: const Text('OPEN TERMINAL'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  bool shouldRebuild(covariant PortfolioHeaderDelegate oldDelegate) =>
      oldDelegate.cyberRevealController != cyberRevealController ||
      oldDelegate.mode != mode ||
      oldDelegate.glassEnabled != glassEnabled;
}

class HeaderLink extends StatelessWidget {
  const HeaderLink({
    required this.label,
    required this.onTap,
    super.key,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: context.palette.ink,
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 18),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class MobileMenuLink extends StatelessWidget {
  const MobileMenuLink({
    required this.index,
    required this.label,
    required this.onTap,
    super.key,
  });

  final String index;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: context.palette.line)),
        ),
        child: Row(
          children: <Widget>[
            Text(
              index,
              style: TextStyle(
                color: context.palette.accent,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(width: 22),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
            ),
            const Icon(Icons.arrow_forward_rounded),
          ],
        ),
      ),
    );
  }
}

class ModeSwitcher extends StatelessWidget {
  const ModeSwitcher({
    this.keyPrefix = '',
    required this.mode,
    required this.glassEnabled,
    required this.onChanged,
    required this.onGlassChanged,
    super.key,
  });

  final String keyPrefix;
  final VisualMode mode;
  final bool glassEnabled;
  final ValueChanged<VisualMode> onChanged;
  final ValueChanged<bool> onGlassChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Choose a base theme and toggle Glass interactions',
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: context.palette.ink.withOpacity(.055),
          border: Border.all(color: context.palette.line),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (final VisualMode item in VisualMode.values)
              Semantics(
                button: true,
                selected: item == mode,
                label: '${item.label} theme',
                child: IconButton(
                  key: Key('${keyPrefix}mode-${item.name}'),
                  tooltip: '${item.label} theme',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => onChanged(item),
                  style: IconButton.styleFrom(
                    backgroundColor: item == mode
                        ? context.palette.accent
                        : Colors.transparent,
                    foregroundColor: item == mode
                        ? context.palette.background
                        : context.palette.ink,
                    minimumSize: const Size(44, 44),
                  ),
                  icon: Icon(item.icon, size: 16),
                ),
              ),
            Container(
              width: 1,
              height: 22,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              color: context.palette.line,
            ),
            Semantics(
              button: true,
              toggled: glassEnabled,
              label: 'Glass interaction layer',
              child: Tooltip(
                message: glassEnabled
                    ? 'Turn Glass interactions off'
                    : 'Turn Glass interactions on',
                child: TextButton.icon(
                  key: Key('${keyPrefix}glass-toggle'),
                  onPressed: () => onGlassChanged(!glassEnabled),
                  style: TextButton.styleFrom(
                    backgroundColor: glassEnabled
                        ? context.palette.accent
                        : Colors.transparent,
                    foregroundColor: glassEnabled
                        ? context.palette.background
                        : context.palette.ink,
                    minimumSize: const Size(84, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    visualDensity: VisualDensity.compact,
                  ),
                  icon: const Icon(Icons.blur_on_rounded, size: 15),
                  label: Text(
                    glassEnabled ? 'GLASS ON' : 'GLASS OFF',
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                      letterSpacing: .8,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HeroSection extends StatelessWidget {
  const HeroSection({
    required this.formalPortrait,
    required this.onWork,
    required this.onTerminal,
    required this.onCv,
    super.key,
  });

  final bool formalPortrait;
  final VoidCallback onWork;
  final VoidCallback onTerminal;
  final VoidCallback onCv;

  Widget _composition({
    required bool formalPortrait,
  }) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1500),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 82),
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final bool sideBySide = constraints.maxWidth >= 720;
              final double titleSize = sideBySide
                  ? math.min(112.0, constraints.maxWidth * .10)
                  : math.min(68.0, constraints.maxWidth * .20);
              final Widget copy = HeroCopy(
                onWork: onWork,
                onTerminal: onTerminal,
                onCv: onCv,
                sideBySide: sideBySide,
                titleSize: titleSize,
                cyberLayer: formalPortrait,
              );
              final Widget portrait = TweenAnimationBuilder<double>(
                duration: const Duration(milliseconds: 1100),
                curve: Curves.easeOutCubic,
                tween: Tween<double>(begin: 0, end: 1),
                builder: (
                  BuildContext context,
                  double value,
                  Widget? child,
                ) {
                  return Opacity(
                    opacity: value,
                    child: Transform.translate(
                      offset: Offset(24 * (1 - value), 0),
                      child: child,
                    ),
                  );
                },
                child: PortraitStage(
                  glassEnabled: formalPortrait,
                  keyPrefix: formalPortrait ? 'cyber' : 'base',
                ),
              );

              if (!sideBySide) {
                return Column(
                  key: Key(
                    'hero-layout-${formalPortrait ? 'cyber' : 'base'}-stack',
                  ),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    copy,
                    const SizedBox(height: 44),
                    Center(child: portrait),
                  ],
                );
              }

              final double cyberPortraitShift = formalPortrait
                  ? -math.min(138.0, constraints.maxWidth * .12)
                  : 0;
              return Stack(
                key: Key(
                  'hero-layout-${formalPortrait ? 'cyber' : 'base'}-row',
                ),
                alignment: Alignment.topLeft,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      const Spacer(flex: 54),
                      Expanded(
                        flex: 46,
                        child: Transform.translate(
                          offset: Offset(cyberPortraitShift, 16),
                          child: portrait,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      Expanded(flex: 54, child: copy),
                      const Spacer(flex: 46),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Size viewport = MediaQuery.sizeOf(context);
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: math.max(viewport.height - 86, 700),
      ),
      child: Stack(
        fit: StackFit.passthrough,
        children: <Widget>[
          const Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(
                key: Key('cyber-ambient-painter'),
                painter: CyberAmbientPainter(),
              ),
            ),
          ),
          _composition(formalPortrait: formalPortrait),
        ],
      ),
    );
  }
}

class HeroCopy extends StatelessWidget {
  const HeroCopy({
    required this.onWork,
    required this.onTerminal,
    required this.onCv,
    required this.sideBySide,
    required this.titleSize,
    required this.cyberLayer,
    super.key,
  });

  final VoidCallback onWork;
  final VoidCallback onTerminal;
  final VoidCallback onCv;
  final bool sideBySide;
  final double titleSize;
  final bool cyberLayer;

  @override
  Widget build(BuildContext context) {
    final bool compactSideBySide = sideBySide && titleSize < 90;
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      tween: Tween<double>(begin: 0, end: 1),
      builder: (BuildContext context, double value, Widget? child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(-28 * (1 - value), 0),
            child: child,
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: context.palette.accent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'FINAL-YEAR CSE / FULL-STACK / CTF PLAYER WITH N_S_I',
                  maxLines: compactSideBySide ? 2 : 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: context.palette.muted,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.7,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(
            key: Key(
              cyberLayer ? 'hero-name-gap-cyber' : 'hero-name-gap-base',
            ),
            height: 34,
          ),
          Text(
            PortfolioData.name,
            style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  fontSize: titleSize,
                ),
          ),
          const SizedBox(height: 24),
          TypewriterIdentity(
            phrases: PortfolioData.identityLines,
            fontSize: sideBySide && !compactSideBySide ? 22 : 18,
          ),
          const SizedBox(height: 24),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 570),
            child: Text(
              PortfolioData.intro,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: context.palette.muted,
                    fontSize: sideBySide && !compactSideBySide ? 19 : 17,
                  ),
            ),
          ),
          const SizedBox(height: 30),
          Wrap(
            key: Key(
              cyberLayer ? 'hero-actions-cyber' : 'hero-actions-base',
            ),
            spacing: 12,
            runSpacing: 12,
            children: <Widget>[
              FilledButton.icon(
                onPressed: onWork,
                style: FilledButton.styleFrom(
                  backgroundColor: context.palette.ink,
                  foregroundColor: context.palette.background,
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                ),
                icon: const Icon(Icons.south_east_rounded, size: 18),
                label: const Text('VIEW SELECTED WORK'),
              ),
              OutlinedButton.icon(
                onPressed: onTerminal,
                style: OutlinedButton.styleFrom(
                  foregroundColor: context.palette.ink,
                  side: BorderSide(color: context.palette.ink),
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                ),
                icon: const Icon(Icons.terminal_rounded, size: 18),
                label: const Text('OPEN TERMINAL'),
              ),
              OutlinedButton.icon(
                key: const Key('view-cv-button'),
                onPressed: onCv,
                style: OutlinedButton.styleFrom(
                  foregroundColor: context.palette.ink,
                  side: BorderSide(color: context.palette.ink),
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                ),
                icon: const Icon(Icons.description_outlined, size: 18),
                label: const Text('VIEW CV'),
              ),
            ],
          ),
          const SizedBox(height: 36),
          Wrap(
            spacing: 24,
            runSpacing: 12,
            children: <Widget>[
              MetadataLine(
                icon: Icons.location_on_outlined,
                label: PortfolioData.location,
              ),
              const MetadataLine(
                icon: Icons.keyboard_outlined,
                label: 'T terminal / Shift+T theme',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class TypewriterIdentity extends StatelessWidget {
  const TypewriterIdentity({
    required this.phrases,
    required this.fontSize,
    super.key,
  });

  final List<String> phrases;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final TextStyle style = TextStyle(
      color: context.palette.accent,
      fontFamily: 'monospace',
      fontSize: fontSize,
      fontWeight: FontWeight.w700,
    );
    return Semantics(
      liveRegion: true,
      label: phrases.join(', '),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Flexible(
            child: AnimatedTextKit(
              key: const Key('identity-scramble'),
              animatedTexts: <AnimatedText>[
                for (final String phrase in phrases)
                  ScrambleAnimatedText(
                    phrase,
                    textStyle: style,
                    speed: const Duration(milliseconds: 55),
                  ),
              ],
              repeatForever: true,
              pause: const Duration(milliseconds: 1200),
              displayFullTextOnTap: true,
              stopPauseOnTap: true,
              isRepeatingAnimation: true,
            ),
          ),
          Container(
            width: 9,
            height: fontSize + 3,
            margin: const EdgeInsets.only(left: 3),
            color: context.palette.accent,
          ),
        ],
      ),
    );
  }
}

class MetadataLine extends StatelessWidget {
  const MetadataLine({
    required this.icon,
    required this.label,
    super.key,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 17, color: context.palette.accent),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: context.palette.muted,
              fontFamily: 'monospace',
              fontSize: 11,
            ),
          ),
        ),
      ],
    );
  }
}

class PortraitStage extends StatelessWidget {
  const PortraitStage({
    required this.glassEnabled,
    this.keyPrefix = 'base',
    super.key,
  });

  final bool glassEnabled;
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    final bool showFormal = glassEnabled;
    final String source = showFormal
        ? 'assets/images/portrait_formal_cutout.png'
        : 'assets/images/about_portrait_cutout.png';
    final bool reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    const PortfolioPalette cyber = PortfolioPalette.cyberReveal;
    final BoxDecoration portraitDecoration = showFormal
        ? BoxDecoration(
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: cyber.ink.withOpacity(.28),
                blurRadius: 28,
                spreadRadius: 1,
              ),
            ],
          )
        : BoxDecoration(
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: context.palette.accent.withOpacity(.30),
                blurRadius: 50,
                spreadRadius: 4,
              ),
            ],
          );

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 680),
      child: AspectRatio(
        aspectRatio: .88,
        child: AnimatedSwitcher(
          duration:
              reduceMotion ? Duration.zero : const Duration(milliseconds: 360),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (
            Widget child,
            Animation<double> animation,
          ) {
            return FadeTransition(opacity: animation, child: child);
          },
          layoutBuilder: (
            Widget? currentChild,
            List<Widget> previousChildren,
          ) {
            return Stack(
              alignment: Alignment.bottomCenter,
              fit: StackFit.expand,
              children: <Widget>[
                ...previousChildren,
                if (currentChild != null) currentChild,
              ],
            );
          },
          child: Container(
            key: Key(
              'portrait-shell-$keyPrefix-${showFormal ? 'formal' : 'casual'}',
            ),
            decoration: portraitDecoration,
            child: Transform.scale(
              key: Key(
                  'portrait-scale-$keyPrefix-${showFormal ? 'formal' : 'casual'}'),
              scale: showFormal ? 1.17 : 1.15,
              alignment: Alignment.bottomCenter,
              child: Image.asset(
                source,
                key: Key(
                  'portrait-$keyPrefix-${showFormal ? 'formal' : 'casual'}',
                ),
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.contain,
                alignment: Alignment.bottomCenter,
                filterQuality: FilterQuality.high,
                gaplessPlayback: true,
                semanticLabel: showFormal
                    ? 'Background-free formal portrait of Mashrafi Elahi'
                    : 'Background-free casual portrait of Mashrafi Elahi',
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CyberRevealRegion extends StatefulWidget {
  const CyberRevealRegion({
    required this.id,
    required this.controller,
    required this.baseChild,
    required this.cyberChild,
    super.key,
  });

  final String id;
  final CyberRevealController controller;
  final Widget baseChild;
  final Widget cyberChild;

  @override
  State<CyberRevealRegion> createState() => _CyberRevealRegionState();
}

class _CyberRevealRegionState extends State<CyberRevealRegion> {
  final GlobalKey _regionKey = GlobalKey();

  Offset _localCenter() {
    final BuildContext? regionContext = _regionKey.currentContext;
    final RenderObject? renderObject = regionContext?.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) {
      return Offset.zero;
    }
    return renderObject.globalToLocal(widget.controller.position);
  }

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final Size viewport = MediaQuery.sizeOf(context);
    final double revealRadius = math
        .min(viewport.width * .27, viewport.height * .42)
        .clamp(176.0, 420.0);
    final Widget cyberLayer = Theme(
      data: cyberRevealTheme(context),
      child: Stack(
        fit: StackFit.passthrough,
        children: <Widget>[
          const Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: CyberRevealBackdropPainter(),
              ),
            ),
          ),
          widget.cyberChild,
        ],
      ),
    );

    return KeyedSubtree(
      key: _regionKey,
      child: Stack(
        fit: StackFit.passthrough,
        children: <Widget>[
          widget.baseChild,
          Positioned.fill(
            child: IgnorePointer(
              child: ExcludeFocus(
                child: ExcludeSemantics(
                  child: AnimatedBuilder(
                    animation: widget.controller,
                    child: cyberLayer,
                    builder: (BuildContext context, Widget? child) {
                      final Offset localCenter = _localCenter();
                      return Offstage(
                        offstage: !widget.controller.enabled,
                        child: TweenAnimationBuilder<Offset>(
                          key: Key('cyber-ripple-position-${widget.id}'),
                          duration: reduceMotion
                              ? Duration.zero
                              : const Duration(milliseconds: 90),
                          curve: Curves.easeOutCubic,
                          tween: Tween<Offset>(end: localCenter),
                          child: child,
                          builder: (
                            BuildContext context,
                            Offset smoothCenter,
                            Widget? child,
                          ) {
                            return TweenAnimationBuilder<double>(
                              key: Key('cyber-ripple-progress-${widget.id}'),
                              duration: reduceMotion
                                  ? Duration.zero
                                  : Duration(
                                      milliseconds:
                                          widget.controller.active ? 250 : 185,
                                    ),
                              curve: widget.controller.active
                                  ? Curves.easeOutCubic
                                  : Curves.easeInCubic,
                              tween: Tween<double>(
                                end: widget.controller.active ? 1 : 0,
                              ),
                              child: child,
                              builder: (
                                BuildContext context,
                                double progress,
                                Widget? child,
                              ) {
                                return RepaintBoundary(
                                  key: Key('cyber-ripple-${widget.id}'),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: <Widget>[
                                      ClipPath(
                                        clipper: _OrganicRippleClipper(
                                          center: smoothCenter,
                                          radius: revealRadius * progress,
                                        ),
                                        child: child,
                                      ),
                                      CustomPaint(
                                        painter: _OrganicRippleSeamPainter(
                                          center: smoothCenter,
                                          radius: revealRadius * progress,
                                          opacity: progress,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Path _organicRippleBoundary({
  required Offset center,
  required double radius,
  double scale = 1,
}) {
  if (radius <= .5 || scale <= 0) return Path();
  const int pointCount = 16;
  final double phase = center.dx * .0047 + center.dy * .0031;
  final List<Offset> points = <Offset>[];
  for (int index = 0; index < pointCount; index++) {
    final double angle = -math.pi / 2 + math.pi * 2 * index / pointCount;
    final double variation = 1 +
        .105 * math.sin(angle * 3 + phase) +
        .052 * math.sin(angle * 5 - phase * .72) +
        .028 * math.cos(angle * 7 + phase * .43);
    final double resolvedRadius = radius * scale * variation;
    points.add(
      Offset(
        center.dx + math.cos(angle) * resolvedRadius * 1.06,
        center.dy + math.sin(angle) * resolvedRadius * .94,
      ),
    );
  }

  Offset midpoint(Offset a, Offset b) => Offset(
        (a.dx + b.dx) / 2,
        (a.dy + b.dy) / 2,
      );

  final Path path = Path()
    ..moveTo(
      midpoint(points.last, points.first).dx,
      midpoint(points.last, points.first).dy,
    );
  for (int index = 0; index < points.length; index++) {
    final Offset current = points[index];
    final Offset next = points[(index + 1) % points.length];
    final Offset nextMidpoint = midpoint(current, next);
    path.quadraticBezierTo(
      current.dx,
      current.dy,
      nextMidpoint.dx,
      nextMidpoint.dy,
    );
  }
  return path..close();
}

class _OrganicRippleClipper extends CustomClipper<Path> {
  const _OrganicRippleClipper({
    required this.center,
    required this.radius,
  });

  final Offset center;
  final double radius;

  @override
  Path getClip(Size size) =>
      _organicRippleBoundary(center: center, radius: radius);

  @override
  bool shouldReclip(covariant _OrganicRippleClipper oldClipper) =>
      oldClipper.center != center || oldClipper.radius != radius;
}

class _OrganicRippleSeamPainter extends CustomPainter {
  const _OrganicRippleSeamPainter({
    required this.center,
    required this.radius,
    required this.opacity,
  });

  final Offset center;
  final double radius;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    if (radius <= 1 || opacity <= 0) return;
    final Path seam = _organicRippleBoundary(
      center: center,
      radius: radius,
    );
    final Path inner = _organicRippleBoundary(
      center: center,
      radius: radius,
      scale: .72,
    );
    canvas
      ..drawPath(
        seam,
        Paint()
          ..color = PortfolioPalette.cyberReveal.secondary.withOpacity(
            .38 * opacity,
          )
          ..style = PaintingStyle.stroke
          ..strokeWidth = 8
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
      )
      ..drawPath(
        seam,
        Paint()
          ..color = PortfolioPalette.cyberReveal.accent.withOpacity(
            .82 * opacity,
          )
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.25,
      )
      ..drawPath(
        inner,
        Paint()
          ..color = PortfolioPalette.cyberReveal.ink.withOpacity(
            .16 * opacity,
          )
          ..style = PaintingStyle.stroke
          ..strokeWidth = .8,
      );
  }

  @override
  bool shouldRepaint(covariant _OrganicRippleSeamPainter oldDelegate) =>
      oldDelegate.center != center ||
      oldDelegate.radius != radius ||
      oldDelegate.opacity != opacity;
}

class CyberRevealBackdropPainter extends CustomPainter {
  const CyberRevealBackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const PortfolioPalette cyber = PortfolioPalette.cyberReveal;
    canvas.drawRect(Offset.zero & size, Paint()..color = cyber.background);

    final Paint glow = Paint()
      ..shader = RadialGradient(
        center: const Alignment(.72, .18),
        radius: .72,
        colors: <Color>[
          cyber.secondary.withOpacity(.11),
          cyber.secondary.withOpacity(0),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, glow);

    final Paint grid = Paint()
      ..color = cyber.ink.withOpacity(.07)
      ..strokeWidth = .7;
    const double gridGap = 70;
    for (double x = 0; x <= size.width; x += gridGap) {
      canvas.drawLine(
          Offset(x, size.height * .36), Offset(x, size.height), grid);
    }
    for (double y = size.height * .36; y <= size.height; y += gridGap) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    final Paint scanline = Paint()
      ..color = cyber.ink.withOpacity(.026)
      ..strokeWidth = 1;
    for (double y = 0; y <= size.height; y += 4) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), scanline);
    }
  }

  @override
  bool shouldRepaint(covariant CyberRevealBackdropPainter oldDelegate) => false;
}

class CyberAmbientPainter extends CustomPainter {
  const CyberAmbientPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const PortfolioPalette cyber = PortfolioPalette.cyberReveal;
    final Paint scanline = Paint()
      ..color = cyber.ink.withOpacity(.01)
      ..strokeWidth = 1;
    for (double y = 0; y <= size.height; y += 4) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), scanline);
    }
  }

  @override
  bool shouldRepaint(covariant CyberAmbientPainter oldDelegate) => false;
}

class _FadeSlideEntrance extends StatefulWidget {
  const _FadeSlideEntrance({
    required this.index,
    required this.child,
    super.key,
  });

  final int index;
  final Widget child;

  @override
  State<_FadeSlideEntrance> createState() => _FadeSlideEntranceState();
}

class _FadeSlideEntranceState extends State<_FadeSlideEntrance> {
  ScrollPosition? _scrollPosition;
  bool _enterQueued = false;
  bool _entered = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ScrollPosition? nextPosition = Scrollable.maybeOf(context)?.position;
    if (_scrollPosition != nextPosition) {
      _scrollPosition?.removeListener(_checkVisibility);
      _scrollPosition = nextPosition;
      _scrollPosition?.addListener(_checkVisibility);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkVisibility());
  }

  void _checkVisibility() {
    if (!mounted || _entered || _enterQueued) return;
    final bool reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) {
      setState(() => _entered = true);
      return;
    }
    final RenderObject? renderObject = context.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) return;
    final double top = renderObject.localToGlobal(Offset.zero).dy;
    final double bottom = top + renderObject.size.height;
    final double viewportHeight = MediaQuery.sizeOf(context).height;
    if (top >= viewportHeight * .88 || bottom <= 0) return;

    _enterQueued = true;
    Future<void>.delayed(Duration(milliseconds: widget.index * 85)).then((_) {
      if (mounted) setState(() => _entered = true);
    });
  }

  @override
  void dispose() {
    _scrollPosition?.removeListener(_checkVisibility);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return TweenAnimationBuilder<double>(
      key: Key('fade-slide-animation-${widget.index}'),
      duration:
          reduceMotion ? Duration.zero : const Duration(milliseconds: 520),
      curve: Curves.easeOutCubic,
      tween: Tween<double>(begin: 0, end: reduceMotion || _entered ? 1 : 0),
      builder: (BuildContext context, double value, Widget? child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 18 * (1 - value)),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

class SelectedWorkSection extends StatelessWidget {
  const SelectedWorkSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SectionShell(
      top: 104,
      bottom: 118,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _FadeSlideEntrance(
            index: 0,
            child: const SectionHeading(
              index: '01',
              eyebrow: 'SELECTED WORK',
              title: 'Products built to\nsurvive reality.',
              description:
                  'Focused systems, local-first products, and experiments shaped by real constraints.',
            ),
          ),
          const SizedBox(height: 72),
          for (int index = 0; index < PortfolioData.projects.length; index++)
            _FadeSlideEntrance(
              index: index + 1,
              key: Key('project-entrance-$index'),
              child: ProjectRow(
                project: PortfolioData.projects[index],
                index: index,
                isLast: index == PortfolioData.projects.length - 1,
              ),
            ),
        ],
      ),
    );
  }
}

class ProjectRow extends StatefulWidget {
  const ProjectRow({
    required this.project,
    required this.index,
    required this.isLast,
    super.key,
  });

  final PortfolioProject project;
  final int index;
  final bool isLast;

  @override
  State<ProjectRow> createState() => _ProjectRowState();
}

class _ProjectRowState extends State<ProjectRow> {
  bool _hovered = false;

  Future<void> _open() async {
    await showDialog<void>(
      context: context,
      barrierColor: Colors.black.withOpacity(.70),
      builder: (BuildContext context) => ProjectPreviewDialog(
        project: widget.project,
        index: widget.index,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: InkWell(
        key: Key('project-open-${widget.project.number}'),
        onTap: _open,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 30),
          transform: Matrix4.translationValues(_hovered ? 8 : 0, 0, 0),
          decoration: BoxDecoration(
            color: _hovered
                ? context.palette.accent.withOpacity(.055)
                : Colors.transparent,
            border: Border(
              top: BorderSide(color: context.palette.line),
              bottom: widget.isLast
                  ? BorderSide(color: context.palette.line)
                  : BorderSide.none,
            ),
          ),
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final bool desktop = constraints.maxWidth >= 820;
              final Widget visual = ProjectArtwork(
                index: widget.index,
                project: widget.project,
              );
              final Widget copy = ProjectCopy(
                project: widget.project,
                hovered: _hovered,
              );

              if (!desktop) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    visual,
                    const SizedBox(height: 26),
                    copy,
                  ],
                );
              }

              return Row(
                children: <Widget>[
                  SizedBox(
                    width: 54,
                    child: Text(
                      widget.project.number,
                      style: TextStyle(
                        color: context.palette.accent,
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Expanded(flex: 43, child: visual),
                  const SizedBox(width: 42),
                  Expanded(flex: 57, child: copy),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class ProjectArtwork extends StatelessWidget {
  const ProjectArtwork({
    required this.index,
    required this.project,
    super.key,
  });

  final int index;
  final PortfolioProject project;

  @override
  Widget build(BuildContext context) {
    final Color ground = index == 0
        ? context.palette.secondary
        : index == 1
            ? context.palette.accent
            : const Color(0xFF344E3B);
    final Widget fallback = CustomPaint(
      painter: ProjectArtworkPainter(
        index: index,
        ground: ground,
        ink: context.palette.isDark
            ? const Color(0xFF0B0E0D)
            : const Color(0xFFF0E5D2),
        accent: context.palette.accent,
      ),
    );

    return AspectRatio(
      aspectRatio: 1.55,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(3),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            if (project.imagePath == null)
              fallback
            else
              Image.asset(
                project.imagePath!,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.high,
                semanticLabel: '${project.title} preview',
                errorBuilder: (
                  BuildContext context,
                  Object error,
                  StackTrace? stackTrace,
                ) =>
                    fallback,
              ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    Colors.black.withOpacity(.08),
                    Colors.black.withOpacity(.68),
                  ],
                  stops: const <double>[.42, 1],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: context.palette.accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'BUILD / ${project.number}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontFamily: 'monospace',
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    project.title.toUpperCase(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      letterSpacing: .7,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProjectArtworkPainter extends CustomPainter {
  ProjectArtworkPainter({
    required this.index,
    required this.ground,
    required this.ink,
    required this.accent,
  });

  final int index;
  final Color ground;
  final Color ink;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = ground);
    final Paint line = Paint()
      ..color = Colors.white.withOpacity(.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final double grid = size.width / 10;
    for (double x = 0; x <= size.width; x += grid) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), line);
    }
    for (double y = 0; y <= size.height; y += grid) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }

    final Paint fill = Paint()..color = ink.withOpacity(.88);
    final Paint bright = Paint()..color = Colors.white.withOpacity(.92);
    if (index == 0) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            size.width * .48,
            size.height * .18,
            size.width * .38,
            size.height * .55,
          ),
          const Radius.circular(8),
        ),
        fill,
      );
      for (int i = 0; i < 4; i++) {
        canvas.drawRect(
          Rect.fromLTWH(
            size.width * .53,
            size.height * (.27 + i * .1),
            size.width * (.15 + i * .035),
            4,
          ),
          i == 3 ? (Paint()..color = accent) : bright,
        );
      }
      canvas.drawCircle(
        Offset(size.width * .30, size.height * .43),
        size.height * .18,
        Paint()
          ..color = Colors.transparent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 12
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawArc(
        Rect.fromCircle(
          center: Offset(size.width * .30, size.height * .43),
          radius: size.height * .18,
        ),
        -.7,
        4.9,
        false,
        bright
          ..style = PaintingStyle.stroke
          ..strokeWidth = 12,
      );
    } else if (index == 1) {
      for (int i = 0; i < 3; i++) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              size.width * (.20 + i * .22),
              size.height * (.22 + (i.isEven ? .06 : 0)),
              size.width * .16,
              size.height * .48,
            ),
            const Radius.circular(12),
          ),
          i == 1 ? bright : fill,
        );
      }
      canvas.drawCircle(
        Offset(size.width * .50, size.height * .60),
        7,
        Paint()..color = accent,
      );
    } else {
      final List<Offset> nodes = <Offset>[
        Offset(size.width * .24, size.height * .28),
        Offset(size.width * .49, size.height * .20),
        Offset(size.width * .72, size.height * .35),
        Offset(size.width * .36, size.height * .62),
        Offset(size.width * .67, size.height * .67),
      ];
      for (final Offset a in nodes) {
        for (final Offset b in nodes) {
          if ((a - b).distance < size.width * .38) {
            canvas.drawLine(a, b, line..strokeWidth = 2);
          }
        }
      }
      for (int i = 0; i < nodes.length; i++) {
        canvas.drawCircle(nodes[i], i == 2 ? 13 : 8, i == 2 ? bright : fill);
      }
      canvas.drawRect(
        Rect.fromLTWH(
          size.width * .13,
          size.height * .76,
          size.width * .72,
          3,
        ),
        bright,
      );
    }
  }

  @override
  bool shouldRepaint(covariant ProjectArtworkPainter oldDelegate) =>
      oldDelegate.index != index ||
      oldDelegate.ground != ground ||
      oldDelegate.ink != ink ||
      oldDelegate.accent != accent;
}

class ProjectCopy extends StatelessWidget {
  const ProjectCopy({
    required this.project,
    required this.hovered,
    super.key,
  });

  final PortfolioProject project;
  final bool hovered;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                '${project.year}  /  ${project.status.toUpperCase()}',
                style: TextStyle(
                  color: context.palette.accent,
                  fontFamily: 'monospace',
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.3,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                project.title,
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      fontSize: 42,
                    ),
              ),
              const SizedBox(height: 16),
              Text(
                project.description,
                style: TextStyle(
                  color: context.palette.muted,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: project.stack
                    .map((String tag) => ProjectTag(label: tag))
                    .toList(),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        AnimatedRotation(
          turns: hovered ? .03 : 0,
          duration: const Duration(milliseconds: 220),
          child: Icon(
            Icons.open_in_full_rounded,
            color: context.palette.accent,
            size: 23,
          ),
        ),
      ],
    );
  }
}

class ProjectPreviewDialog extends StatelessWidget {
  const ProjectPreviewDialog({
    required this.project,
    required this.index,
    super.key,
  });

  final PortfolioProject project;
  final int index;

  @override
  Widget build(BuildContext context) {
    final Size viewport = MediaQuery.sizeOf(context);
    final Widget visual = ProjectArtwork(index: index, project: project);
    final Widget details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (project.templateLabel != null) ...<Widget>[
          Text(
            project.templateLabel!,
            style: TextStyle(
              color: context.palette.accent,
              fontFamily: 'monospace',
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 14),
        ],
        Text(
          project.title,
          style: Theme.of(context).textTheme.displayMedium?.copyWith(
                fontSize: viewport.width < 640 ? 40 : 54,
              ),
        ),
        const SizedBox(height: 12),
        Text(
          '${project.year}  /  ${project.status.toUpperCase()}',
          style: TextStyle(
            color: context.palette.accent,
            fontFamily: 'monospace',
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          project.description,
          style: TextStyle(
            color: context.palette.muted,
            fontSize: 16,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'STACK',
          style: TextStyle(
            color: context.palette.muted,
            fontSize: 9,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: project.stack
              .map((String item) => ProjectTag(label: item))
              .toList(),
        ),
        if (project.backend != null) ...<Widget>[
          const SizedBox(height: 28),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: context.palette.ink,
              border: Border.all(color: context.palette.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  project.backend!.title.toUpperCase(),
                  style: TextStyle(
                    color: context.palette.accent,
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w900,
                    fontSize: 10,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  project.backend!.summary,
                  style: TextStyle(
                    color: context.palette.background.withOpacity(.75),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 12),
                for (final String point in project.backend!.points)
                  Padding(
                    padding: const EdgeInsets.only(top: 7),
                    child: Text(
                      '• $point',
                      style: TextStyle(
                        color: context.palette.background.withOpacity(.72),
                        fontFamily: 'monospace',
                        fontSize: 11,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
        if (project.codeImagePath != null) ...<Widget>[
          const SizedBox(height: 24),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Image.asset(
              project.codeImagePath!,
              fit: BoxFit.cover,
              errorBuilder: (
                BuildContext context,
                Object error,
                StackTrace? stackTrace,
              ) =>
                  const SizedBox.shrink(),
            ),
          ),
        ],
        const SizedBox(height: 28),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: <Widget>[
            if (project.liveUrl != null)
              FilledButton.icon(
                key: Key('project-live-${project.number}'),
                onPressed: () => openExternalLink(project.liveUrl!),
                icon: const Icon(Icons.language_rounded, size: 18),
                label: Text(project.liveLabel),
              ),
            if (project.repoUrl != null)
              OutlinedButton.icon(
                key: Key('project-repo-${project.number}'),
                onPressed: () => openExternalLink(project.repoUrl!),
                icon: const Icon(Icons.code_rounded, size: 18),
                label: const Text('VIEW SOURCE'),
              ),
            if (!project.hasLinks)
              Text(
                'PREVIEW-ONLY / NO DEPLOYMENT REQUIRED',
                style: TextStyle(
                  color: context.palette.muted,
                  fontFamily: 'monospace',
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
          ],
        ),
      ],
    );

    return Dialog(
      key: const Key('project-preview-dialog'),
      insetPadding: const EdgeInsets.all(18),
      backgroundColor: context.palette.surface,
      shape: const RoundedRectangleBorder(),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 980,
          maxHeight: viewport.height * .90,
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(viewport.width < 640 ? 22 : 34),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Text(
                    'PROJECT / ${project.number}',
                    style: TextStyle(
                      color: context.palette.muted,
                      fontFamily: 'monospace',
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.4,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Close project preview',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (
                  BuildContext context,
                  BoxConstraints constraints,
                ) {
                  if (constraints.maxWidth < 760) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        visual,
                        const SizedBox(height: 28),
                        details,
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(flex: 45, child: visual),
                      const SizedBox(width: 34),
                      Expanded(flex: 55, child: details),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProjectTag extends StatelessWidget {
  const ProjectTag({required this.label, super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        border: Border.all(color: context.palette.line),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          color: context.palette.muted,
          fontFamily: 'monospace',
          fontSize: 9,
          fontWeight: FontWeight.w800,
          letterSpacing: .9,
        ),
      ),
    );
  }
}

class CapabilitiesSection extends StatelessWidget {
  const CapabilitiesSection({super.key});

  static const List<Map<String, String>> items = <Map<String, String>>[
    <String, String>{
      'index': '01',
      'title': 'Product engineering',
      'body':
          'React and Flutter interfaces backed by dependable Node and Python services.',
    },
    <String, String>{
      'index': '02',
      'title': 'Security thinking',
      'body':
          'Threat-aware implementation shaped by CTFs, Burp, Kali, and breaking things on purpose.',
    },
    <String, String>{
      'index': '03',
      'title': 'Shipping systems',
      'body':
          'Docker, CI/CD, pragmatic architecture, and fewer deployment surprises.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final bool compact = MediaQuery.sizeOf(context).width < 880;
    return Container(
      color: context.palette.background,
      child: SectionShell(
        top: compact ? 84 : 112,
        bottom: compact ? 88 : 116,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final bool desktop = constraints.maxWidth >= 880;
            final Color contentColor = context.palette.ink;
            final List<Widget> capabilityWidgets = items
                .map(
                  (Map<String, String> item) => Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: desktop ? 34 : 0,
                        vertical: desktop ? 0 : 28,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            item['index']!,
                            style: TextStyle(
                              color: context.palette.accent,
                              fontFamily: 'monospace',
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 38),
                          Text(
                            item['title']!,
                            style: TextStyle(
                              color: contentColor,
                              fontSize: desktop ? 30 : 27,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            item['body']!,
                            style: TextStyle(
                              color: contentColor.withOpacity(.78),
                              fontSize: desktop ? 16 : 15.5,
                              height: 1.58,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
                .toList();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'WHAT I BRING / 03',
                  style: TextStyle(
                    color: context.palette.accent,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.6,
                  ),
                ),
                const SizedBox(height: 42),
                if (desktop)
                  IntrinsicHeight(
                    child: Row(
                      children: <Widget>[
                        capabilityWidgets[0],
                        VerticalDivider(
                          color: contentColor.withOpacity(.26),
                          width: 1,
                        ),
                        capabilityWidgets[1],
                        VerticalDivider(
                          color: contentColor.withOpacity(.26),
                          width: 1,
                        ),
                        capabilityWidgets[2],
                      ],
                    ),
                  )
                else
                  Column(
                    children: <Widget>[
                      for (int i = 0;
                          i < capabilityWidgets.length;
                          i++) ...<Widget>[
                        Row(children: <Widget>[capabilityWidgets[i]]),
                        if (i != capabilityWidgets.length - 1)
                          Divider(color: contentColor.withOpacity(.26)),
                      ],
                    ],
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class ToolBeltSection extends StatelessWidget {
  const ToolBeltSection({super.key});

  static const List<_ToolEntry> _tools = <_ToolEntry>[
    _ToolEntry(
      label: 'React / Next.js',
      group: 'WEB SYSTEMS',
      iconPaths: <String>[
        'assets/icons/tools/react.svg',
        'assets/icons/tools/nextjs.svg',
      ],
    ),
    _ToolEntry(
      label: 'Flutter / Dart',
      group: 'APP PRODUCTS',
      iconPaths: <String>[
        'assets/icons/tools/flutter.svg',
        'assets/icons/tools/dart.svg',
      ],
    ),
    _ToolEntry(
      label: 'Node / Express',
      group: 'API SERVICES',
      iconPaths: <String>[
        'assets/icons/tools/nodejs.svg',
        'assets/icons/tools/express.svg',
      ],
    ),
    _ToolEntry(
      label: 'Python / FastAPI',
      group: 'AUTOMATION + API',
      iconPaths: <String>[
        'assets/icons/tools/python.svg',
        'assets/icons/tools/fastapi.svg',
      ],
    ),
    _ToolEntry(
      label: 'Mongo / Supabase',
      group: 'DATA LAYER',
      iconPaths: <String>[
        'assets/icons/tools/mongodb.svg',
        'assets/icons/tools/supabase.svg',
      ],
    ),
    _ToolEntry(
      label: 'Firebase',
      group: 'AUTH + HOSTING',
      iconPaths: <String>['assets/icons/tools/firebase.svg'],
    ),
    _ToolEntry(
      label: 'Docker',
      group: 'CONTAINERS',
      iconPaths: <String>['assets/icons/tools/docker.svg'],
    ),
    _ToolEntry(
      label: 'Git / GitHub',
      group: 'SOURCE CONTROL',
      iconPaths: <String>[
        'assets/icons/tools/git.svg',
        'assets/icons/tools/github.svg',
      ],
    ),
    _ToolEntry(
      label: 'VS Code',
      group: 'DAILY EDITOR',
      iconPaths: <String>['assets/icons/tools/vscode.svg'],
    ),
    _ToolEntry(
      label: 'Kali / Burp',
      group: 'SECURITY LAB',
      iconPaths: <String>[
        'assets/icons/tools/kalilinux.svg',
        'assets/icons/tools/burpsuite.svg',
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SectionShell(
      top: 104,
      bottom: 108,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _FadeSlideEntrance(
            index: 0,
            child: const SectionHeading(
              index: 'KIT',
              eyebrow: 'TOOLS + APPS',
              title: 'The daily\nworkbench.',
              description:
                  'The languages are only half the story. These are the frameworks, platforms, and tools I use to take a product from sketch to shipped system.',
            ),
          ),
          const SizedBox(height: 58),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final int columns = constraints.maxWidth >= 1050
                  ? 5
                  : constraints.maxWidth >= 650
                      ? 2
                      : 1;
              const double gap = 12;
              final double width =
                  (constraints.maxWidth - gap * (columns - 1)) / columns;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: <Widget>[
                  for (int index = 0; index < _tools.length; index++)
                    _FadeSlideEntrance(
                      index: index,
                      key: Key('tool-entrance-$index'),
                      child: SizedBox(
                        width: width,
                        child: _ToolTile(tool: _tools[index]),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class CurrentSignalsSection extends StatelessWidget {
  const CurrentSignalsSection({
    required this.controller,
    this.interactive = true,
    super.key,
  });

  final ScrollController controller;
  final bool interactive;

  Future<void> _move(int direction) async {
    if (!controller.hasClients) return;
    final ScrollPosition position = controller.position;
    final double target =
        (position.pixels + position.viewportDimension * .78 * direction)
            .clamp(0.0, position.maxScrollExtent)
            .toDouble();
    await controller.animateTo(
      target,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<PortfolioSignal> signals = PortfolioData.currentSignals
        .where((PortfolioSignal signal) => signal.isRenderable)
        .toList(growable: false);
    if (signals.isEmpty) return const SizedBox.shrink();

    return SectionShell(
      top: 92,
      bottom: 104,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final bool desktop = constraints.maxWidth >= 820;
          final double itemWidth = desktop
              ? math.min(500, math.max(380, constraints.maxWidth * .42))
              : math.max(270, constraints.maxWidth * .84);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'CURRENT SIGNALS / ${signals.length.toString().padLeft(2, '0')}',
                          style: TextStyle(
                            color: context.palette.accent,
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'What is moving now.',
                          style: Theme.of(context)
                              .textTheme
                              .displayMedium
                              ?.copyWith(
                                fontSize: desktop ? 58 : 42,
                              ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  Row(
                    children: <Widget>[
                      IconButton.outlined(
                        key: const Key('signals-previous'),
                        tooltip: 'Previous signal',
                        onPressed: () => _move(-1),
                        icon: const Icon(Icons.west_rounded),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        key: const Key('signals-next'),
                        tooltip: 'Next signal',
                        onPressed: () => _move(1),
                        icon: const Icon(Icons.east_rounded),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 22),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 700),
                child: Text(
                  'Recent proof across building, competing, and studying. Swipe or use the arrows; writing appears only when there is something real to read.',
                  style: TextStyle(
                    color: context.palette.muted,
                    fontSize: 16,
                    height: 1.55,
                  ),
                ),
              ),
              const SizedBox(height: 42),
              Container(
                height: desktop ? 278 : 276,
                decoration: BoxDecoration(
                  border: Border.symmetric(
                    horizontal: BorderSide(color: context.palette.line),
                  ),
                ),
                child: ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context).copyWith(
                    dragDevices: Set<PointerDeviceKind>.from(
                      PointerDeviceKind.values,
                    ),
                    scrollbars: false,
                  ),
                  child: ListView.separated(
                    key: Key(
                      interactive
                          ? 'current-signals-rail'
                          : 'current-signals-rail-cyber',
                    ),
                    controller: controller,
                    physics: interactive
                        ? const BouncingScrollPhysics()
                        : const NeverScrollableScrollPhysics(),
                    scrollDirection: Axis.horizontal,
                    itemCount: signals.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 0),
                    itemBuilder: (BuildContext context, int index) {
                      return SizedBox(
                        width: itemWidth,
                        child: _SignalEntrance(
                          index: index,
                          child: _SignalEntry(
                            signal: signals[index],
                            index: index,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SignalEntrance extends StatefulWidget {
  const _SignalEntrance({
    required this.index,
    required this.child,
  });

  final int index;
  final Widget child;

  @override
  State<_SignalEntrance> createState() => _SignalEntranceState();
}

class _SignalEntranceState extends State<_SignalEntrance> {
  bool _scheduled = false;
  bool _entered = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_scheduled) return;
    _scheduled = true;
    final bool reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final Duration delay = reduceMotion
        ? Duration.zero
        : Duration(milliseconds: widget.index * 80);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (delay == Duration.zero) {
        setState(() => _entered = true);
        return;
      }
      Future<void>.delayed(delay, () {
        if (mounted) setState(() => _entered = true);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return TweenAnimationBuilder<double>(
      key: Key('signal-entrance-${widget.index}'),
      duration:
          reduceMotion ? Duration.zero : const Duration(milliseconds: 520),
      curve: Curves.easeOutCubic,
      tween: Tween<double>(begin: 0, end: _entered ? 1 : 0),
      builder: (BuildContext context, double value, Widget? child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(-28 * (1 - value), 0),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

class _SignalEntry extends StatefulWidget {
  const _SignalEntry({
    required this.signal,
    required this.index,
  });

  final PortfolioSignal signal;
  final int index;

  @override
  State<_SignalEntry> createState() => _SignalEntryState();
}

class _SignalEntryState extends State<_SignalEntry> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final PortfolioSignal signal = widget.signal;
    final Widget content = AnimatedContainer(
      key: Key('current-signal-${widget.index}'),
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.fromLTRB(28, 28, 30, 26),
      decoration: BoxDecoration(
        border: Border(
          right: BorderSide(
            color: _hovered ? context.palette.accent : context.palette.line,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  signal.kind,
                  style: TextStyle(
                    color: context.palette.accent,
                    fontFamily: 'monospace',
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              Text(
                signal.period,
                style: TextStyle(
                  color: context.palette.muted,
                  fontFamily: 'monospace',
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            signal.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: context.palette.ink,
              fontSize: 28,
              fontWeight: FontWeight.w800,
              height: 1.04,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            signal.summary,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: context.palette.muted,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          if (signal.url != null && signal.actionLabel != null) ...<Widget>[
            const SizedBox(height: 18),
            Row(
              children: <Widget>[
                Text(
                  signal.actionLabel!,
                  style: TextStyle(
                    color: context.palette.ink,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(width: 8),
                AnimatedSlide(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  offset: _hovered ? const Offset(.1875, -.1875) : Offset.zero,
                  child: Icon(
                    Icons.north_east_rounded,
                    size: 16,
                    color: context.palette.accent,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );

    final Widget card = signal.url == null
        ? content
        : Semantics(
            button: true,
            label: '${signal.title}, ${signal.actionLabel}',
            child: InkWell(
              onTap: () => openExternalLink(signal.url!),
              child: content,
            ),
          );

    return MouseRegion(
      cursor: signal.url == null
          ? SystemMouseCursors.basic
          : SystemMouseCursors.click,
      onEnter: (_) {
        if (!_hovered) setState(() => _hovered = true);
      },
      onExit: (_) {
        if (_hovered) setState(() => _hovered = false);
      },
      child: card,
    );
  }
}

class _ToolEntry {
  const _ToolEntry({
    required this.label,
    required this.group,
    required this.iconPaths,
  });

  final String label;
  final String group;
  final List<String> iconPaths;
}

class _ToolTile extends StatelessWidget {
  const _ToolTile({required this.tool});

  final _ToolEntry tool;

  @override
  Widget build(BuildContext context) {
    final Widget content = Container(
      height: 104,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: context.palette.surface.withOpacity(.34),
        border: Border.all(color: context.palette.line),
      ),
      child: Row(
        children: <Widget>[
          Container(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: context.palette.ink.withOpacity(.055),
              border: Border.all(color: context.palette.line),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                for (int index = 0;
                    index < tool.iconPaths.length;
                    index++) ...<Widget>[
                  _ToolBrandIcon(
                    path: tool.iconPaths[index],
                    toolLabel: tool.label,
                  ),
                  if (index != tool.iconPaths.length - 1)
                    const SizedBox(width: 7),
                ],
              ],
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  tool.group,
                  style: TextStyle(
                    color: context.palette.muted,
                    fontFamily: 'monospace',
                    fontSize: 8,
                    fontWeight: FontWeight.w800,
                    letterSpacing: .9,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  tool.label,
                  maxLines: 2,
                  style: TextStyle(
                    color: context.palette.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return content;
  }
}

class _ToolBrandIcon extends StatelessWidget {
  const _ToolBrandIcon({
    required this.path,
    required this.toolLabel,
  });

  final String path;
  final String toolLabel;

  @override
  Widget build(BuildContext context) {
    final bool adaptiveMonochrome = path.endsWith('/nextjs.svg') ||
        path.endsWith('/express.svg') ||
        path.endsWith('/github.svg');
    final String assetName = path.split('/').last.replaceAll('.svg', '');

    return SvgPicture.asset(
      path,
      key: Key('tool-icon-$assetName'),
      width: 25,
      height: 25,
      fit: BoxFit.contain,
      semanticsLabel: '$toolLabel brand mark',
      colorFilter: adaptiveMonochrome
          ? ColorFilter.mode(context.palette.ink, BlendMode.srcIn)
          : null,
    );
  }
}

class AboutAndSecuritySection extends StatelessWidget {
  const AboutAndSecuritySection({super.key});

  @override
  Widget build(BuildContext context) {
    return SectionShell(
      top: 112,
      bottom: 122,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeading(
            index: '02',
            eyebrow: 'ABOUT + SECURITY',
            title: 'Code is the tool.\nClarity is the goal.',
            description:
                'A full-stack builder who treats product quality and adversarial thinking as the same discipline.',
          ),
          const SizedBox(height: 70),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final bool desktop = constraints.maxWidth >= 900;
              final Widget story = AboutStory(desktop: desktop);
              final Widget security = const SecurityField();
              if (!desktop) {
                return Column(
                  children: <Widget>[
                    story,
                    const SizedBox(height: 28),
                    security,
                  ],
                );
              }
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Expanded(flex: 56, child: story),
                    const SizedBox(width: 28),
                    Expanded(flex: 44, child: security),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class AboutStory extends StatelessWidget {
  const AboutStory({required this.desktop, super.key});

  final bool desktop;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(desktop ? 42 : 26),
      decoration: BoxDecoration(
        color: context.palette.surface.withOpacity(.62),
        border: Border.all(color: context.palette.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'BUP / CSE / UNDERGRADUATE',
            style: TextStyle(
              color: context.palette.accent,
              fontFamily: 'monospace',
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'I turn messy constraints into calm, useful software.',
            style: Theme.of(context).textTheme.displayMedium?.copyWith(
                  fontSize: desktop ? 52 : 39,
                ),
          ),
          const SizedBox(height: 24),
          Text(
            'My work spans Flutter and React products, Node and Python services, local-first systems, Docker, and hands-on security practice. The common thread is simple: understand the real problem, then ship the smallest solid answer.',
            style: TextStyle(
              color: context.palette.muted,
              fontSize: 16,
              height: 1.65,
            ),
          ),
          const SizedBox(height: 34),
          Divider(color: context.palette.line),
          const SizedBox(height: 24),
          for (final Map<String, String> item
              in PortfolioData.experience) ...<Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SizedBox(
                  width: 104,
                  child: Text(
                    item['period']!,
                    style: TextStyle(
                      color: context.palette.accent,
                      fontFamily: 'monospace',
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        item['role']!,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        item['detail']!,
                        style: TextStyle(
                          color: context.palette.muted,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
          ],
          if (desktop) const Spacer() else const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: PortfolioData.skills
                .map((String skill) => ProjectTag(label: skill))
                .toList(),
          ),
        ],
      ),
    );
  }
}

class SecurityField extends StatelessWidget {
  const SecurityField({super.key});

  @override
  Widget build(BuildContext context) {
    const Color deep = Color(0xFF07100D);
    const Color terminalGreen = Color(0xFF67F594);
    return Container(
      padding: const EdgeInsets.all(28),
      color: deep,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Row(
            children: <Widget>[
              Icon(Icons.shield_outlined, color: terminalGreen, size: 19),
              SizedBox(width: 10),
              Text(
                'SECURITY FIELD NOTES',
                style: TextStyle(
                  color: terminalGreen,
                  fontFamily: 'monospace',
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.3,
                ),
              ),
            ],
          ),
          const SizedBox(height: 52),
          const Text(
            'Security is not\na side quest.',
            style: TextStyle(
              color: Color(0xFFF1EEE6),
              fontFamily: 'Georgia',
              fontSize: 48,
              fontWeight: FontWeight.w700,
              height: .95,
              letterSpacing: -1.5,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'CTFs train the same instincts that improve production software: trace assumptions, reduce attack surface, and expect inputs to misbehave.',
            style: TextStyle(
              color: Color(0xFFA6B3AC),
              height: 1.6,
            ),
          ),
          const SizedBox(height: 28),
          InkWell(
            key: const Key('nsi-team-link'),
            onTap: () => openExternalLink(PortfolioData.ctfTeamUrl),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF0C1712),
                border: Border.all(color: const Color(0xFFFFB21C)),
              ),
              child: Row(
                children: <Widget>[
                  Image.asset(
                    'assets/images/nsi_team_logo.png',
                    width: 68,
                    height: 68,
                    fit: BoxFit.contain,
                    semanticLabel: 'Null Script Infiltrators logo',
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'NULL SCRIPT INFILTRATORS',
                          style: TextStyle(
                            color: Color(0xFFFFC947),
                            fontFamily: 'monospace',
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: .8,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'CTF player with N_S_I · BUP academic team\nBangladesh #1 on CTFtime · July 2026',
                          style: TextStyle(
                            color: Color(0xFFB6C9BC),
                            height: 1.45,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.north_east_rounded,
                    color: Color(0xFFFFB21C),
                    size: 19,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 26),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFF1B4A2A)),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                TerminalLine(text: r'$ nmap --discipline product'),
                SizedBox(height: 10),
                TerminalLine(text: 'web exploitation / reverse / forensics'),
                SizedBox(height: 10),
                TerminalLine(text: 'status: always learning', accent: true),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              SecurityTag(label: 'KALI'),
              SecurityTag(label: 'BURP SUITE'),
              SecurityTag(label: 'WIRESHARK'),
              SecurityTag(label: 'GHIDRA'),
              SecurityTag(label: 'CTF'),
            ],
          ),
        ],
      ),
    );
  }
}

class TerminalLine extends StatelessWidget {
  const TerminalLine({
    required this.text,
    this.accent = false,
    super.key,
  });

  final String text;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        color: accent ? const Color(0xFF67F594) : const Color(0xFF9BB9A5),
        fontFamily: 'monospace',
        fontSize: 11,
      ),
    );
  }
}

class SecurityTag extends StatelessWidget {
  const SecurityTag({required this.label, super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFF28583A)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF8CC99E),
          fontFamily: 'monospace',
          fontSize: 9,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class ContactSection extends StatelessWidget {
  const ContactSection({super.key});

  Future<void> _openContactForm(BuildContext context) {
    return showDialog<void>(
      context: context,
      barrierColor: Colors.black.withOpacity(.72),
      builder: (BuildContext context) => const ContactFormDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color onContact = Color(0xFFF0F5F7);
    const Color contactAccent = Color(0xFF67E8F9);
    return Container(
      key: const Key('portfolio-footer'),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFF090D13),
            Color(0xFF0B1118),
            Color(0xFF071016),
          ],
        ),
      ),
      child: SectionShell(
        top: 106,
        bottom: 34,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              '03 / START A CONVERSATION',
              style: TextStyle(
                color: onContact,
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.6,
              ),
            ),
            const SizedBox(height: 38),
            Text(
              'HAVE A HARD\nPROBLEM?',
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    color: onContact,
                    fontSize: MediaQuery.sizeOf(context).width < 700 ? 62 : 118,
                  ),
            ),
            const SizedBox(height: 28),
            Text(
              'I am open to internships, collaborations, and useful products worth obsessing over.',
              style: TextStyle(
                color: onContact.withOpacity(.8),
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 34),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: <Widget>[
                FilledButton.icon(
                  key: const Key('mail-me-button'),
                  onPressed: () => _openContactForm(context),
                  style: FilledButton.styleFrom(
                    backgroundColor: contactAccent,
                    foregroundColor: const Color(0xFF061018),
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                  ),
                  icon: const Icon(Icons.mail_outline),
                  label: const Text('MAIL ME'),
                ),
                OutlinedButton.icon(
                  onPressed: () => openExternalLink(PortfolioData.linkedInUrl),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: onContact,
                    side: BorderSide(color: onContact),
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                  ),
                  icon: const Icon(Icons.work_outline),
                  label: const Text('LINKEDIN'),
                ),
                OutlinedButton.icon(
                  onPressed: () => openExternalLink(PortfolioData.githubUrl),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: onContact,
                    side: BorderSide(color: onContact),
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                  ),
                  icon: const Icon(Icons.code_rounded),
                  label: const Text('GITHUB'),
                ),
              ],
            ),
            const SizedBox(height: 58),
            Divider(color: onContact.withOpacity(.20)),
            const SizedBox(height: 20),
            LayoutBuilder(
              builder: (
                BuildContext context,
                BoxConstraints constraints,
              ) {
                final bool desktop = constraints.maxWidth >= 720;
                final Widget signature = Text(
                  '© 2026 MASHRAFI ELAHI',
                  style: const TextStyle(
                    color: onContact,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                    fontSize: 12,
                  ),
                );
                final Widget buildNote = Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  runSpacing: 8,
                  children: <Widget>[
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: contactAccent,
                        shape: BoxShape.circle,
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: contactAccent.withOpacity(.50),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'DHAKA / UTC+6 · BUILT WITH FLUTTER',
                      style: TextStyle(
                        color: onContact.withOpacity(.66),
                        fontFamily: 'monospace',
                        fontSize: 10,
                        letterSpacing: .4,
                      ),
                    ),
                  ],
                );

                if (desktop) {
                  return Row(
                    children: <Widget>[
                      signature,
                      const Spacer(),
                      buildNote,
                    ],
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    signature,
                    const SizedBox(height: 14),
                    buildNote,
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class ContactFormDialog extends StatefulWidget {
  const ContactFormDialog({super.key});

  @override
  State<ContactFormDialog> createState() => _ContactFormDialogState();
}

class _ContactFormDialogState extends State<ContactFormDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _topicController = TextEditingController();
  final TextEditingController _detailsController = TextEditingController();
  final ContactFormService _service = ContactFormService();
  bool _sending = false;
  bool _sent = false;
  String? _status;

  @override
  void dispose() {
    _emailController.dispose();
    _topicController.dispose();
    _detailsController.dispose();
    _service.close();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    final String email = value?.trim() ?? '';
    if (email.isEmpty) return 'Enter your email.';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Enter a valid email.';
    }
    return null;
  }

  String? _validateTopic(String? value) {
    final String topic = value?.trim() ?? '';
    if (topic.length < 3) return 'Add a short topic.';
    if (topic.length > 120) return 'Keep the topic under 120 characters.';
    return null;
  }

  String? _validateDetails(String? value) {
    final String details = value?.trim() ?? '';
    if (details.length < 20) {
      return 'Add a little more detail so I can respond properly.';
    }
    if (details.length > 2000) {
      return 'Keep the message under 2,000 characters.';
    }
    return null;
  }

  Future<void> _submit() async {
    if (_sending || !(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _sending = true;
      _sent = false;
      _status = null;
    });

    final ContactFormResult result = await _service.send(
      senderEmail: _emailController.text,
      topic: _topicController.text,
      details: _detailsController.text,
    );
    if (!mounted) return;

    setState(() {
      _sending = false;
      _sent = result.sent;
      _status = result.message;
    });
    if (result.sent) {
      _formKey.currentState?.reset();
      _emailController.clear();
      _topicController.clear();
      _detailsController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final Size viewport = MediaQuery.sizeOf(context);
    final Color statusColor =
        _sent ? const Color(0xFF2E9B67) : context.palette.accent;

    return Dialog(
      key: const Key('contact-form-dialog'),
      insetPadding: const EdgeInsets.all(18),
      backgroundColor: context.palette.surface,
      shape: const RoundedRectangleBorder(),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 640,
          maxHeight: viewport.height * .92,
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(viewport.width < 640 ? 22 : 34),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Text(
                      'PRIVATE CONTACT / 01',
                      style: TextStyle(
                        color: context.palette.accent,
                        fontFamily: 'monospace',
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.4,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Close contact form',
                      onPressed:
                          _sending ? null : () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  'Send a note,\nnot an email hunt.',
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                        fontSize: viewport.width < 640 ? 38 : 50,
                      ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Your message is forwarded privately. My recipient address is never shown; your email becomes the reply address.',
                  style: TextStyle(
                    color: context.palette.muted,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 28),
                TextFormField(
                  key: const Key('contact-email'),
                  controller: _emailController,
                  enabled: !_sending,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const <String>[AutofillHints.email],
                  textInputAction: TextInputAction.next,
                  validator: _validateEmail,
                  decoration: const InputDecoration(
                    labelText: 'YOUR EMAIL',
                    hintText: 'you@example.com',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('contact-topic'),
                  controller: _topicController,
                  enabled: !_sending,
                  textInputAction: TextInputAction.next,
                  validator: _validateTopic,
                  maxLength: 120,
                  decoration: const InputDecoration(
                    labelText: 'TOPIC',
                    hintText: 'Project, internship, collaboration...',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  key: const Key('contact-details'),
                  controller: _detailsController,
                  enabled: !_sending,
                  keyboardType: TextInputType.multiline,
                  minLines: 5,
                  maxLines: 8,
                  maxLength: 2000,
                  validator: _validateDetails,
                  decoration: const InputDecoration(
                    labelText: 'DETAILS',
                    hintText: 'What are you building, and how can I help?',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                ),
                if (_status != null) ...<Widget>[
                  const SizedBox(height: 8),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      _status!,
                      key: const Key('contact-status'),
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    key: const Key('contact-submit'),
                    onPressed: _sending ? null : _submit,
                    icon: _sending
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(
                            _sent ? Icons.check_rounded : Icons.send_rounded,
                            size: 18,
                          ),
                    label: Text(
                      _sending
                          ? 'SENDING'
                          : _sent
                              ? 'MESSAGE SENT'
                              : 'SEND PRIVATELY',
                    ),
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

class SectionHeading extends StatelessWidget {
  const SectionHeading({
    required this.index,
    required this.eyebrow,
    required this.title,
    required this.description,
    super.key,
  });

  final String index;
  final String eyebrow;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool desktop = constraints.maxWidth >= 800;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(
              width: desktop ? 110 : 48,
              child: Text(
                index,
                style: TextStyle(
                  color: context.palette.accent,
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    eyebrow,
                    style: TextStyle(
                      color: context.palette.muted,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.7,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    title,
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                          fontSize: desktop ? 80 : 51,
                        ),
                  ),
                  const SizedBox(height: 24),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 610),
                    child: Text(
                      description,
                      style: TextStyle(
                        color: context.palette.muted,
                        fontSize: 17,
                        height: 1.55,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class SectionShell extends StatelessWidget {
  const SectionShell({
    required this.child,
    this.top = 80,
    this.bottom = 80,
    super.key,
  });

  final Widget child;
  final double top;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1360),
        child: Padding(
          padding: EdgeInsets.fromLTRB(24, top, 24, bottom),
          child: child,
        ),
      ),
    );
  }
}

class GlassSurface extends StatefulWidget {
  const GlassSurface({
    required this.child,
    this.radius = 20,
    this.opacity = .62,
    super.key,
  });

  final Widget child;
  final double radius;
  final double opacity;

  @override
  State<GlassSurface> createState() => _GlassSurfaceState();
}

class _GlassSurfaceState extends State<GlassSurface> {
  bool _hovered = false;
  bool _pressed = false;
  bool _focusWithin = false;

  bool get _active =>
      context.palette.isGlass && (_hovered || _pressed || _focusWithin);

  void _update(VoidCallback update) => setState(update);

  @override
  Widget build(BuildContext context) {
    final bool active = _active;
    final Widget surface = DecoratedBox(
      decoration: BoxDecoration(
        color: context.palette.surface.withOpacity(
          active ? math.min(widget.opacity + .10, .90) : widget.opacity,
        ),
        borderRadius: BorderRadius.circular(widget.radius),
        border: Border.all(
          color: active
              ? Colors.white.withOpacity(.18)
              : context.palette.isDark
                  ? Colors.white.withOpacity(.10)
                  : Colors.white.withOpacity(.54),
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withOpacity(.09),
            blurRadius: active ? 28 : 14,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: widget.child,
    );

    final Widget material = ClipRRect(
      borderRadius: BorderRadius.circular(widget.radius),
      child: active
          ? BackdropFilter(
              key: const Key('header-glass-active'),
              filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
              child: surface,
            )
          : surface,
    );

    return Focus(
      canRequestFocus: false,
      onFocusChange: (bool focused) {
        if (_focusWithin != focused) {
          _update(() => _focusWithin = focused);
        }
      },
      child: MouseRegion(
        onEnter: (_) {
          if (!_hovered) _update(() => _hovered = true);
        },
        onExit: (_) {
          if (_hovered) _update(() => _hovered = false);
        },
        child: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (_) {
            if (!_pressed) _update(() => _pressed = true);
          },
          onPointerUp: (_) {
            if (_pressed) _update(() => _pressed = false);
          },
          onPointerCancel: (_) {
            if (_pressed) _update(() => _pressed = false);
          },
          child: material,
        ),
      ),
    );
  }
}

class TerminalDialog extends StatefulWidget {
  const TerminalDialog({
    required this.onCycleMode,
    required this.onToggleGlass,
    required this.onNavigate,
    super.key,
  });

  final VoidCallback onCycleMode;
  final VoidCallback onToggleGlass;
  final ValueChanged<PortfolioSection> onNavigate;

  @override
  State<TerminalDialog> createState() => _TerminalDialogState();
}

class _TerminalDialogState extends State<TerminalDialog> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _inputFocus = FocusNode();
  final ScrollController _outputController = ScrollController();
  final List<String> _history = <String>[];
  int _historyIndex = 0;
  final List<_ConsoleEntry> _entries = <_ConsoleEntry>[
    const _ConsoleEntry(
      'Mashrafi portfolio shell v1.0\nType "help" to see commands.',
      _ConsoleEntryKind.output,
    ),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _inputFocus.requestFocus());
  }

  @override
  void dispose() {
    _controller.dispose();
    _inputFocus.dispose();
    _outputController.dispose();
    super.dispose();
  }

  void _append(String text,
      [_ConsoleEntryKind kind = _ConsoleEntryKind.output]) {
    setState(() => _entries.add(_ConsoleEntry(text, kind)));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_outputController.hasClients) {
        _outputController.animateTo(
          _outputController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _submit(String raw) {
    final String command = raw.trim().toLowerCase();
    if (command.isEmpty) return;
    _append('guest@mashrafi:~\$ $raw', _ConsoleEntryKind.input);
    _history.add(raw);
    _historyIndex = _history.length;
    _controller.clear();

    switch (command) {
      case 'help':
        _append(
          'about      who I am\n'
          'skills     stack and tools\n'
          'projects   jump to selected work\n'
          'glass      toggle hover/touch Glass interactions\n'
          'contact    jump to contact\n'
          'nsi        open CTFtime team profile\n'
          'github     open GitHub\n'
          'linkedin   open LinkedIn\n'
          'theme      switch between Paper and Night\n'
          'clear      clear this terminal',
        );
        return;
      case 'about':
        _append(
          'Final-year CSE student in Bangladesh, full-stack builder, and '
          'CTF player with Null Script Infiltrators (N_S_I).',
        );
        return;
      case 'skills':
        _append(PortfolioData.skills.join(' / '));
        return;
      case 'projects':
        widget.onNavigate(PortfolioSection.work);
        return;
      case 'glass':
        widget.onToggleGlass();
        widget.onNavigate(PortfolioSection.hero);
        return;
      case 'home':
        widget.onNavigate(PortfolioSection.hero);
        return;
      case 'contact':
        widget.onNavigate(PortfolioSection.contact);
        return;
      case 'nsi':
        _append('Opening ${PortfolioData.ctfTeamUrl}');
        openExternalLink(PortfolioData.ctfTeamUrl);
        return;
      case 'github':
        _append('Opening ${PortfolioData.githubUrl}');
        openExternalLink(PortfolioData.githubUrl);
        return;
      case 'linkedin':
        _append('Opening ${PortfolioData.linkedInUrl}');
        openExternalLink(PortfolioData.linkedInUrl);
        return;
      case 'theme':
        widget.onCycleMode();
        _append('Base theme switched between Paper and Night.');
        return;
      case 'clear':
        setState(() => _entries.clear());
        return;
      default:
        _append(
          'command not found: $command\nType "help" for the command list.',
          _ConsoleEntryKind.error,
        );
        return;
    }
  }

  KeyEventResult _handleHistory(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent || _history.isEmpty) {
      return KeyEventResult.ignored;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      _historyIndex = math.max(0, _historyIndex - 1);
      _controller
        ..text = _history[_historyIndex]
        ..selection = TextSelection.collapsed(
          offset: _history[_historyIndex].length,
        );
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      _historyIndex = math.min(_history.length, _historyIndex + 1);
      final String value =
          _historyIndex == _history.length ? '' : _history[_historyIndex];
      _controller
        ..text = value
        ..selection = TextSelection.collapsed(offset: value.length);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    const Color terminalGreen = Color(0xFF67F594);
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720, maxHeight: 560),
          child: Material(
            key: const Key('terminal-dialog'),
            color: const Color(0xFF07100D),
            elevation: 24,
            clipBehavior: Clip.antiAlias,
            borderRadius: BorderRadius.circular(12),
            child: Column(
              children: <Widget>[
                Container(
                  height: 48,
                  padding: const EdgeInsets.only(left: 16, right: 8),
                  decoration: const BoxDecoration(
                    color: Color(0xFF101A14),
                    border: Border(
                      bottom: BorderSide(color: Color(0xFF25402E)),
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      const _WindowDot(color: Color(0xFFE35B50)),
                      const SizedBox(width: 7),
                      const _WindowDot(color: Color(0xFFE7B74F)),
                      const SizedBox(width: 7),
                      const _WindowDot(color: Color(0xFF54C46D)),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Text(
                          'guest@mashrafi.dev: ~',
                          style: TextStyle(
                            color: Color(0xFFB7C7BC),
                            fontFamily: 'monospace',
                            fontSize: 11,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Close terminal',
                        onPressed: () => Navigator.of(context).pop(),
                        color: const Color(0xFFB7C7BC),
                        icon: const Icon(Icons.close, size: 19),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    controller: _outputController,
                    padding: const EdgeInsets.all(20),
                    itemCount: _entries.length,
                    itemBuilder: (BuildContext context, int index) {
                      final _ConsoleEntry entry = _entries[index];
                      final Color color = switch (entry.kind) {
                        _ConsoleEntryKind.input => terminalGreen,
                        _ConsoleEntryKind.error => const Color(0xFFFF7C70),
                        _ConsoleEntryKind.output => const Color(0xFFA5B7AA),
                      };
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: SelectableText(
                          entry.text,
                          style: TextStyle(
                            color: color,
                            fontFamily: 'monospace',
                            fontSize: 12,
                            height: 1.55,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Focus(
                  onKeyEvent: _handleHistory,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(18, 6, 18, 12),
                    decoration: const BoxDecoration(
                      border: Border(
                        top: BorderSide(color: Color(0xFF1D3927)),
                      ),
                    ),
                    child: Row(
                      children: <Widget>[
                        const Text(
                          r'guest@mashrafi:~$',
                          style: TextStyle(
                            color: terminalGreen,
                            fontFamily: 'monospace',
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            key: const Key('terminal-input'),
                            controller: _controller,
                            focusNode: _inputFocus,
                            onSubmitted: _submit,
                            cursorColor: terminalGreen,
                            style: const TextStyle(
                              color: Color(0xFFF0F4F1),
                              fontFamily: 'monospace',
                              fontSize: 12,
                            ),
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              hintText: 'type a command...',
                              hintStyle: TextStyle(
                                color: Color(0xFF5D7565),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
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

enum _ConsoleEntryKind { input, output, error }

class _ConsoleEntry {
  const _ConsoleEntry(this.text, this.kind);

  final String text;
  final _ConsoleEntryKind kind;
}

class _WindowDot extends StatelessWidget {
  const _WindowDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 9,
      height: 9,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class PortfolioBackdropPainter extends CustomPainter {
  PortfolioBackdropPainter({
    required this.palette,
    required this.mode,
  });

  final PortfolioPalette palette;
  final VisualMode mode;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint wash = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[
          palette.accent.withOpacity(
            mode == VisualMode.paper ? .13 : .08,
          ),
          Colors.transparent,
          palette.secondary.withOpacity(
            mode == VisualMode.paper ? .10 : .07,
          ),
        ],
        stops: const <double>[0, .46, 1],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, wash);

    final Paint grain = Paint()
      ..color = palette.ink.withOpacity(mode == VisualMode.paper ? .025 : .018);
    final math.Random random = math.Random(19);
    for (int i = 0; i < 240; i++) {
      canvas.drawCircle(
        Offset(
          random.nextDouble() * size.width,
          random.nextDouble() * size.height,
        ),
        random.nextDouble() * .75,
        grain,
      );
    }
  }

  @override
  bool shouldRepaint(covariant PortfolioBackdropPainter oldDelegate) =>
      oldDelegate.palette != palette || oldDelegate.mode != mode;
}
