import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

import '../portfolio_data.dart';
import 'agents.dart';
import 'binary_portrait.dart';
import 'common.dart';
import 'tokens.dart';

const double _heroSceneEnd = 5.4;
const double _sceneSpeed = .92;

class HeroSection extends StatefulWidget {
  const HeroSection({
    required this.onSeeWork,
    required this.onMessage,
    required this.onCv,
    super.key,
  });

  final VoidCallback onSeeWork;
  final VoidCallback onMessage;
  final VoidCallback onCv;

  @override
  State<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<HeroSection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scene = AnimationController(
    vsync: this,
    duration:
        Duration(milliseconds: (_heroSceneEnd * 1000 / _sceneSpeed).round()),
  )..addListener(_tick);
  final ValueNotifier<double> _seconds = ValueNotifier<double>(0);
  final ValueNotifier<double> _gone = ValueNotifier<double>(0);
  final ValueNotifier<double> _codeAmount = ValueNotifier<double>(0);
  ScrollPosition? _scroll;
  BuildDirector? _director;
  final TargetMap _targets = TargetMap();
  bool _armed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_armed) return;
    _armed = true;
    _scroll = Scrollable.maybeOf(context)?.position?..addListener(_onScroll);
    _director = DirectorScope.of(context);
    _director?.command.addListener(_onCommand);
    if (context.reduceMotion || (_director?.stopped ?? false)) {
      _scene.value = 1;
      return;
    }
    _director?.opened(this);
    Future<void>.delayed(const Duration(milliseconds: 150), () {
      if (mounted && !(_director?.stopped ?? false)) _scene.forward();
    });
  }

  void _tick() {
    _seconds.value = _scene.value * _heroSceneEnd;
    if (_scene.isCompleted) _director?.closed(this);
  }

  void _onScroll() {
    if (!mounted || context.reduceMotion) return;
    _gone.value = _scroll!.pixels.clamp(0.0, 600.0);
    _codeAmount.value = windowOf(_gone.value, 10, 260);
  }

  void _onCommand() {
    if (_director!.stopped || context.reduceMotion) {
      _scene.value = 1;
    } else {
      _director!.opened(this);
      _scene.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _scroll?.removeListener(_onScroll);
    _director?.command.removeListener(_onCommand);
    _director?.closed(this);
    _scene.dispose();
    _seconds.dispose();
    _gone.dispose();
    _codeAmount.dispose();
    super.dispose();
  }

  List<Track> _tracks(bool wide) => <Track>[
        Track(Agent.planner, <Waypoint>[
          const Waypoint(.5, 'name', anchor: Alignment.topLeft),
          const Waypoint(1.0, 'name',
              anchor: Alignment.bottomRight, curve: Curves.easeInOutSine),
          const Waypoint(1.05, 'headline', anchor: Alignment.topLeft),
          const Waypoint(1.3, 'headline',
              anchor: Alignment.bottomRight, curve: Curves.easeInOutSine),
          const Waypoint(1.35, 'intro', anchor: Alignment.topLeft),
          const Waypoint(1.55, 'intro',
              anchor: Alignment.bottomRight, curve: Curves.easeInOutSine),
          const Waypoint(1.6, 'actions', anchor: Alignment.topLeft),
          const Waypoint(1.85, 'actions',
              anchor: Alignment.bottomRight, curve: Curves.easeInOutSine),
          if (wide) ...const <Waypoint>[
            Waypoint(1.95, 'photo', anchor: Alignment.topLeft),
            Waypoint(2.3, 'photo',
                anchor: Alignment.bottomRight, curve: Curves.easeInOutSine),
          ],
        ]),
        const Track(
          Agent.coder,
          <Waypoint>[
            Waypoint(1.7, 'name1', anchor: Alignment.centerLeft),
            Waypoint(2.3, 'name1',
                anchor: Alignment.centerRight, curve: Curves.easeInOutSine),
            Waypoint(2.35, 'name2', anchor: Alignment.centerLeft),
            Waypoint(2.75, 'name2',
                anchor: Alignment.centerRight, curve: Curves.easeInOutSine),
            Waypoint(2.82, 'headline', anchor: Alignment.topLeft),
            Waypoint(3.2, 'headline',
                anchor: Alignment.bottomLeft, curve: Curves.easeInOutSine),
            Waypoint(3.45, 'intro', anchor: Alignment.bottomRight, press: true),
          ],
          enterFrom: Offset(.2, -.15),
        ),
        const Track(
          Agent.shipper,
          <Waypoint>[
            Waypoint(3.45, 'btn0'),
            Waypoint(3.75, 'btn0', press: true),
            Waypoint(3.8, 'btn1'),
            Waypoint(4.05, 'btn1', press: true),
            Waypoint(4.1, 'btn2'),
            Waypoint(4.35, 'btn2', press: true),
            Waypoint(4.45, 'btn3'),
            Waypoint(4.7, 'btn3', press: true),
          ],
          enterFrom: Offset(1.05, .9),
        ),
      ];

  List<Wire> _wires(bool wide) => <Wire>[
        const Wire('name', .5, 1.0, 1.7),
        const Wire('headline', 1.05, 1.3, 2.8),
        const Wire('intro', 1.35, 1.55, 3.15),
        const Wire('actions', 1.6, 1.85, 3.45),
        if (wide) const Wire('photo', 1.95, 2.3, 3),
      ];

  @override
  Widget build(BuildContext context) {
    final Palette p = context.palette;
    final double width = MediaQuery.sizeOf(context).width;
    final bool wide = width >= 980;
    final double gutter = Gutter.of(width);

    final Widget copy = _HeroCopy(
      withName: !wide,
      seconds: _seconds,
      targets: _targets,
      onSeeWork: widget.onSeeWork,
      onMessage: widget.onMessage,
      onCv: widget.onCv,
    );
    final Widget portrait = KeyedSubtree(
      key: _targets['photo'],
      child: AnimatedBuilder(
        animation: Listenable.merge(<Listenable>[_seconds, _gone]),
        builder: (BuildContext context, Widget? child) => Opacity(
          opacity: 1 - windowOf(_gone.value, 330, 520),
          alwaysIncludeSemantics: true,
          child: Reveal(
            fraction: Curves.easeInOutSine
                .transform(windowOf(_seconds.value, 2.4, 3.4)),
            axis: Axis.vertical,
            child: Transform.translate(
              offset: Offset(0, _gone.value * .3),
              child: child,
            ),
          ),
        ),
        child: SoftBase(child: BinaryPortrait(scrub: _codeAmount)),
      ),
    );

    return ClipRect(
      key: const Key('hero'),
      child: CustomPaint(
        painter: _GridPainter(
          p.blueprintInk.withValues(alpha: .07),
          p.blueprint,
        ),
        child: AgentStage(
          seconds: _seconds,
          targets: _targets,
          tracks: _tracks(wide),
          wires: _wires(wide),
          wireColor: p.blueprintInk,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              gutter,
              wide ? 36 : 44,
              gutter,
              wide ? 0 : 52,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: maxContentWidth),
                child: wide
                    ? _NameBehind(
                        seconds: _seconds,
                        targets: _targets,
                        portrait: portrait,
                        copy: copy,
                      )
                    : SizedBox(width: double.infinity, child: copy),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

TextStyle _nameStyle(double size, Color color) => display(
      size: size,
      weight: 800,
      width: 75,
      height: .84,
      letterSpacing: size * -.012,
      color: color,
    );

class _NameWord extends StatelessWidget {
  const _NameWord.first(this.seconds, this.targets, this.size)
      : id = 'name1',
        text = PortfolioData.firstName,
        from = 1.7,
        to = 2.3;

  const _NameWord.last(this.seconds, this.targets, this.size)
      : id = 'name2',
        text = PortfolioData.lastName,
        from = 2.35,
        to = 2.75;

  final ValueListenable<double> seconds;
  final TargetMap targets;
  final double size;
  final String id;
  final String text;
  final double from;
  final double to;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<double>(
        valueListenable: seconds,
        builder: (BuildContext context, double t, Widget? child) =>
            Reveal(fraction: windowOf(t, from, to), child: child!),
        child: Text(
          text,
          key: targets[id],
          maxLines: 1,
          softWrap: false,
          style: _nameStyle(size, context.palette.blueprintInk),
        ),
      );
}

/// The full-width name with the photo standing in front of it. The head sits in
/// the gap between the two words, so both stay readable.
class _NameBehind extends StatelessWidget {
  const _NameBehind({
    required this.seconds,
    required this.targets,
    required this.portrait,
    required this.copy,
  });

  static const double _photoShare = .52;
  static const double _headShare = .425;
  static const double _headCentre = .497;

  final ValueListenable<double> seconds;
  final TargetMap targets;
  final Widget portrait;
  final Widget copy;

  static double _widthOf(String word) {
    final TextPainter painter = TextPainter(
      text: TextSpan(text: word, style: _nameStyle(100, Colors.white)),
      textDirection: TextDirection.ltr,
    )..layout();
    final double width = painter.width;
    painter.dispose();
    return width / 100;
  }

  @override
  Widget build(BuildContext context) {
    final double first = _widthOf(PortfolioData.firstName);
    final double last = _widthOf(PortfolioData.lastName);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final double width = c.maxWidth;
        final double photo = width * _photoShare;
        final double gap = photo * _headShare;
        final double size = (width - gap) / (first + last);
        final double photoLeft = first * size + gap / 2 - photo * _headCentre;
        final double nameTop = photo * .09;
        final double gapBelow = width < 1100 ? 26 : 40;
        return Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            Positioned(
              top: nameTop,
              left: 0,
              child: Semantics(
                header: true,
                label: PortfolioData.shortName,
                excludeSemantics: true,
                child: Row(
                  key: targets['name'],
                  children: <Widget>[
                    _NameWord.first(seconds, targets, size),
                    SizedBox(width: gap),
                    _NameWord.last(seconds, targets, size),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              left: photoLeft,
              width: photo,
              child: portrait,
            ),
            Padding(
              padding: EdgeInsets.only(
                top: nameTop + size * .84 + gapBelow,
                bottom: width < 1100 ? 20 : 28,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: width,
                  minHeight: photo - nameTop - size * .84 - gapBelow - 28,
                ),
                child: Align(
                  alignment: Alignment.topLeft,
                  heightFactor: 1,
                  child: SizedBox(
                    width: photoLeft + photo * (width < 1100 ? .18 : 0),
                    child: copy,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy({
    required this.withName,
    required this.seconds,
    required this.targets,
    required this.onSeeWork,
    required this.onMessage,
    required this.onCv,
  });

  final bool withName;
  final ValueListenable<double> seconds;
  final TargetMap targets;
  final VoidCallback onSeeWork;
  final VoidCallback onMessage;
  final VoidCallback onCv;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.palette;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final bool tight = !withName && MediaQuery.sizeOf(context).width < 1240;
        final double nameSize = (c.maxWidth * .26).clamp(62.0, 160.0);
        Widget shipped(int i, Widget button) {
          final double a = 3.45 + i * .33;
          return ValueListenableBuilder<double>(
            valueListenable: seconds,
            builder: (BuildContext context, double t, Widget? child) {
              final double k =
                  Curves.easeOutCubic.transform(windowOf(t, a, a + .3));
              return Opacity(
                opacity: windowOf(t, a - .05, a + .1),
                child: Transform.translate(
                  offset: Offset(140 * (1 - k), 70 * (1 - k)),
                  child: child,
                ),
              );
            },
            child: KeyedSubtree(key: targets['btn$i'], child: button),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (withName) ...<Widget>[
              Semantics(
                header: true,
                label: PortfolioData.shortName,
                excludeSemantics: true,
                child: Column(
                  key: targets['name'],
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _NameWord.first(seconds, targets, nameSize),
                    _NameWord.last(seconds, targets, nameSize),
                  ],
                ),
              ),
              const SizedBox(height: 28),
            ],
            ValueListenableBuilder<double>(
              valueListenable: seconds,
              builder: (BuildContext context, double t, Widget? child) =>
                  Reveal(
                fraction: windowOf(t, 2.82, 3.2),
                axis: Axis.vertical,
                child: child!,
              ),
              child: ConstrainedBox(
                key: targets['headline'],
                constraints: const BoxConstraints(maxWidth: 560),
                child: Text(
                  PortfolioData.headline,
                  key: const Key('hero-headline'),
                  style: display(
                    size: tight ? 22 : (c.maxWidth < 500 ? 24 : 30),
                    weight: 560,
                    height: 1.18,
                    letterSpacing: 0,
                    color: p.blueprintInk,
                  ),
                ),
              ),
            ),
            SizedBox(height: tight ? 10 : 18),
            ValueListenableBuilder<double>(
              valueListenable: seconds,
              builder: (BuildContext context, double t, Widget? child) =>
                  Opacity(opacity: windowOf(t, 3.1, 3.45), child: child),
              child: ConstrainedBox(
                key: targets['intro'],
                constraints: BoxConstraints(
                  maxWidth: tight ? c.maxWidth * .81 : 560,
                ),
                child: Text(
                  PortfolioData.intro,
                  style: body(
                    size: tight ? 15.5 : 17,
                    height: tight ? 1.45 : 1.55,
                    color: p.blueprintMuted,
                  ),
                ),
              ),
            ),
            SizedBox(height: tight ? 20 : 32),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: tight ? c.maxWidth * .79 : double.infinity,
              ),
              child: Wrap(
                key: targets['actions'],
                spacing: tight ? 10 : 12,
                runSpacing: tight ? 10 : 12,
                children: <Widget>[
                  shipped(
                    0,
                    ActionButton(
                      key: const Key('see-work-button'),
                      label: 'See projects',
                      icon: Icons.south_rounded,
                      tone: ButtonTone.onBlueprint,
                      dense: tight,
                      onTap: onSeeWork,
                    ),
                  ),
                  shipped(
                    1,
                    ActionButton(
                      key: const Key('hero-message-button'),
                      label: 'Contact me',
                      icon: Icons.mail_outline_rounded,
                      tone: ButtonTone.onBlueprintOutline,
                      dense: tight,
                      onTap: onMessage,
                    ),
                  ),
                  shipped(
                    2,
                    ActionButton(
                      key: const Key('view-cv-button'),
                      label: 'Download CV',
                      icon: Icons.description_outlined,
                      tone: ButtonTone.onBlueprintOutline,
                      dense: tight,
                      onTap: onCv,
                    ),
                  ),
                  shipped(
                    3,
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        BrandLink.gitHub(onBlueprint: true, dense: tight),
                        SizedBox(width: tight ? 10 : 12),
                        BrandLink.linkedIn(onBlueprint: true, dense: tight),
                      ],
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

class _GridPainter extends CustomPainter {
  const _GridPainter(this.color, this.ground);

  final Color color;
  final Color ground;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = ground);
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    const double step = 32;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) =>
      old.color != color || old.ground != ground;
}
