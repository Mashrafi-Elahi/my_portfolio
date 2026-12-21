import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../portfolio_data.dart';
import 'common.dart';
import 'tokens.dart';

class HeroSection extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final Palette p = context.palette;
    final double width = MediaQuery.sizeOf(context).width;
    final bool wide = width >= 980;
    final double gutter = Gutter.of(width);

    final Widget copy = _HeroCopy(
      onSeeWork: onSeeWork,
      onMessage: onMessage,
      onCv: onCv,
    );
    const Widget run = BuildRun(key: Key('hero-build-run'));

    return ColoredBox(
      key: const Key('hero'),
      color: p.blueprint,
      child: CustomPaint(
        painter: _GridPainter(p.blueprintInk.withValues(alpha: .07)),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            gutter,
            wide ? 88 : 48,
            gutter,
            wide ? 96 : 56,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: maxContentWidth),
              child: wide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(flex: 13, child: copy),
                        const SizedBox(width: 64),
                        const Expanded(
                          flex: 10,
                          child: Padding(
                            padding: EdgeInsets.only(top: 14),
                            child: run,
                          ),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[copy, const SizedBox(height: 48), run],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy({
    required this.onSeeWork,
    required this.onMessage,
    required this.onCv,
  });

  final VoidCallback onSeeWork;
  final VoidCallback onMessage;
  final VoidCallback onCv;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.palette;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final double nameSize = (c.maxWidth * .26).clamp(62.0, 168.0);
        final TextStyle nameStyle = display(
          size: nameSize,
          weight: 800,
          width: 75,
          height: .84,
          letterSpacing: nameSize * -.012,
          color: p.blueprintInk,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Semantics(
              header: true,
              label: PortfolioData.shortName,
              excludeSemantics: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(PortfolioData.firstName, style: nameStyle),
                  Text(PortfolioData.lastName, style: nameStyle),
                ],
              ),
            ),
            const SizedBox(height: 36),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Text(
                PortfolioData.headline,
                key: const Key('hero-headline'),
                style: display(
                  size: c.maxWidth < 500 ? 24 : 30,
                  weight: 560,
                  height: 1.18,
                  letterSpacing: 0,
                  color: p.blueprintInk,
                ),
              ),
            ),
            const SizedBox(height: 18),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Text(
                '${PortfolioData.intro} ${PortfolioData.lookingFor}',
                style: body(size: 17, color: p.blueprintMuted),
              ),
            ),
            const SizedBox(height: 32),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: <Widget>[
                ActionButton(
                  key: const Key('see-work-button'),
                  label: 'See projects',
                  icon: Icons.south_rounded,
                  tone: ButtonTone.onBlueprint,
                  onTap: onSeeWork,
                ),
                ActionButton(
                  key: const Key('view-cv-button'),
                  label: 'Download CV',
                  icon: Icons.description_outlined,
                  tone: ButtonTone.onBlueprintOutline,
                  onTap: onCv,
                ),
                ActionButton(
                  key: const Key('hero-message-button'),
                  label: 'Send a message',
                  icon: Icons.mail_outline_rounded,
                  tone: ButtonTone.onBlueprintOutline,
                  onTap: onMessage,
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// The five-stage run that plays once on load. Each project below marks
/// which of these stages its author owned.
class BuildRun extends StatefulWidget {
  const BuildRun({super.key});

  static const Duration runTime = Duration(milliseconds: 2800);

  @override
  State<BuildRun> createState() => _BuildRunState();
}

class _BuildRunState extends State<BuildRun>
    with SingleTickerProviderStateMixin {
  late final AnimationController _run =
      AnimationController(vsync: this, duration: BuildRun.runTime);
  bool _armed = false;
  bool _fired = false;
  ScrollPosition? _position;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_armed) return;
    _armed = true;
    if (context.reduceMotion) {
      _run.value = 1;
      return;
    }
    _position = Scrollable.maybeOf(context)?.position;
    _position?.addListener(_startWhenVisible);
    SchedulerBinding.instance.addPostFrameCallback((_) => _startWhenVisible());
  }

  void _startWhenVisible() {
    if (_fired || !mounted) return;
    final RenderObject? box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final double top = box.localToGlobal(Offset.zero).dy;
    if (top > MediaQuery.sizeOf(context).height * .8) return;
    _fired = true;
    _position?.removeListener(_startWhenVisible);
    Future<void>.delayed(const Duration(milliseconds: 350), () {
      if (mounted) _run.forward();
    });
  }

  @override
  void dispose() {
    _position?.removeListener(_startWhenVisible);
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Palette p = context.palette;
    const List<StageNote> stages = PortfolioData.pipeline;
    return Semantics(
      label: 'How I work, in five stages: '
          '${stages.map((StageNote s) => '${s.stage.label}, ${s.summary}').join('. ')}.',
      excludeSemantics: true,
      child: AnimatedBuilder(
        animation: _run,
        builder: (BuildContext context, _) {
          final double t = Curves.easeInOutCubic.transform(_run.value) *
              stages.length;
          final bool done = _run.value >= 1;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'How a build runs',
                style: body(size: 15, weight: 600, color: p.blueprintMuted),
              ),
              const SizedBox(height: 20),
              for (int i = 0; i < stages.length; i++)
                _StageRow(
                  index: i,
                  note: stages[i],
                  progress: (t - i).clamp(0.0, 1.0),
                  isLast: i == stages.length - 1,
                ),
              const SizedBox(height: 10),
              AnimatedOpacity(
                opacity: done ? 1 : 0,
                duration: const Duration(milliseconds: 400),
                child: Padding(
                  padding: const EdgeInsets.only(left: 46),
                  child: Text(
                    'Each project below marks the stages I owned.',
                    key: const Key('build-run-done'),
                    style: body(size: 15, color: p.blueprintMuted),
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

class _StageRow extends StatelessWidget {
  const _StageRow({
    required this.index,
    required this.note,
    required this.progress,
    required this.isLast,
  });

  final int index;
  final StageNote note;
  final double progress;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.palette;
    final bool started = progress > 0;
    final bool finished = progress >= 1;
    final Color node = finished
        ? p.blueprintInk
        : started
            ? p.running
            : Colors.transparent;
    final double lineFill = ((progress - .55) / .45).clamp(0.0, 1.0);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(
            width: 30,
            child: Column(
              children: <Widget>[
                Container(
                  key: Key('stage-node-$index'),
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: node,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: started ? node : p.blueprintMuted,
                      width: 2,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: finished
                      ? Icon(Icons.check_rounded, size: 18, color: p.blueprint)
                      : Text(
                          '${index + 1}',
                          style: body(
                            size: 13,
                            weight: 700,
                            height: 1,
                            color: started ? p.blueprint : p.blueprintMuted,
                          ),
                        ),
                ),
                if (!isLast)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: CustomPaint(
                        size: const Size(2, 0),
                        painter: _RailPainter(
                          fill: lineFill,
                          track: p.blueprintMuted.withValues(alpha: .3),
                          done: p.blueprintInk,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 22, top: 1),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    note.stage.label,
                    style: display(
                      size: 24,
                      weight: 700,
                      width: 90,
                      height: 1.1,
                      color: p.blueprintInk,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    note.summary,
                    style: body(size: 16, color: p.blueprintInk),
                  ),
                  Text(
                    note.tools,
                    style: body(size: 14, color: p.blueprintMuted),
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

class _RailPainter extends CustomPainter {
  const _RailPainter({
    required this.fill,
    required this.track,
    required this.done,
  });

  final double fill;
  final Color track;
  final Color done;

  @override
  void paint(Canvas canvas, Size size) {
    final double x = size.width / 2;
    final Paint paint = Paint()..strokeWidth = 2;
    canvas.drawLine(
        Offset(x, 0), Offset(x, size.height), paint..color = track);
    if (fill > 0) {
      canvas.drawLine(
          Offset(x, 0), Offset(x, size.height * fill), paint..color = done);
    }
  }

  @override
  bool shouldRepaint(_RailPainter old) =>
      old.fill != fill || old.track != track || old.done != done;
}

class _GridPainter extends CustomPainter {
  const _GridPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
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
  bool shouldRepaint(_GridPainter oldDelegate) => oldDelegate.color != color;
}
