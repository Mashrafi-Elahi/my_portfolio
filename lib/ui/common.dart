import 'package:flutter/material.dart';

import '../platform/open_link.dart';
import '../portfolio_data.dart';
import 'brand_marks.dart';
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
          // Browsers send this one for Enter and the one above for Space.
          ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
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
  bool updateShouldNotify(HoverScope oldWidget) => hovered != oldWidget.hovered;
}

enum ButtonTone { solid, outline, onBlueprint, onBlueprintOutline }

class ActionButton extends StatelessWidget {
  const ActionButton({
    required this.label,
    required this.onTap,
    this.icon,
    this.tone = ButtonTone.solid,
    this.dense = false,
    super.key,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final ButtonTone tone;
  final bool dense;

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
            constraints: BoxConstraints(minHeight: dense ? 44 : 48),
            padding: EdgeInsets.symmetric(horizontal: dense ? 13 : 20),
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
                  SizedBox(width: dense ? 7 : 10),
                ],
                Flexible(
                  child: Text(
                    label,
                    style:
                        body(size: dense ? 14 : 15, weight: 650, color: text),
                  ),
                ),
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
          child: SizedBox(width: double.infinity, child: child),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            title,
            style: display(
              size: wide ? 56 : 38,
              weight: 760,
              width: 82,
              color: p.ink,
            ),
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
    );
  }
}

class TextActionButton extends StatelessWidget {
  const TextActionButton({
    required this.label,
    required this.onTap,
    required this.color,
    this.icon,
    super.key,
  });

  final String label;
  final VoidCallback onTap;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      label: label,
      onTap: onTap,
      radius: 4,
      focusColor: color,
      child: Builder(
        builder: (BuildContext context) {
          final bool hot = HoverScope.of(context);
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (icon != null) ...<Widget>[
                  Icon(icon, size: 18, color: color),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: body(size: 14, weight: 600, color: color).copyWith(
                      decoration: hot ? TextDecoration.underline : null,
                      decorationColor: color,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class TwoColumn extends StatelessWidget {
  const TwoColumn({required this.left, required this.right, super.key});

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.sizeOf(context).width < 900) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[left, const SizedBox(height: 16), right],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(width: 246, child: left),
        Expanded(child: right),
      ],
    );
  }
}

class BrandLink extends StatelessWidget {
  const BrandLink.gitHub(
      {this.onBlueprint = false, this.dense = false, super.key})
      : label = 'GitHub',
        url = PortfolioData.githubUrl;

  const BrandLink.linkedIn(
      {this.onBlueprint = false, this.dense = false, super.key})
      : label = 'LinkedIn',
        url = PortfolioData.linkedInUrl;

  final String label;
  final String url;
  final bool onBlueprint;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.palette;
    final Color ink = onBlueprint ? p.blueprintInk : p.ink;
    final Color edge = onBlueprint ? p.blueprintMuted : p.line;
    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: Pressable(
        label: label,
        isLink: true,
        focusColor: onBlueprint ? p.running : p.link,
        onTap: () => openExternalLink(url),
        child: Builder(
          builder: (BuildContext context) {
            final bool hot = HoverScope.of(context);
            return AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              width: dense ? 44 : 48,
              height: dense ? 44 : 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: hot ? ink.withValues(alpha: .08) : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: hot ? ink : edge, width: 1.5),
              ),
              child: CustomPaint(
                size: const Size.square(20),
                painter: _MarkPainter(
                  label == 'GitHub' ? gitHubMark : linkedInMark,
                  ink,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter(this.mark, this.color);

  final Path mark;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    canvas.drawPath(mark, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.color != color;
}

class GroupTitle extends StatelessWidget {
  const GroupTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
        header: true,
        child: Text(
          text,
          style: display(
            size: 26,
            weight: 700,
            width: 90,
            height: 1.15,
            color: context.palette.ink,
          ),
        ),
      );
}

/// Equal-height cards: three across, then two, then one as the page narrows.
class CardGrid extends StatelessWidget {
  const CardGrid({required this.children, this.gap = 20, super.key});

  final List<Widget> children;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final int across = width >= 980 ? 3 : (width >= 680 ? 2 : 1);
    if (across == 1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: gap,
        children: children,
      );
    }
    return Column(
      spacing: gap,
      children: <Widget>[
        for (int i = 0; i < children.length; i += across)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: gap,
              children: <Widget>[
                for (int k = i; k < i + across; k++)
                  Expanded(
                    child: k < children.length
                        ? children[k]
                        : const SizedBox.shrink(),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class MoreToggle extends StatelessWidget {
  const MoreToggle({
    required this.open,
    required this.hidden,
    required this.onTap,
    super.key,
  });

  final bool open;
  final int hidden;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        expanded: open,
        child: TextActionButton(
          label: open ? 'Show less' : 'See $hidden more',
          icon: open ? Icons.expand_less_rounded : Icons.expand_more_rounded,
          color: context.palette.link,
          onTap: onTap,
        ),
      );
}

class Panel extends StatelessWidget {
  const Panel({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: context.palette.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: context.palette.line),
        ),
        child: child,
      );
}
