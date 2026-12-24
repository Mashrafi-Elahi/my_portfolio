import 'package:flutter/material.dart';

import '../platform/open_link.dart';
import '../portfolio_data.dart';
import 'agents.dart';
import 'common.dart';
import 'tokens.dart';

class ProjectsSection extends StatelessWidget {
  const ProjectsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Section(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionTitle(title: 'Latest project'),
          const SizedBox(height: 32),
          FeaturedProject(project: PortfolioData.latestProject),
          const SizedBox(height: 96),
          const SectionTitle(title: 'More projects'),
          const SizedBox(height: 40),
          for (final ProjectGroup group in ProjectGroup.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 64),
              child: _GroupBlock(group: group),
            ),
        ],
      ),
    );
  }
}

class AiProjectsSection extends StatelessWidget {
  const AiProjectsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final Palette p = context.palette;
    final bool wide = MediaQuery.sizeOf(context).width >= 760;
    Widget shelf(int i, AiShelf shelf) => AgentBuilt(
          agent: i == 0 ? Agent.planner : Agent.coder,
          move: AgentMove.deliver,
          delay: Duration(milliseconds: 260 * i),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: p.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  shelf.title,
                  style:
                      display(size: 28, weight: 720, width: 88, color: p.ink),
                ),
                const SizedBox(height: 8),
                Text(shelf.summary, style: body(size: 16, color: p.muted)),
                const SizedBox(height: 24),
                if (shelf.projects.isEmpty)
                  Text(
                    'Coming soon',
                    style: body(size: 16, weight: 700, color: p.link),
                  ),
                for (final LabProject project in shelf.projects) ...<Widget>[
                  Text(
                    project.title,
                    style: body(size: 18, weight: 700, color: p.ink),
                  ),
                  Text(project.summary, style: body(size: 16, color: p.ink)),
                  Text(project.detail, style: body(size: 14, color: p.muted)),
                  const SizedBox(height: 16),
                ],
              ],
            ),
          ),
        );
    final List<Widget> shelves = <Widget>[
      for (final (int i, AiShelf s) in PortfolioData.aiShelves.indexed)
        shelf(i, s),
    ];
    return Section(
      child: Column(
        key: const Key('ai-projects'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionTitle(
            title: 'AI projects',
            lede: 'Projects I built completely, or almost completely, with AI.',
          ),
          const SizedBox(height: 36),
          if (wide)
            Row(
              spacing: 22,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                for (final Widget w in shelves) Expanded(child: w),
              ],
            )
          else
            Column(spacing: 16, children: shelves),
        ],
      ),
    );
  }
}

class _GroupBlock extends StatefulWidget {
  const _GroupBlock({required this.group});

  final ProjectGroup group;

  @override
  State<_GroupBlock> createState() => _GroupBlockState();
}

class _GroupBlockState extends State<_GroupBlock> {
  bool _open = false;

  Widget _card(PortfolioProject project, {bool stacked = false}) => AgentBuilt(
        key: ValueKey<String>(project.number),
        agent: Agent.shipper,
        move: AgentMove.deliver,
        child: RunCard(project: project, stacked: stacked),
      );

  @override
  Widget build(BuildContext context) {
    final Palette p = context.palette;
    final ProjectGroup group = widget.group;
    final List<PortfolioProject> all = PortfolioData.projects
        .where((PortfolioProject project) => project.group == group)
        .toList();
    final List<PortfolioProject> first = all.take(group.shownFirst).toList();
    final List<PortfolioProject> rest = all.skip(group.shownFirst).toList();
    final List<LabProject> labs = group == ProjectGroup.academic
        ? PortfolioData.labProjects
        : const <LabProject>[];
    final int hidden = rest.length + labs.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(child: GroupTitle(group.label)),
            if (hidden > 0)
              MoreToggle(
                key: Key('more-${group.name}'),
                open: _open,
                hidden: hidden,
                onTap: () => setState(() => _open = !_open),
              ),
          ],
        ),
        const SizedBox(height: 18),
        if (first.length > 1)
          CardGrid(
            children: <Widget>[
              for (final PortfolioProject project in first)
                _card(project, stacked: true),
            ],
          )
        else
          for (final PortfolioProject project in first) _card(project),
        if (_open) ...<Widget>[
          for (final PortfolioProject project in rest) ...<Widget>[
            const SizedBox(height: 20),
            _card(project),
          ],
          if (labs.isNotEmpty) ...<Widget>[
            const SizedBox(height: 20),
            for (final LabProject lab in labs)
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: AgentBuilt(
                  agent: Agent.shipper,
                  move: AgentMove.deliver,
                  child: Panel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(lab.title,
                            style: body(size: 18, weight: 700, color: p.ink)),
                        const SizedBox(height: 4),
                        Text(lab.summary, style: body(size: 16, color: p.ink)),
                        const SizedBox(height: 4),
                        Text(lab.detail, style: body(size: 14, color: p.muted)),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ],
      ],
    );
  }
}

class FeaturedProject extends StatelessWidget {
  const FeaturedProject({required this.project, super.key});

