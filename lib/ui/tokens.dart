import 'package:flutter/material.dart';

@immutable
class Palette extends ThemeExtension<Palette> {
  const Palette({
    required this.isDark,
    required this.ground,
    required this.surface,
    required this.ink,
    required this.muted,
    required this.line,
    required this.link,
    required this.pass,
    required this.blueprint,
    required this.blueprintInk,
    required this.blueprintMuted,
    required this.running,
    required this.code,
    this.isSecure = false,
  });

  static const Palette light = Palette(
    isDark: false,
    ground: Color(0xFFE9EDF2),
    surface: Color(0xFFF7F9FB),
    ink: Color(0xFF14213D),
    muted: Color(0xFF4A5876),
    line: Color(0xFFC3CCD8),
    link: Color(0xFF2448C9),
    pass: Color(0xFF1E7A52),
    blueprint: Color(0xFF2448C9),
    blueprintInk: Color(0xFFFFFFFF),
    blueprintMuted: Color(0xFFC9D4FA),
    running: Color(0xFFF2B33D),
    code: Color(0xFFFFFFFF),
  );

  static const Palette dark = Palette(
    isDark: true,
    ground: Color(0xFF0E1320),
    surface: Color(0xFF171E30),
    ink: Color(0xFFE8ECF6),
    muted: Color(0xFFA3AEC6),
    line: Color(0xFF2B3550),
    link: Color(0xFF9DB2FF),
    pass: Color(0xFF5BC995),
    blueprint: Color(0xFF141B2E),
    blueprintInk: Color(0xFFB9C8FF),
    blueprintMuted: Color(0xFFA3AEC6),
    running: Color(0xFFF2B33D),
    code: Color(0xFFF2F5FF),
  );

  static const Palette secure = Palette(
    isDark: true,
    isSecure: true,
    ground: Color(0xFF071A1C),
    surface: Color(0xFF0D2629),
    ink: Color(0xFFE0F5F0),
    muted: Color(0xFF93B8B2),
    line: Color(0xFF1F4447),
    link: Color(0xFF6FE0C8),
    pass: Color(0xFF6FE0C8),
    blueprint: Color(0xFF04211F),
    blueprintInk: Color(0xFF6FE0C8),
    blueprintMuted: Color(0xFF9CC9C0),
    running: Color(0xFFF2B33D),
    code: Color(0xFFFFFFFF),
  );

  final bool isDark;
  final Color ground;
  final Color surface;
  final Color ink;
  final Color muted;
  final Color line;
  final Color link;
  final Color pass;
  final Color blueprint;
  final Color blueprintInk;
  final Color blueprintMuted;
  final Color running;
  final Color code;
  final bool isSecure;

  @override
  Palette copyWith() => this;

  @override
  Palette lerp(Palette? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return Palette(
      isDark: t < .5 ? isDark : other.isDark,
      ground: mix(ground, other.ground),
      surface: mix(surface, other.surface),
      ink: mix(ink, other.ink),
      muted: mix(muted, other.muted),
      line: mix(line, other.line),
      link: mix(link, other.link),
      pass: mix(pass, other.pass),
      blueprint: mix(blueprint, other.blueprint),
      blueprintInk: mix(blueprintInk, other.blueprintInk),
      blueprintMuted: mix(blueprintMuted, other.blueprintMuted),
      running: mix(running, other.running),
      code: mix(code, other.code),
      isSecure: t < .5 ? isSecure : other.isSecure,
    );
  }
}

extension PaletteContext on BuildContext {
  Palette get palette => Theme.of(this).extension<Palette>()!;
  bool get reduceMotion => MediaQuery.of(this).disableAnimations;
}

const String displayFamily = 'Bricolage';
const String bodyFamily = 'PublicSans';

TextStyle display({
  required double size,
  double weight = 700,
  double width = 100,
  double height = 1,
  Color? color,
  double? letterSpacing,
}) {
  return TextStyle(
    fontFamily: displayFamily,
    fontSize: size,
    height: height,
    color: color,
    letterSpacing: letterSpacing ?? size * -.02,
    fontWeight: _nearest(weight),
    fontVariations: <FontVariation>[
      FontVariation('wght', weight),
      FontVariation('wdth', width),
      FontVariation('opsz', size.clamp(12, 96).toDouble()),
    ],
  );
}

TextStyle body({
  double size = 17,
  double weight = 400,
  double height = 1.55,
  Color? color,
}) {
  return TextStyle(
    fontFamily: bodyFamily,
    fontSize: size,
    height: height,
    color: color,
    fontWeight: _nearest(weight),
    fontVariations: <FontVariation>[FontVariation('wght', weight)],
  );
}

FontWeight _nearest(double weight) {
  final int index = ((weight / 100).round() - 1).clamp(0, 8);
  return FontWeight.values[index];
}

class Gutter {
  static double of(double width) {
    if (width >= 1200) return 72;
    if (width >= 800) return 48;
    return 22;
  }
}

const double maxContentWidth = 1180;

ThemeData buildTheme(Palette p) {
  final ColorScheme scheme = ColorScheme.fromSeed(
    seedColor: p.link,
    brightness: p.isDark ? Brightness.dark : Brightness.light,
  ).copyWith(
    primary: p.link,
    onPrimary: p.isDark ? p.ground : Colors.white,
    surface: p.surface,
    onSurface: p.ink,
    error: p.isDark ? const Color(0xFFFF9C8F) : const Color(0xFFB42318),
  );
  final OutlineInputBorder field = OutlineInputBorder(
    borderRadius: BorderRadius.circular(6),
    borderSide: BorderSide(color: p.line),
  );
  return ThemeData(
    useMaterial3: true,
    brightness: p.isDark ? Brightness.dark : Brightness.light,
    colorScheme: scheme,
    scaffoldBackgroundColor: p.ground,
    fontFamily: bodyFamily,
    extensions: <ThemeExtension<dynamic>>[p],
    focusColor: p.link.withValues(alpha: .18),
    textSelectionTheme: TextSelectionThemeData(
      selectionColor: p.link.withValues(alpha: .28),
      cursorColor: p.link,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.ground,
      border: field,
      enabledBorder: field,
      focusedBorder: field.copyWith(
        borderSide: BorderSide(color: p.link, width: 2),
      ),
      labelStyle: body(size: 15, color: p.muted),
      hintStyle: body(size: 15, color: p.muted.withValues(alpha: .7)),
    ),
    tooltipTheme: TooltipThemeData(
      textStyle: body(size: 13, color: p.ground),
      decoration: BoxDecoration(
        color: p.ink,
        borderRadius: BorderRadius.circular(4),
      ),
    ),
  );
}
