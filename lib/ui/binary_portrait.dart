import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'agents.dart';
import 'portrait_grid.dart';
import 'tokens.dart';

const String portraitAsset = 'assets/images/portrait/mashrafi.webp';
const double portraitAspect = 1012 / 1000;

class BinaryPortrait extends StatefulWidget {
  const BinaryPortrait({
    this.binary = false,
    this.scrub,
    super.key,
  });

  final bool binary;

  /// When set, this drives the change from photo (0) to binary (1) directly.
  final ValueListenable<double>? scrub;

  @override
  State<BinaryPortrait> createState() => _BinaryPortraitState();
}

class _BinaryPortraitState extends State<BinaryPortrait>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shift = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
    value: widget.binary ? 1 : 0,
  );
  final ValueNotifier<Offset?> _pointer = ValueNotifier<Offset?>(null);
  final _BitAtlas _atlas = _BitAtlas();

  @override
  void didUpdateWidget(BinaryPortrait old) {
    super.didUpdateWidget(old);
    if (old.binary == widget.binary) return;
    final double target = widget.binary ? 1 : 0;
    if (context.reduceMotion) {
      _shift.value = target;
    } else {
      _shift.animateTo(target);
    }
  }

  @override
  void dispose() {
    _shift.dispose();
    _atlas.dispose();
    _pointer.dispose();
    super.dispose();
  }

  double get _amount => widget.scrub?.value ?? _shift.value;

  @override
  Widget build(BuildContext context) {
    final Color ink = context.palette.code;
    final double dpr = MediaQuery.devicePixelRatioOf(context);
    return Semantics(
      image: true,
      label: widget.binary
          ? 'Portrait of Mashrafi Elahi drawn in binary code'
          : 'Portrait of Mashrafi Elahi',
      child: AspectRatio(
        aspectRatio: portraitAspect,
        child: MouseRegion(
          onHover: (e) {
            if (_amount > 0) _pointer.value = e.localPosition;
          },
          onExit: (_) => _pointer.value = null,
          child: AnimatedBuilder(
            animation: widget.scrub ?? _shift,
            builder: (BuildContext context, Widget? photo) {
              final double t = _amount;
              return Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  if (t < 1)
                    ClipRect(
                      clipper: _BelowScan(Curves.easeInOut.transform(t)),
                      child: photo,
                    ),
                  if (t > 0)
                    RepaintBoundary(
                      child: CustomPaint(
                        key: const Key('binary-portrait'),
                        painter: _BinaryPainter(
                          Curves.easeInOut.transform(t),
                          ink,
                          _pointer,
                          _atlas,
                          dpr,
                        ),
                      ),
                    ),
                ],
              );
            },
            child: Image.asset(
              portraitAsset,
              fit: BoxFit.contain,
              alignment: Alignment.bottomCenter,
              filterQuality: FilterQuality.medium,
              excludeFromSemantics: true,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
  }
}

class _BelowScan extends CustomClipper<Rect> {
  const _BelowScan(this.t);

  final double t;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(0, size.height * t, size.width, size.height);

  @override
  bool shouldReclip(_BelowScan old) => old.t != t;
}

/// Both digits drawn once, then stamped thousands of times in a single call.
class _BitAtlas {
  ui.Image? _image;
  double _height = 0;
  double _scale = 0;

  ui.Image of(double height, double scale) {
    final ui.Image? ready = _image;
    if (ready != null && height == _height && scale == _scale) return ready;
    ready?.dispose();
    _height = height;
    _scale = scale;
    final double cell = (height * 1.3).ceilToDouble();
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder)..scale(scale);
    for (int bit = 0; bit < 2; bit++) {
      final TextPainter glyph = TextPainter(
        text: TextSpan(
          text: '$bit',
          style: body(
            size: height * 1.08,
            weight: 800,
            height: 1,
            color: Colors.white,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      glyph.paint(canvas, Offset(bit * cell, 0));
      glyph.dispose();
    }
    final ui.Picture picture = recorder.endRecording();
    final ui.Image image = picture.toImageSync(
      (cell * 2 * scale).ceil(),
      (cell * scale).ceil(),
    );
    picture.dispose();
    return _image = image;
  }

  void dispose() => _image?.dispose();
}

class _BinaryPainter extends CustomPainter {
  _BinaryPainter(this.t, this.color, this.pointer, this.atlas, this.dpr)
      : super(repaint: pointer);

  final double t;
  final Color color;
  final ValueNotifier<Offset?> pointer;
  final _BitAtlas atlas;
  final double dpr;

  @override
  void paint(Canvas canvas, Size size) {
    final int rows = portraitGrid.length;
    final int cols = portraitGrid.first.length;
    final double cw = size.width / cols;
    final double ch = size.height / rows;
    if (ch < 1) return;
    final double scale = dpr.clamp(1.0, 3.0);
    final ui.Image image = atlas.of(ch, scale);
    final double cell = image.width / 2;
    final double tall = image.height.toDouble();
    final List<int> inks = <int>[
      for (int level = 0; level < 10; level++)
        color
            .withValues(alpha: .16 + .84 * math.pow(level / 9, 1.4))
            .toARGB32(),
    ];
    final Float32List places = Float32List(rows * cols * 4);
    final Float32List sources = Float32List(rows * cols * 4);
    final Int32List colors = Int32List(rows * cols);
    int n = 0;
    final double scan = t * (rows + 6);
    final Offset? touch = pointer.value;
    for (int y = 0; y < rows; y++) {
      if (y > scan) break;
      final double fresh = t < 1 ? (1 - (scan - y) / 6).clamp(0.0, 1.0) : 0;
      final String row = portraitGrid[y];
      for (int x = 0; x < cols; x++) {
        final int level = row.codeUnitAt(x) - 48;
        if (level < 1) continue;
        int bit = ((x * 73 + 11) ^ (y * 179 + 7)) * 31 % 97 % 2;
        double dx = x * cw;
        double dy = y * ch;
        if (fresh > 0) {
          dx += math.sin(x * 12.9 + y * 78.2) * 26 * fresh;
          dy += fresh * 14 * math.cos(x * 3.1);
        }
        if (touch != null) {
          final double ax = dx - touch.dx;
          final double ay = dy - touch.dy;
          final double d = math.sqrt(ax * ax + ay * ay);
          if (d < 60 && d > .1) {
            bit = 1 - bit;
            dx += ax / d * (60 - d) * .3;
            dy += ay / d * (60 - d) * .3;
          }
        }
        places[n * 4] = 1 / scale;
        places[n * 4 + 2] = dx;
        places[n * 4 + 3] = dy;
        sources[n * 4] = bit * cell;
        sources[n * 4 + 2] = (bit + 1) * cell;
        sources[n * 4 + 3] = tall;
        colors[n] = inks[fresh > .4 ? 9 : level];
        n++;
      }
    }
    if (n == 0) return;
    canvas.drawRawAtlas(
      image,
      Float32List.sublistView(places, 0, n * 4),
      Float32List.sublistView(sources, 0, n * 4),
      Int32List.sublistView(colors, 0, n),
      BlendMode.modulate,
      null,
      Paint()..filterQuality = FilterQuality.low,
    );
  }

  @override
  bool shouldRepaint(_BinaryPainter old) =>
      old.t != t || old.color != color || old.dpr != dpr;
}

/// Fades the bottom of the portrait out, so it never ends on a hard edge.
class SoftBase extends StatelessWidget {
  const SoftBase({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRect(
        child: Align(
          alignment: Alignment.topCenter,
          // The mask can miss the last pixel row, which shows as a thin line.
          heightFactor: .98,
          child: ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (Rect r) => const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[Colors.white, Colors.white, Colors.transparent],
              stops: <double>[0, .72, .97],
            ).createShader(r),
            child: child,
          ),
        ),
      );
}

/// Turns from the photo into binary once it is on screen.
class PortraitOnArrival extends StatefulWidget {
  const PortraitOnArrival({super.key});

  @override
  State<PortraitOnArrival> createState() => _PortraitOnArrivalState();
}

class _PortraitOnArrivalState extends State<PortraitOnArrival>
    with FirstVisible<PortraitOnArrival> {
  bool _binary = false;
  Timer? _wait;
  bool _armed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_armed) return;
    _armed = true;
    if (context.reduceMotion) {
      _binary = true;
    } else {
      watchVisibility();
    }
  }

  @override
  void onVisible({required bool passed}) {
    _wait = Timer(const Duration(milliseconds: 600), () {
      if (mounted) setState(() => _binary = true);
    });
  }

  @override
  void dispose() {
    _wait?.cancel();
    stopWatching();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      SoftBase(child: BinaryPortrait(binary: _binary));
}