  final PortfolioProject project;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.palette;
    final bool wide = MediaQuery.sizeOf(context).width >= 980;
    final Widget what = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          project.title,
          style: display(size: 34, weight: 740, width: 86, color: p.ink),
        ),
        const SizedBox(height: 8),
        Text(project.description, style: body(size: 18, color: p.muted)),
        const SizedBox(height: 22),
        if (project.repoUrl != null)
          ActionButton(
            key: const Key('featured-repo'),
            label: 'View source',
            icon: Icons.code_rounded,
            tone: ButtonTone.outline,
            onTap: () => openExternalLink(project.repoUrl!),
          ),
      ],
    );
    final Widget points = AgentBuilt(
      agent: Agent.coder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (final String point in project.points.take(3))
            _Point(text: point, size: 18),
          if (project.note != null)
            Text(project.note!, style: body(size: 14, color: p.muted)),
        ],
      ),
    );
    return Column(
      key: const Key('featured-project'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(child: what),
              const SizedBox(width: 64),
              Expanded(child: points),
            ],
          )
        else ...<Widget>[what, const SizedBox(height: 28), points],
        const SizedBox(height: 36),
        _RoleRow(project: project),
      ],
    );
  }
}

class _RoleRow extends StatelessWidget {
  const _RoleRow({required this.project});

  final PortfolioProject project;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.palette;
    Widget phone(int i, RoleShot shot) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Pressable(
              key: Key('featured-shot-$i'),
              label: 'Enlarge the ${shot.role} screen of ${project.title}',
              radius: 18,
              onTap: () => enlargeShot(
                context,
                '${project.title}, ${shot.role}',
                shot.imagePath,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(
                    border: Border.all(color: p.line),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: AspectRatio(
                    aspectRatio: 585 / 1035,
                    child: Image.asset(
                      shot.imagePath,
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                      errorBuilder: (_, __, ___) => ColoredBox(color: p.line),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              shot.role,
              style: display(size: 22, weight: 700, width: 90, color: p.ink),
            ),
            const SizedBox(height: 4),
            Text(
              shot.summary,
              style: body(size: 15, height: 1.4, color: p.muted),
            ),
          ],
        );
    final List<Widget> phones = <Widget>[
      for (final (int i, RoleShot shot) in project.roles.indexed)
        AgentBuilt(
          agent: Agent.values[i % Agent.values.length],
          move: AgentMove.deliver,
          delay: Duration(milliseconds: 220 * i),
          child: phone(i, shot),
        ),
    ];
    if (MediaQuery.sizeOf(context).width < 760) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        child: Row(
          spacing: 14,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            for (final Widget w in phones) SizedBox(width: 220, child: w),
          ],
        ),
      );
    }
    return Row(
      spacing: 22,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[for (final Widget w in phones) Expanded(child: w)],
    );
  }
}

class _Point extends StatelessWidget {
  const _Point({required this.text, this.size = 16});

  final String text;
  final double size;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: EdgeInsets.only(top: size * .55, right: 14),
            child: Container(width: 6, height: 6, color: p.link),
          ),
          Expanded(child: Text(text, style: body(size: size, color: p.ink))),
        ],
      ),
    );
  }
}

class ProjectLinks extends StatelessWidget {
  const ProjectLinks({required this.project, super.key});

  final PortfolioProject project;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: <Widget>[
        if (project.liveUrl != null)
          ActionButton(
            key: Key('project-live-${project.number}'),
            label: project.liveLabel,
            icon: Icons.open_in_new_rounded,
            onTap: () => openExternalLink(project.liveUrl!),
          ),
        if (project.repoUrl != null)
          ActionButton(
            key: Key('project-repo-${project.number}'),
            label: 'View source',
            icon: Icons.code_rounded,
            tone: ButtonTone.outline,
            onTap: () => openExternalLink(project.repoUrl!),
          ),
      ],
    );
  }
}

class RunCard extends StatefulWidget {
  const RunCard({required this.project, this.stacked = false, super.key});

  final PortfolioProject project;
  final bool stacked;

  @override
  State<RunCard> createState() => _RunCardState();
}

