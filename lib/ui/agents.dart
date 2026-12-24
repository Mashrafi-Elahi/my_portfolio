import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/foundation.dart';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'tokens.dart';

enum Agent { planner, coder, shipper, tester, redTeam }

extension AgentLook on Agent {
  String get label => switch (this) {
        Agent.planner => 'Planner',
        Agent.coder => 'Coder',
        Agent.shipper => 'Shipper',
        Agent.tester => 'Tester',
        Agent.redTeam => 'Red team',
      };

  Color get color => switch (this) {
        Agent.planner => const Color(0xFFF2B33D),
        Agent.coder => const Color(0xFF6FE0C8),
        Agent.shipper => const Color(0xFFC4B5FD),
        Agent.tester => const Color(0xFFFF9BB0),
        Agent.redTeam => const Color(0xFFFF7A7A),
      };
}

const Color agentTagInk = Color(0xFF14213D);

/// Looks up the on-screen rect of named targets relative to a stage.
class TargetMap {
  final Map<String, GlobalKey> _keys = <String, GlobalKey>{};

  GlobalKey operator [](String id) => _keys.putIfAbsent(id, GlobalKey.new);

  Rect? rectOf(String id, RenderBox stage) {
    final RenderObject? box = _keys[id]?.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize || !box.attached) return null;
    final Offset origin = box.localToGlobal(Offset.zero, ancestor: stage);
    return origin & box.size;
  }
}

class Waypoint {
  const Waypoint(
    this.at,
    this.target, {
    this.anchor = Alignment.center,
    this.nudge = Offset.zero,
    this.curve = Curves.easeInOutCubic,
    this.press = false,
  });

  final double at;
  final String target;
  final Alignment anchor;
  final Offset nudge;
  final Curve curve;
  final bool press;
}

class Track {
  const Track(this.agent, this.points,
      {this.enterFrom = const Offset(-.1, -.2)});

  final Agent agent;
  final List<Waypoint> points;
  final Offset enterFrom;

  double get start => points.first.at;
  double get end => points.last.at;
}

class Wire {
  const Wire(this.target, this.drawStart, this.drawEnd, this.fadeStart);

  final String target;
  final double drawStart;
  final double drawEnd;
  final double fadeStart;
}

double windowOf(double t, double a, double b) =>
    b <= a ? (t >= b ? 1 : 0) : ((t - a) / (b - a)).clamp(0.0, 1.0);

/// Draws agent cursors and planner wireframes over [child] for scene time [seconds].
class AgentStage extends StatefulWidget {
  const AgentStage({
    required this.seconds,
    required this.targets,
    required this.tracks,
    required this.child,
    this.wires = const <Wire>[],
    this.wireColor = Colors.white,
    this.clip = Clip.hardEdge,
    super.key,
  });

  final ValueListenable<double> seconds;
  final TargetMap targets;
  final List<Track> tracks;
  final List<Wire> wires;
  final Color wireColor;
  final Clip clip;
  final Widget child;

  @override
  State<AgentStage> createState() => _AgentStageState();
}

class _AgentStageState extends State<AgentStage> {
  final GlobalKey _stageKey = GlobalKey();

  RenderBox? get _stage {
    final RenderObject? r = _stageKey.currentContext?.findRenderObject();
    return r is RenderBox && r.hasSize ? r : null;
  }

