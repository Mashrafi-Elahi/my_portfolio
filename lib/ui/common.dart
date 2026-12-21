import 'package:flutter/material.dart';

import '../platform/open_link.dart';
import 'tokens.dart';

/// Clickable region with a visible keyboard focus ring and hover state.
class Pressable extends StatefulWidget {
  const Pressable({
    required this.child,
    required this.onTap,
    required this.label,
    this.radius = 6,
    this.focusColor,
    this.isLink = false,
    super.key,
  });

  final Widget child;
  final VoidCallback onTap;
  final String label;
  final double radius;
  final Color? focusColor;
  final bool isLink;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _focused = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final Color ring = widget.focusColor ?? context.palette.link;
    return Semantics(
      button: !widget.isLink,
      link: widget.isLink,
      label: widget.label,
      excludeSemantics: true,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowFocusHighlight: (bool v) => setState(() => _focused = v),
        onShowHoverHighlight: (bool v) => setState(() => _hovered = v),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: HoverScope(
            hovered: _hovered || _focused,
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(widget.radius),
                border: Border.all(
                  color: _focused ? ring : Colors.transparent,
                  width: 2,
                ),
              ),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

class HoverScope extends InheritedWidget {
  const HoverScope({required this.hovered, required super.child, super.key});

  final bool hovered;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HoverScope>()?.hovered ??
      false;

  @override
  bool updateShouldNotify(HoverScope oldWidget) =>
      hovered != oldWidget.hovered;
}

enum ButtonTone { solid, outline, onBlueprint, onBlueprintOutline }

class ActionButton extends StatelessWidget {
  const ActionButton({
    required this.label,
    required this.onTap,
    this.icon,
    this.tone = ButtonTone.solid,
    super.key,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final ButtonTone tone;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.palette;
    final (Color fill, Color text, Color border, Color ring) = switch (tone) {
      ButtonTone.solid => (p.ink, p.ground, p.ink, p.link),
      ButtonTone.outline => (Colors.transparent, p.ink, p.line, p.link),
      ButtonTone.onBlueprint => (
          p.blueprintInk,
          p.blueprint,
          p.blueprintInk,
          p.running,
        ),
      ButtonTone.onBlueprintOutline => (
          Colors.transparent,
          p.blueprintInk,
          p.blueprintMuted,
          p.running,
        ),
    };
    return Pressable(
      label: label,
      onTap: onTap,
      focusColor: ring,
      child: Builder(
        builder: (BuildContext context) {
          final bool hot = HoverScope.of(context);
          return AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: fill == Colors.transparent && hot
                  ? text.withValues(alpha: .08)
                  : fill,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: hot ? text : border, width: 1.5),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (icon != null) ...<Widget>[
                  Icon(icon, size: 18, color: text),
                  const SizedBox(width: 10),
                ],
                Text(label, style: body(size: 15, weight: 650, color: text)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class TextLink extends StatelessWidget {
  const TextLink({
    required this.label,
    required this.url,
    this.color,
    this.size = 16,
    super.key,
  });

  final String label;
  final String url;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final Color c = color ?? context.palette.link;
    return Pressable(
      label: label,
      isLink: true,
      radius: 3,
      onTap: () => openExternalLink(url),
      child: Builder(
        builder: (BuildContext context) {
          final bool hot = HoverScope.of(context);
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
            child: Text(
              label,
              style: body(size: size, weight: 600, color: c).copyWith(
                decoration: TextDecoration.underline,
                decorationColor: c.withValues(alpha: hot ? 1 : .45),
                decorationThickness: hot ? 2 : 1,
              ),
            ),
          );
        },
      ),
    );
  }
}

class Section extends StatelessWidget {
  const Section({
    required this.child,
    this.top = 112,
    this.bottom = 0,
    super.key,
  });

  final Widget child;
  final double top;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final double gutter = Gutter.of(width);
    final double scale = width < 800 ? .62 : 1;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        gutter,
        top * scale,
        gutter,
        bottom * scale,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: maxContentWidth),
          child: child,
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle({required this.title, this.lede, super.key});

  final String title;
  final String? lede;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.palette;
    final bool wide = MediaQuery.sizeOf(context).width >= 800;
    return Semantics(
      header: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: display(
              size: wide ? 56 : 38,
              weight: 760,
              width: 82,
              height: 1,
              color: p.ink,
            ),
          ),
          if (lede != null) ...<Widget>[
            const SizedBox(height: 14),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: Text(lede!, style: body(size: 18, color: p.muted)),
            ),
          ],
        ],
      ),
    );
  }
}