class _RunCardState extends State<RunCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.palette;
    final PortfolioProject project = widget.project;
    final bool wide =
        !widget.stacked && MediaQuery.sizeOf(context).width >= 900;
    final String meta = <String?>[
      project.context,
      project.team,
      project.year,
    ].whereType<String>().join(', ');

    final Widget shot = SizedBox(
      width: wide ? 320 : double.infinity,
      child: ProjectShot(project: project),
    );

    final Widget header = Pressable(
      key: Key('project-open-${project.number}'),
      label: '${project.title}. ${project.status}. ${project.description} '
          '${_open ? 'Hide' : 'Show'} details.',
      radius: 8,
      onTap: () => setState(() => _open = !_open),
      child: Builder(
        builder: (BuildContext context) {
          final bool hot = HoverScope.of(context);
          final Widget main = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(meta, style: body(size: 14, color: p.muted)),
              const SizedBox(height: 6),
              Text(
                project.title,
                style: display(
                  size: 27,
                  weight: 720,
                  width: 88,
                  height: 1.05,
                  color: hot ? p.link : p.ink,
                ),
              ),
              const SizedBox(height: 8),
              Text(project.description, style: body(size: 16, color: p.ink)),
              const SizedBox(height: 8),
              Text(
                project.stack.join(', '),
                style: body(size: 14, color: p.muted),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 20,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  StatusText(status: project.status),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      AnimatedRotation(
                        turns: _open ? .5 : 0,
                        duration: context.reduceMotion
                            ? Duration.zero
                            : const Duration(milliseconds: 180),
                        child: Icon(
                          Icons.expand_more_rounded,
                          size: 20,
                          color: p.link,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _open ? 'Hide details' : 'Show details',
                        style: body(size: 14, weight: 650, color: p.link),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          );
          return Padding(
            padding: EdgeInsets.all(wide ? 20 : 16),
            child: wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      shot,
                      const SizedBox(width: 28),
                      Expanded(child: main),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[shot, const SizedBox(height: 16), main],
                  ),
          );
        },
      ),
    );

    return Semantics(
      expanded: _open,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        decoration: BoxDecoration(
          color: _open ? p.surface : p.surface.withValues(alpha: .55),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: p.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            header,
            // Equal-height rows measure the card, so it cannot animate its height.
            if (widget.stacked)
              _open
                  ? _RunLog(project: project, wide: wide)
                  : const SizedBox.shrink()
            else
              AnimatedSize(
                duration: context.reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: _open
                    ? _RunLog(project: project, wide: wide)
                    : const SizedBox(width: double.infinity),
              ),
          ],
        ),
      ),
    );
  }
}

class _RunLog extends StatelessWidget {
  const _RunLog({required this.project, required this.wide});

  final PortfolioProject project;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.palette;
    return Container(
      key: Key('project-log-${project.number}'),
      padding: EdgeInsets.fromLTRB(wide ? 368 : 16, 0, 20, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Divider(height: 1, thickness: 1, color: p.line),
          const SizedBox(height: 16),
          for (final String point in project.points) _Point(text: point),
          if (project.note != null) ...<Widget>[
            const SizedBox(height: 6),
            Text(
              project.note!,
              key: Key('project-note-${project.number}'),
              style: body(size: 15, weight: 600, color: p.ink),
            ),
          ],
          if (project.hasLinks) ...<Widget>[
            const SizedBox(height: 16),
            ProjectLinks(project: project),
          ],
        ],
      ),
    );
  }
}

class ProjectShot extends StatelessWidget {
  const ProjectShot({required this.project, super.key});

  final PortfolioProject project;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.palette;
    final String? path = project.imagePath;
    final Widget frame;
    if (path != null) {
      frame = Pressable(
        key: Key('project-shot-${project.number}'),
        label: 'Enlarge the screenshot of ${project.title}',
        radius: 6,
        onTap: () => enlargeShot(context, project.title, path),
        child: ColoredBox(
          color: p.ground,
          child: Image.asset(
            path,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            semanticLabel: 'Screenshot of ${project.title}',
            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
          ),
        ),
      );
    } else if (project.sample != null) {
      frame = Semantics(
        label: 'Live API response: ${project.sample!.replaceAll('\n', ', ')}',
        excludeSemantics: true,
        child: Container(
          color: const Color(0xFF14213D),
          padding: const EdgeInsets.all(16),
          alignment: Alignment.topLeft,
          child: Text(
            project.sample!,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 14,
              height: 1.6,
              color: Color(0xFFCFE3FF),
            ),
          ),
        ),
      );
    } else {
      frame = ColoredBox(color: p.ground);
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: Border.all(color: p.line),
          borderRadius: BorderRadius.circular(6),
        ),
        child: AspectRatio(aspectRatio: 16 / 10, child: frame),
      ),
    );
  }
}

void enlargeShot(BuildContext context, String title, String path) {
  final Palette p = context.palette;
  showDialog<void>(
    context: context,
    barrierLabel: 'Close screenshot',
    builder: (BuildContext dialog) => Dialog(
      key: const Key('project-shot-dialog'),
      backgroundColor: p.surface,
      insetPadding: const EdgeInsets.all(20),
      child: Stack(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(12),
            child: InteractiveViewer(
              child: Image.asset(
                path,
                semanticLabel: 'Screenshot of $title',
              ),
            ),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: IconButton.filled(
              tooltip: 'Close screenshot',
              onPressed: () => Navigator.of(dialog).pop(),
              icon: const Icon(Icons.close_rounded),
            ),
          ),
        ],
      ),
    ),
  );
}

class StatusText extends StatelessWidget {
  const StatusText({required this.status, super.key});

  final String status;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.palette;
    final bool live = status.startsWith('Live');
    final bool building = status == 'In development';
    final Color c = live ? p.pass : p.muted;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: building ? Colors.transparent : c,
            shape: BoxShape.circle,
            border: Border.all(
              color: building ? p.running : c,
              width: 2.5,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(status, style: body(size: 15, weight: 650, color: c)),
        ),
      ],
    );
  }
}