  Offset? _pointOf(Waypoint w, RenderBox stage) {
    final Rect? r = widget.targets.rectOf(w.target, stage);
    if (r == null) return null;
    return w.anchor.withinRect(r) + w.nudge;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      key: _stageKey,
      clipBehavior: widget.clip,
      children: <Widget>[
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: ValueListenableBuilder<double>(
                valueListenable: widget.seconds,
                builder: (BuildContext context, double t, _) {
                  final RenderBox? stage = _stage;
                  if (stage == null) {
                    SchedulerBinding.instance.addPostFrameCallback(
                        (_) => mounted ? setState(() {}) : null);
                    return const SizedBox.shrink();
                  }
                  final Size size = stage.size;
                  final List<Widget> layers = <Widget>[];

                  final List<(Rect, double, double)> wires =
                      <(Rect, double, double)>[];
                  for (final Wire w in widget.wires) {
                    final Rect? r = widget.targets.rectOf(w.target, stage);
                    final double drawn = windowOf(t, w.drawStart, w.drawEnd);
                    final double fade =
                        1 - windowOf(t, w.fadeStart, w.fadeStart + .35);
                    if (r != null && drawn > 0 && fade > 0) {
                      wires.add((r, drawn, fade));
                    }
                  }
                  if (wires.isNotEmpty) {
                    layers.add(Positioned.fill(
                      child: CustomPaint(
                        painter: _WirePainter(wires, widget.wireColor),
                      ),
                    ));
                  }

                  for (final Track track in widget.tracks) {
                    final _CursorState? s = _resolve(track, t, stage, size);
                    if (s == null) continue;
                    layers.add(Positioned(
                      left: s.at.dx,
                      top: s.at.dy,
                      child: Opacity(
                        opacity: s.opacity,
                        child:
                            AgentCursor(agent: track.agent, pressed: s.pressed),
                      ),
                    ));
                  }
                  return Stack(clipBehavior: Clip.none, children: layers);
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  _CursorState? _resolve(Track track, double t, RenderBox stage, Size size) {
    const double fadeIn = .25;
    const double linger = .35;
    if (t <= 0 || t < track.start - fadeIn || t > track.end + linger + .3) {
      return null;
    }

    final List<Waypoint> pts = track.points;
    Offset? at;
    bool pressed = false;
    if (t <= pts.first.at) {
      final Offset? p0 = _pointOf(pts.first, stage);
      if (p0 == null) return null;
      final Offset entry = Offset(
        size.width * track.enterFrom.dx,
        size.height * track.enterFrom.dy,
      );
      final double k = Curves.easeOutCubic.transform(
        windowOf(t, pts.first.at - fadeIn - .35, pts.first.at),
      );
      at = Offset.lerp(entry, p0, k);
    } else if (t >= pts.last.at) {
      at = _pointOf(pts.last, stage);
      pressed = pts.last.press && t - pts.last.at < .18;
    } else {
      for (int i = 0; i < pts.length - 1; i++) {
        final Waypoint a = pts[i];
        final Waypoint b = pts[i + 1];
        if (t < a.at || t > b.at) continue;
        final Offset? pa = _pointOf(a, stage);
        final Offset? pb = _pointOf(b, stage);
        if (pa == null || pb == null) return null;
        final double k = b.curve.transform(windowOf(t, a.at, b.at));
        final Offset way = pb - pa;
        final double bow = b.curve == Curves.linear
            ? 0
            : math.sin(k * math.pi) * math.min(way.distance * .1, 36);
        at = Offset.lerp(pa, pb, k)! +
            (way.distance < 1
                ? Offset.zero
                : Offset(-way.dy, way.dx) / way.distance * bow);
        pressed = (a.press && t - a.at < .18) || (b.press && b.at - t < .02);
        break;
      }
    }
    if (at == null) return null;
    final double opacity = math.min(
      windowOf(t, track.start - fadeIn, track.start),
      1 - windowOf(t, track.end + linger, track.end + linger + .3),
    );
    return _CursorState(at, opacity, pressed);
  }
}

class _CursorState {
  const _CursorState(this.at, this.opacity, this.pressed);

  final Offset at;
  final double opacity;
  final bool pressed;
}

class AgentCursor extends StatelessWidget {
  const AgentCursor({required this.agent, this.pressed = false, super.key});

  final Agent agent;
  final bool pressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      key: Key('agent-cursor-${agent.name}'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AnimatedScale(
          scale: pressed ? .82 : 1,
          alignment: Alignment.topLeft,
          duration: const Duration(milliseconds: 90),
          child: CustomPaint(
            size: const Size(18, 22),
            painter: _ArrowPainter(agent.color, pressed),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: agent.color,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              agent.label,
              style:
                  body(size: 12, weight: 700, height: 1.2, color: agentTagInk),
            ),
          ),
        ),
      ],
    );
  }
}

class _ArrowPainter extends CustomPainter {
  const _ArrowPainter(this.color, this.pressed);

  final Color color;
  final bool pressed;

  @override
  void paint(Canvas canvas, Size size) {
    final Path arrow = Path()
      ..moveTo(1, 1)
      ..lineTo(1, 19)
      ..lineTo(5.6, 14.6)
      ..lineTo(9, 21.5)
      ..lineTo(12.2, 20)
      ..lineTo(8.9, 13.3)
      ..lineTo(15.4, 13.3)
      ..close();
    if (pressed) {
      canvas.drawCircle(
        const Offset(1, 1),
        11,
        Paint()..color = color.withValues(alpha: .35),
      );
    }
    canvas.drawPath(arrow, Paint()..color = color);
    canvas.drawPath(
      arrow,
      Paint()
        ..color = agentTagInk
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_ArrowPainter old) =>
      old.color != color || old.pressed != pressed;
}

class _WirePainter extends CustomPainter {
  const _WirePainter(this.wires, this.color);

  final List<(Rect, double, double)> wires;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    for (final (Rect r, double drawn, double fade) in wires) {
      final Rect grown = Rect.fromLTWH(
        r.left - 6,
        r.top - 6,
        (r.width + 12) * drawn,
        (r.height + 12) * drawn,
      );
      final Paint stroke = Paint()
        ..color = color.withValues(alpha: .75 * fade)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      final RRect box =
          RRect.fromRectAndRadius(grown, const Radius.circular(4));
      canvas.drawRRect(
        box,
        Paint()..color = color.withValues(alpha: .06 * fade),
      );
      _dashed(canvas, Path()..addRRect(box), stroke);
    }
  }

  void _dashed(Canvas canvas, Path path, Paint paint) {
    for (final PathMetric metric in path.computeMetrics()) {
      for (double d = 0; d < metric.length; d += 10) {
        canvas.drawPath(metric.extractPath(d, d + 6), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_WirePainter old) => true;
}

/// Calls [onVisible] once, the first time the widget's top is inside the viewport.
mixin FirstVisible<T extends StatefulWidget> on State<T> {
  ScrollPosition? _scrollPosition;
  bool _seen = false;

  void onVisible({required bool passed});

  void watchVisibility() {
    _scrollPosition =
        Scrollable.maybeOf(context, axis: Axis.vertical)?.position;
    _scrollPosition?.addListener(_check);
    SchedulerBinding.instance.addPostFrameCallback((_) => _check());
  }

  void _check() {
    if (_seen || !mounted) return;
    final RenderObject? box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize || !box.attached) return;
    final double top = box.localToGlobal(Offset.zero).dy;
    if (top > MediaQuery.sizeOf(context).height * .86) return;
    _seen = true;
    _scrollPosition?.removeListener(_check);
    onVisible(passed: top + box.size.height < 0);
  }

  void watchAgain() {
    _scrollPosition?.removeListener(_check);
    _seen = false;
    watchVisibility();
  }

  void stopWatching() => _scrollPosition?.removeListener(_check);
}

/// Clips [child] to a growing fraction of its size without changing layout.
class Reveal extends StatelessWidget {
  const Reveal({
    required this.fraction,
    required this.child,
    this.axis = Axis.horizontal,
    super.key,
  });

  final double fraction;
  final Axis axis;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (fraction >= 1) return child;
    return ClipRect(clipper: _RevealClipper(fraction, axis), child: child);
  }
}

class _RevealClipper extends CustomClipper<Rect> {
  const _RevealClipper(this.fraction, this.axis);

  final double fraction;
  final Axis axis;

  @override
  Rect getClip(Size size) => axis == Axis.horizontal
      ? Rect.fromLTWH(0, 0, size.width * fraction, size.height)
      : Rect.fromLTWH(0, 0, size.width, size.height * fraction);

  @override
  bool shouldReclip(_RevealClipper old) =>
      old.fraction != fraction || old.axis != axis;
}

/// Lets one button stop or restart every agent on the page.
class BuildDirector {
  final ValueNotifier<bool> playing = ValueNotifier<bool>(false);
  final ChangeNotifier _command = _Command();
  final Set<Object> _open = <Object>{};
  bool stopped = false;
  bool _queued = false;

  Listenable get command => _command;

  void opened(Object block) {
    _open.add(block);
    _publish();
  }

  void closed(Object block) {
    _open.remove(block);
    _publish();
  }

  void _publish() {
    if (_queued) return;
    _queued = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _queued = false;
      playing.value = !stopped && _open.isNotEmpty;
    });
    SchedulerBinding.instance.ensureVisualUpdate();
  }

  void stop() {
    stopped = true;
    (_command as _Command).send();
    _publish();
  }

  void replay() {
    stopped = false;
    (_command as _Command).send();
    _publish();
  }
}

class _Command extends ChangeNotifier {
  void send() => notifyListeners();
}

class DirectorScope extends InheritedWidget {
  const DirectorScope(
      {required this.director, required super.child, super.key});

  final BuildDirector director;

  static BuildDirector? of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<DirectorScope>()?.director;

  @override
  bool updateShouldNotify(DirectorScope oldWidget) =>
      director != oldWidget.director;
}

/// How an agent puts a block on the page: carry it in, or write it out.
enum AgentMove { deliver, write }

/// Builds [child] with one agent the first time it scrolls into view.
class AgentBuilt extends StatefulWidget {
  const AgentBuilt({
    required this.agent,
    required this.child,
    this.move = AgentMove.write,
    this.delay = Duration.zero,
    super.key,
  });

  final Agent agent;
  final AgentMove move;
  final Duration delay;
  final Widget child;

  @override
  State<AgentBuilt> createState() => _AgentBuiltState();
}

class _AgentBuiltState extends State<AgentBuilt>
    with SingleTickerProviderStateMixin, FirstVisible<AgentBuilt> {
  late final AnimationController _scene = AnimationController(
    vsync: this,
    duration:
        Duration(milliseconds: widget.move == AgentMove.deliver ? 1500 : 2100),
  )..addStatusListener((AnimationStatus s) {
      if (s == AnimationStatus.completed) _director?.closed(this);
    });
  BuildDirector? _director;
  Timer? _wait;
  bool _armed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_armed) return;
    _armed = true;
    _director = DirectorScope.of(context);
    _director?.command.addListener(_onCommand);
    if (context.reduceMotion || (_director?.stopped ?? true)) {
      _scene.value = 1;
      return;
    }
    _director!.opened(this);
    watchVisibility();
  }

  void _onCommand() {
    _wait?.cancel();
    if (_director!.stopped || context.reduceMotion) {
      _scene.value = 1;
      _director!.closed(this);
    } else {
      _scene.value = 0;
      _director!.opened(this);
      watchAgain();
    }
  }

  @override
  void onVisible({required bool passed}) {
    if (_scene.value > 0) return;
    if (passed) {
      _scene.value = 1;
      _director?.closed(this);
      return;
    }
    _wait = Timer(widget.delay, () => _scene.forward());
  }

  @override
  void dispose() {
    _wait?.cancel();
    stopWatching();
    _director?.command.removeListener(_onCommand);
    _director?.closed(this);
    _scene.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color wire = context.palette.link;
    return AnimatedBuilder(
      animation: _scene,
      child: widget.child,
      builder: (BuildContext context, Widget? child) {
        final double t = _scene.value;
        final bool done = t >= 1;
        final bool deliver = widget.move == AgentMove.deliver;
        return Stack(
          clipBehavior: Clip.none,
          fit: StackFit.passthrough,
          children: <Widget>[
            deliver ? _delivered(t, child!) : _written(t, child!),
            if (!done && t > 0)
              Positioned.fill(
                child: IgnorePointer(
                  child: ExcludeSemantics(
                    child: LayoutBuilder(
                      builder: (BuildContext context, BoxConstraints c) =>
                          _overlay(t, c.biggest, wire, deliver),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  static double _carried(double t) =>
      1 - Curves.easeInOutCubic.transform(windowOf(t, 0, .74));

  Widget _delivered(double t, Widget child) {
    final double away = _carried(t);
    return Opacity(
      opacity: windowOf(t, 0, .22),
      alwaysIncludeSemantics: true,
      child: Transform.translate(
        offset: Offset(260 * away, 36 * away),
        child: Transform.rotate(angle: .035 * away, child: child),
      ),
    );
  }

  static double _written01(double t) =>
      Curves.easeInOutSine.transform(windowOf(t, .2, .9));

  Widget _written(double t, Widget child) => Opacity(
        opacity: t > .2 ? 1 : 0,
        alwaysIncludeSemantics: true,
        child: Reveal(
          fraction: _written01(t),
          axis: Axis.vertical,
          child: child,
        ),
      );

  Widget _overlay(double t, Size size, Color wire, bool deliver) {
    final Offset at;
    if (deliver) {
      final double away = _carried(t);
      at = Offset(
        math.min(size.width * .5, 220) + 260 * away,
        math.min(size.height * .5, 90) + 36 * away,
      );
    } else {
      final double k = _written01(t);
      final double passes = (size.height / 90).clamp(1, 6).roundToDouble();
      at = Offset(
        math.min(size.width, 640) *
            (.5 - .5 * math.cos(k * math.pi * passes)) *
            .92,
        size.height * k,
      );
    }
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        if (!deliver)
          Positioned.fill(
            child: CustomPaint(
              painter: _WirePainter(
                <(Rect, double, double)>[
                  (
                    Offset.zero & size,
                    Curves.easeOutCubic.transform(windowOf(t, 0, .24)),
                    1 - windowOf(t, .6, .92),
                  ),
                ],
                wire,
              ),
            ),
          ),
        Positioned(
          left: at.dx,
          top: at.dy,
          child: Opacity(
            opacity: math.min(windowOf(t, 0, .12), 1 - windowOf(t, .88, 1)),
            child: AgentCursor(
              agent: widget.agent,
              pressed: deliver && t > .74 && t < .86,
            ),
          ),
        ),
      ],
    );
  }
}
